import 'lugar.dart';

/// Em que ponto está a sessão de um lugar.
enum FaseLugar {
  /// Uma pergunta no ecrã (`3-pergunta-…`, `4-certa`).
  pergunta,

  /// Acabou a volta e falharam algumas (`5-faltam-2`).
  faltam,

  /// As seis certas (`5-lugar-feito` ou `5-carimbado`).
  feito,
}

/// As perguntas de um lugar numa ida (`3` → `5`). Só as que ainda faltam;
/// no fim de cada volta, as que falharam voltam, com as respostas
/// baralhadas, até estarem todas certas. Não há castigo nem limite.
///
/// Imutável: cada toque dá uma sessão nova.
class SessaoLugar {
  SessaoLugar({
    required this.lugar,
    required this.perguntas,
    this.revisao = false,
  }) : indice = 0,
       escolhida = null,
       provincia = null,
       verificada = false,
       erradas = const [];

  const SessaoLugar._({
    required this.lugar,
    required this.perguntas,
    required this.indice,
    required this.escolhida,
    required this.provincia,
    required this.verificada,
    required this.erradas,
    required this.revisao,
  });

  final Lugar lugar;

  /// As perguntas desta volta, pela ordem.
  final List<PerguntaLugar> perguntas;
  final int indice;

  /// A resposta tocada (nas imagens, nas bandeiras ou no texto).
  final int? escolhida;

  /// No mapa, a província tocada.
  final String? provincia;
  final bool verificada;

  /// As falhadas desta volta, que voltam no fim.
  final List<PerguntaLugar> erradas;

  /// Um lugar já feito, a jogar outra vez: nada muda.
  final bool revisao;

  int get total => perguntas.length;
  bool get vazia => perguntas.isEmpty;
  PerguntaLugar get atual => perguntas[indice];

  bool get podeConfirmar =>
      !verificada && (atual.noMapa ? provincia != null : escolhida != null);

  /// Só se sabe depois de [confirmar].
  bool get certa =>
      atual.noMapa ? provincia == atual.provincia : escolhida == atual.certa;

  bool get ultima => indice == perguntas.length - 1;

  /// Depois da última: faltam umas ou estão todas.
  FaseLugar get fase => switch (this) {
    _ when vazia => FaseLugar.feito,
    _ when indice < perguntas.length => FaseLugar.pergunta,
    _ when erradas.isNotEmpty => FaseLugar.faltam,
    _ => FaseLugar.feito,
  };

  SessaoLugar _com({
    int? indice,
    int? escolhida,
    String? provincia,
    bool limparEscolha = false,
    bool? verificada,
    List<PerguntaLugar>? erradas,
  }) => SessaoLugar._(
    lugar: lugar,
    perguntas: perguntas,
    indice: indice ?? this.indice,
    escolhida: limparEscolha ? null : escolhida ?? this.escolhida,
    provincia: limparEscolha ? null : provincia ?? this.provincia,
    verificada: verificada ?? this.verificada,
    erradas: erradas ?? this.erradas,
    revisao: revisao,
  );

  SessaoLugar escolher(int i) => verificada ? this : _com(escolhida: i);

  SessaoLugar escolherProvincia(String nome) =>
      verificada ? this : _com(provincia: nome);

  /// «Confirmar»: a errada fica para o fim desta volta.
  SessaoLugar confirmar() {
    if (!podeConfirmar) return this;
    return _com(
      verificada: true,
      erradas: certa ? erradas : [...erradas, atual],
    );
  }

  /// «Próxima»: a seguinte; depois da última, a [fase] diz o que vem.
  SessaoLugar seguinte() => verificada
      ? _com(indice: indice + 1, limparEscolha: true, verificada: false)
      : this;

  /// «Tentar outra vez»: as falhadas, com as respostas baralhadas por
  /// [baralhar] (que devolve, para cada lugar, a resposta antiga).
  SessaoLugar outraVez(List<int> Function(int quantas) baralhar) =>
      SessaoLugar._(
        lugar: lugar,
        perguntas: [
          for (final p in erradas)
            p.noMapa ? p : p.baralhada(baralhar(p.numeroRespostas)),
        ],
        indice: 0,
        escolhida: null,
        provincia: null,
        verificada: false,
        erradas: const [],
        revisao: revisao,
      );
}
