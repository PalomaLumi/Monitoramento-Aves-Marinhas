import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'database_helper.dart';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../model/especie.dart';
import '../model/ponto_rota.dart';
import '../model/registro_ave.dart';
import '../util/especies_repository.dart';

class AppState extends ChangeNotifier {
  AppState(this._repository);

  final EspeciesRepository _repository;

  final db = DatabaseHelper();
  String? campanhaId;
  String? censoId;
  String etapa = 'comando';
  int pendentes = 0;
  int _versaoGravacao = 0;
  bool confirmado = false;
  bool cache = true;
  StreamSubscription? syncSub;
  Future<void> verificarSync() async {
    final versao = _versaoGravacao;
    confirmado = false; notifyListeners();
    try {
      await FirebaseFirestore.instance.waitForPendingWrites();
      await db.user.get(const GetOptions(source: Source.server));
      confirmado = versao == _versaoGravacao && pendentes == 0 && erroSync == null;
    } catch (_) { confirmado = false; }
    notifyListeners();
  }
  Future<void> retomar(String id) async {
    final ref = db.campanha(id);
    final cs = await ref.collection('censos').get();
    final rs = await ref.collection('rota').get();
    if (cs.metadata.isFromCache && cs.docs.isEmpty) throw StateError('Histórico de censos não disponível no cache. Conecte-se antes de retomar.');
    final docs = cs.docs.toList()..sort((a,b) => ((a.data()['numero'] as num?)?.toInt() ?? int.tryParse(a.id) ?? 0).compareTo((b.data()['numero'] as num?)?.toInt() ?? int.tryParse(b.id) ?? 0));
    final ultimo = docs.isEmpty ? null : docs.last;
    final dados = ultimo?.data() ?? <String,dynamic>{};
    final aves = ultimo == null ? null : await ultimo.reference.collection('registros').get();
    final envios = ultimo == null ? null : await ultimo.reference.collection('envios').get();
    if (cs.metadata.isFromCache || rs.metadata.isFromCache || (aves?.metadata.isFromCache ?? false) || (envios?.metadata.isFromCache ?? false)) {
      if (dados['totalRegistros'] == null || aves == null || aves.docs.length != dados['totalRegistros']) throw StateError('Cache não verificável. Conecte-se para recuperar esta campanha com segurança.');
    }
    await _gpsSubscription?.cancel();
    campanhaId = id; censoId = ultimo?.id;
    numeroCenso = (dados['numero'] as num?)?.toInt() ?? int.tryParse(censoId ?? '') ?? 1;
    inicioCenso = (dados['inicio'] as Timestamp?)?.toDate();
    fimCenso = (dados['fim'] as Timestamp?)?.toDate();
    proximoCensoPrevisto = inicioCenso?.add(const Duration(minutes:30));
    etapa = dados['etapa'] as String? ?? ((dados['comando'] != null || dados['dadosComando'] != null) ? 'seguidoras' : 'comando');
    rodadaInstantanea = (dados['rodadaAtual'] as num?)?.toInt() ?? 1;
    if (dados['etapa'] == null && envios != null) {
      for (final e in envios.docs) {
        final m = e.data()['metodo'];
        if (m == 'seguidoras' && etapa == 'seguidoras') etapa = 'continuo';
        if (m == 'continuo') etapa = 'instantaneo';
      }
      final rodadas = envios.docs.where((e) => e.data()['metodo'] == 'instantaneo').map((e) => (e.data()['rodada'] as num?)?.toInt() ?? 0);
      for (final r in rodadas) { etapa = 'instantaneo'; if (r >= rodadaInstantanea) rodadaInstantanea = r < 10 ? r+1 : 10; }
    }
    registros.clear();
    for (final d in aves?.docs ?? <QueryDocumentSnapshot<Map<String,dynamic>>>[]) {
      final m = d.data(); registros.add(RegistroAve(especieId: m['especieId'] as String, nomeExibicao: m['nomeExibicao'] as String, quantidade: (m['quantidade'] as num).toInt(), dataHora: (m['dataHora'] as Timestamp).toDate(), metodo: m['metodo'] as String, rodadaInstantanea: (m['rodadaInstantanea'] as num?)?.toInt(), identificacaoPendente: m['identificacaoPendente'] == true));
    }
    rota.clear();
    for (final d in rs.docs) { final m = d.data(); final g = m['posicao']; final t = m['dataHora']; if (g is GeoPoint && t is Timestamp) rota.add(PontoRota(latitude:g.latitude,longitude:g.longitude,dataHora:t.toDate())); else if (m['latitude'] is num && m['longitude'] is num && t is Timestamp) rota.add(PontoRota(latitude:(m['latitude'] as num).toDouble(),longitude:(m['longitude'] as num).toDouble(),dataHora:t.toDate())); }
    rota.sort((a,b) => a.dataHora.compareTo(b.dataHora));
    if (dados['status'] == 'finalizado' && fimCenso == null) fimCenso = inicioCenso ?? DateTime.now();
    unawaited(iniciarRastreamento()); notifyListeners();
  }
  String? erroSync;
  StreamSubscription? catalogo;
  void gravar(Future<void> tarefa) {
    _versaoGravacao++; pendentes++; confirmado = false;
    unawaited(tarefa.then<void>((_) { pendentes--; notifyListeners(); }, onError: (Object e) { pendentes--; erroSync = e.toString(); notifyListeners(); }));
  }
  void observador(Map<String,dynamic> dados) => gravar(db.salvar(db.user, dados));
  void criarCampanha(Map<String,dynamic> dados) {
    unawaited(_gpsSubscription?.cancel() ?? Future<void>.value());
    campanhaId = db.user.collection('campanhas').doc().id;
    proximoCensoPrevisto = null; rodadaInstantanea = 1; censoId = null; etapa = "comando"; numeroCenso = 1; registros.clear(); rota.clear(); inicioCenso = null; fimCenso = null;
    gravar(db.salvar(db.campanha(campanhaId!), {...dados, 'inicio': Timestamp.now()}));
    unawaited(iniciarRastreamento());
  }
  DocumentReference<Map<String,dynamic>> get atual => db.campanha(campanhaId!).collection("censos").doc(censoId!);
  void comando(Map<String,dynamic> dados) { etapa = 'seguidoras'; gravar(db.salvar(atual, {'comando': dados, 'dadosComando': dados, 'etapa': etapa, if(rota.isNotEmpty) 'posicao': GeoPoint(rota.last.latitude, rota.last.longitude)})); }
  void enviar(String metodo) {
    final id = metodo == 'instantaneo' ? '${metodo}_$rodadaInstantanea' : '${metodo}_0';
    final batch = FirebaseFirestore.instance.batch();
    batch.set(atual.collection('envios').doc(id), {'metodo': metodo, 'rodada': metodo == 'instantaneo' ? rodadaInstantanea : null, 'dataHora': Timestamp.now(), 'registros': registros.where((r) => r.metodo == metodo && (metodo != 'instantaneo' || r.rodadaInstantanea == rodadaInstantanea)).map((r) => r.toMap()).toList()});
    etapa = metodo == 'seguidoras' ? 'continuo' : 'instantaneo';
    batch.set(atual, {'etapa': etapa, if (metodo == 'instantaneo' && rodadaInstantanea == 10) 'status': 'finalizado', if (metodo == 'instantaneo' && rodadaInstantanea == 10) 'fim': Timestamp.now(), 'rodadaAtual': metodo == 'instantaneo' && rodadaInstantanea < 10 ? rodadaInstantanea+1 : rodadaInstantanea}, SetOptions(merge:true));
    gravar(batch.commit());
  }
  List<Especie> especies = [];
  final List<RegistroAve> registros = [];
  final List<PontoRota> rota = [];

