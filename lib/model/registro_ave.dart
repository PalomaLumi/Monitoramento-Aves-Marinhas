class RegistroAve {
  final String especieId;
  final String nomeExibicao;
  final int quantidade;
  final DateTime dataHora;
  final String metodo;
  final int? rodadaInstantanea;
  final bool identificacaoPendente;

  Map<String,dynamic> toMap() => {"especieId": especieId, "nomeExibicao": nomeExibicao, "quantidade": quantidade, "dataHora": dataHora, "metodo": metodo, "rodadaInstantanea": rodadaInstantanea, "identificacaoPendente": identificacaoPendente};

  const RegistroAve({
    required this.especieId,
    required this.nomeExibicao,
    required this.quantidade,
    required this.dataHora,
    required this.metodo,
    this.rodadaInstantanea,
    this.identificacaoPendente = false,
  });
}
