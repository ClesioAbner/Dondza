/// As dicas da Volta ao mundo: 3 por dia, que voltam à meia-noite de
/// Maputo. Pedir outra vez a mesma não gasta. Não há dicas nas batalhas.
library;

class DicasDoDia {
  const DicasDoDia({this.dia = '', this.pedidas = const {}});

  factory DicasDoDia.fromJson(Map<String, Object?> json) => DicasDoDia(
    dia: json['dia'] as String? ?? '',
    pedidas: (json['pedidas'] as Map? ?? const {}).cast<String, String>(),
  );

  /// As dicas de cada dia.
  static const porDia = 3;

  /// Maputo está sempre em UTC+2 (sem hora de Verão).
  static const _fusoMaputo = Duration(hours: 2);

  /// O dia destas dicas em Maputo: «2026-12-29».
  final String dia;

  /// As dicas já pedidas nesse dia: o id da pergunta e o texto.
  final Map<String, String> pedidas;

  /// O dia em Maputo no instante [agora], seja qual for a hora do
  /// telemóvel.
  static String diaEmMaputo(DateTime agora) {
    final maputo = agora.toUtc().add(_fusoMaputo);
    String dois(int n) => n.toString().padLeft(2, '0');
    return '${maputo.year}-${dois(maputo.month)}-${dois(maputo.day)}';
  }

  /// As de [hoje]: noutro dia, as dicas voltam todas.
  DicasDoDia em(String hoje) => hoje == dia ? this : DicasDoDia(dia: hoje);

  int get restantes => (porDia - pedidas.length).clamp(0, porDia);

  /// A dica já pedida para esta pergunta, se houver.
  String? daPergunta(String idPergunta) => pedidas[idPergunta];

  /// Pode mostrar a dica de [idPergunta]: já pedida, ou ainda há dicas.
  bool podePedir(String idPergunta) =>
      pedidas.containsKey(idPergunta) || restantes > 0;

  DicasDoDia comDica(String idPergunta, String texto) =>
      DicasDoDia(dia: dia, pedidas: {...pedidas, idPergunta: texto});

  Map<String, Object?> toJson() => {'dia': dia, 'pedidas': pedidas};
}