  int numeroCenso = 1;
  DateTime? inicioCenso;
  DateTime? fimCenso;
  DateTime? proximoCensoPrevisto;
  int rodadaInstantanea = 1;

  StreamSubscription<Position>? _gpsSubscription;

  Future<void> inicializar() async {
    syncSub = db.user.snapshots(includeMetadataChanges:true).listen((s) { cache = s.metadata.isFromCache; notifyListeners(); }, onError: (Object e) { erroSync = '$e'; notifyListeners(); });
    especies = await _repository.carregar();

    catalogo = db.listarEspecies().listen((snap) {
      final mapa = {for(final e in especies) e.id:e};
      for(final doc in snap.docs) { mapa[doc.id] = Especie.fromMap(doc.data()); }
      especies = mapa.values.toList();
      unawaited(_repository.salvar(especies)); notifyListeners();
    }, onError: (Object e) { erroSync = e.toString(); notifyListeners(); });
    unawaited(verificarSync());
    notifyListeners();
  }

  void iniciarCensoAgora() {
    registros.clear();
    censoId = db.campanha(campanhaId!).collection("censos").doc().id; etapa = "comando";
    inicioCenso = DateTime.now();
    gravar(db.salvar(atual, {'numero': numeroCenso, 'inicio': Timestamp.fromDate(inicioCenso!), 'status': 'em andamento', 'etapa': etapa, 'rodadaAtual': 1, 'totalRegistros': 0}));
    fimCenso = null;
    proximoCensoPrevisto = null;
    rodadaInstantanea = 1;
    notifyListeners();
  }

