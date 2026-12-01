import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../model/especie.dart';
import '../util/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/census_progress.dart';
import '../widgets/contador_especie.dart';
import 'finalizado_screen.dart';

class MetodoScreen extends StatefulWidget {
  const MetodoScreen({super.key, required this.metodo});
  final String metodo;

  @override
  State<MetodoScreen> createState() => _MetodoScreenState();
}

class _MetodoScreenState extends State<MetodoScreen> {
  final busca = TextEditingController();
  Duration restante = Duration.zero;
  Timer? timer;

  bool get temporizado => widget.metodo == 'continuo' || widget.metodo == 'instantaneo';

  @override
  void initState() {
    super.initState();
    if (widget.metodo == 'continuo') restante = const Duration(minutes: 10);
    if (widget.metodo == 'instantaneo') restante = const Duration(minutes: 1);
    if (temporizado) {
      timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted || restante.inSeconds <= 0) return;
        setState(() => restante -= const Duration(seconds: 1));
      });
    }
  }

  String get titulo => switch (widget.metodo) {
        'seguidoras' => 'Aves Seguidoras',
        'continuo' => 'Censo Contínuo',
        _ => 'Censo Instantâneo',
      };

  int get etapa => switch (widget.metodo) {
        'seguidoras' => 0,
        'continuo' => 1,
        _ => 2,
      };

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final filtro = busca.text.toLowerCase();
    final especies = state.especies
        .where((e) => e.nomeCientifico.toLowerCase().contains(filtro) || e.nomeComum.toLowerCase().contains(filtro))
        .toList();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(titulo),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 18),
            child: Center(child: Text('Censo Nº ${state.numeroCenso}', style: const TextStyle(fontWeight: FontWeight.w700))),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 22),
        children: [
          const Text('Ao reabrir uma etapa interrompida, o cronômetro reinicia; confira o esforço antes de enviar.'),
          if (widget.metodo == 'continuo') _timerCard('Timer', 'Janela de observação', _tempo(restante)),
          if (widget.metodo == 'instantaneo')
            _timerCard('Contagem ${state.rodadaInstantanea} de 10', 'Intervalo desta contagem', _tempo(restante)),
          if (widget.metodo == 'seguidoras')
            _instructionCard('Registre as aves que acompanham a embarcação durante este censo.'),
          const SizedBox(height: 16),
          TextField(
            controller: busca,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search, color: AppColors.blue),
              hintText: 'Buscar espécie',
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.format_list_bulleted, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text('Clique na espécie avistada', style: Theme.of(context).textTheme.bodyMedium),
              ),
            ],
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _novaEspecie(context),
            icon: const Icon(Icons.add),
            label: const Text('SP. NOVA / NÃO ENCONTRADA'),
          ),
          const SizedBox(height: 14),
          ...especies.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _cardEspecie(context, state, e),
              )),
          const SizedBox(height: 10),
          FilledButton(
            onPressed: () => _avancar(context, state),
            child: Text(widget.metodo == 'instantaneo' ? 'ENVIAR ESTA CONTAGEM' : 'ENVIAR E CONTINUAR'),
          ),
        ],
      ),
      bottomNavigationBar: CensusProgress(current: etapa),
    );
  }

  Widget _timerCard(String label, String subtitle, String time) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
      decoration: BoxDecoration(color: AppColors.bluePale, borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
              const Row(
                children: [
                  Icon(Icons.play_arrow_rounded, size: 20, color: AppColors.muted),
                  SizedBox(width: 12),
                  Icon(Icons.pause_rounded, size: 20, color: AppColors.muted),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(time, style: const TextStyle(fontSize: 34, height: 1, fontWeight: FontWeight.w800, color: AppColors.text)),
          const SizedBox(height: 5),
          Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        ],
      ),
    );
  }

  Widget _instructionCard(String text) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: AppColors.bluePale, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: AppColors.blue),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  Widget _cardEspecie(BuildContext context, AppState state, Especie especie) {
    final rodada = widget.metodo == 'instantaneo' ? state.rodadaInstantanea : null;
    final total = state.totalDaEspecie(especie.id, widget.metodo, rodada: rodada);
    return Card(
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        title: Text(
          especie.nomeCientifico,
          style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 15, color: AppColors.text),
        ),
        subtitle: especie.nomeComum.isEmpty
            ? null
            : Text(
                especie.pendente ? 'Identificação pendente' : especie.nomeComum,
                style: const TextStyle(fontSize: 12, color: AppColors.muted),
              ),
        trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
        children: [
          ContadorEspecie(
            total: total,
            onAdicionar: (qtd) => state.registrar(
              especie: especie,
              quantidade: qtd,
              metodo: widget.metodo,
              rodada: rodada,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _novaEspecie(BuildContext context) async {
    final controller = TextEditingController();
    final descricao = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sp. nova'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Descrição ou nome provisório'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, controller.text), child: const Text('Criar pendente')),
        ],
      ),
    );
    if (descricao != null && context.mounted) {
      await context.read<AppState>().criarSpNova(descricao);
    }
  }

  void _avancar(BuildContext context, AppState state) {
    state.enviar(widget.metodo);
    if (widget.metodo == 'seguidoras') {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MetodoScreen(metodo: 'continuo')));
      return;
    }
    if (widget.metodo == 'continuo') {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MetodoScreen(metodo: 'instantaneo')));
      return;
    }
    if (state.rodadaInstantanea < 10) {
      state.avancarRodadaInstantanea();
      setState(() => restante = const Duration(minutes: 1));
    } else {
      state.finalizarCenso();
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const FinalizadoScreen()));
    }
  }

  String _tempo(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    timer?.cancel();
    busca.dispose();
    super.dispose();
  }
}