  void registrar({
    required Especie especie,
    required int quantidade,
    required String metodo,
    int? rodada,
  }) {
    if (quantidade <= 0) return;
    registros.add(
      RegistroAve(
        especieId: especie.id,
        nomeExibicao: especie.nomeCientifico,
        quantidade: quantidade,
        dataHora: DateTime.now(),
        metodo: metodo,
        rodadaInstantanea: rodada,
        identificacaoPendente: especie.pendente,
      ),
    );
    final batch = FirebaseFirestore.instance.batch();
    batch.set(atual.collection("registros").doc(), registros.last.toMap());
    batch.set(atual, {"totalRegistros": registros.length}, SetOptions(merge:true));
    gravar(batch.commit());
    notifyListeners();
  }

  int totalDaEspecie(String especieId, String metodo, {int? rodada}) {
    return registros
        .where((r) =>
            r.especieId == especieId &&
            r.metodo == metodo &&
            (rodada == null || r.rodadaInstantanea == rodada))
        .fold(0, (soma, r) => soma + r.quantidade);
  }

  Future<Especie> criarSpNova(String descricao) async {
    final especie = Especie(
      id: 'pend_${DateTime.now().microsecondsSinceEpoch}',
      nomeCientifico: descricao.trim().isEmpty ? 'Sp. nova' : descricao.trim(),
      nomeComum: 'Identificação pendente',
      pendente: true,
    );
    especies.add(especie);
    await _repository.salvar(especies);
    gravar(db.salvar(db.user.collection("especies").doc(especies.last.id), especies.last.toMap()));
    notifyListeners();
    return especie;
  }

  Future<void> adicionarEspecieComoAdmin(String cientifico, String comum) async {
    especies.add(
      Especie(
        id: 'adm_${DateTime.now().microsecondsSinceEpoch}',
        nomeCientifico: cientifico.trim(),
        nomeComum: comum.trim(),
      ),
    );
    await _repository.salvar(especies);
    gravar(db.salvar(db.user.collection("especies").doc(especies.last.id), especies.last.toMap()));
    notifyListeners();
  }

  void avancarRodadaInstantanea() {
    if (rodadaInstantanea < 10) {
      rodadaInstantanea++;
      notifyListeners();
    }
  }

  void finalizarCenso() {
    fimCenso = DateTime.now();
    gravar(db.salvar(atual, {"fim": Timestamp.fromDate(fimCenso!), "status": "finalizado"}));
    proximoCensoPrevisto = inicioCenso!.add(const Duration(minutes: 30));
    notifyListeners();
  }

  void iniciarProximoCenso() {
    numeroCenso++;
    iniciarCensoAgora();
  }

  Future<void> iniciarRastreamento() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      return;
    }

    await _gpsSubscription?.cancel();
    _gpsSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 20,
      ),
    ).listen((position) {
      rota.add(PontoRota(
        latitude: position.latitude,
        longitude: position.longitude,
        dataHora: DateTime.now(),
      ));
      if(campanhaId != null) gravar(db.campanha(campanhaId!).collection("rota").doc().set({"posicao": GeoPoint(position.latitude, position.longitude), "dataHora": Timestamp.now()}));
      notifyListeners();
    });
  }

  bool _disposed = false;
  @override void notifyListeners() { if (!_disposed) super.notifyListeners(); }
  @override
  void dispose() {
    _disposed = true;
    syncSub?.cancel();
    catalogo?.cancel();
    _gpsSubscription?.cancel();
    super.dispose();
  }
}
