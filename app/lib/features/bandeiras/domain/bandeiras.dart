/// O jogo das Bandeiras (secção 6.1): os países, o que a pessoa já
/// conhece, as 10 bandeiras de cada jogo, os dois tipos de pergunta e o
/// Dondo. Sem widgets nem servidor: os testes lêem tudo daqui.
library;

import 'dart:math';

import '../../disciplinas/domain/pergunta_quiz.dart';

/// As regras num só sítio.
abstract final class RegrasBandeiras {
  /// Cada jogo tem sempre 10 bandeiras.
  static const perguntas = 10;

  /// Em cada jogo, 7 das que ainda não conhece e 3 para rever.
  static const novas = 7;

  /// Uma bandeira fica conhecida quando a acerta em 2 jogos diferentes.
  static const jogosParaConhecer = 2;

  /// O grupo seguinte abre quando conhece 7 do grupo onde está.
  static const paraAbrirGrupo = 7;

  /// Contra o Dondo: 15 segundos por bandeira.
  static const segundos = 15;

  /// A bandeira de Moçambique só sai em «Toca na bandeira».
  static const mocambique = 'mz';

  /// O Dondo começa a acertar 6 em 10 e fica entre 4 e 9.
  static const dondoInicio = 6;
  static const dondoMinimo = 4;
  static const dondoMaximo = 9;

  /// O Dondo responde entre 3 e 9 segundos.
  static const dondoMaisCedo = Duration(seconds: 3);
  static const dondoMaisTarde = Duration(seconds: 9);
}

/// Um país do jogo (`dados/bandeiras.json`).
class PaisBandeira {
  const PaisBandeira({
    required this.codigo,
    required this.pais,
    required this.de,
    required this.grupo,
    required this.imagem,
  });

  factory PaisBandeira.fromJson(Map<String, Object?> json) => PaisBandeira(
    codigo: json['codigo']! as String,
    pais: json['pais']! as String,
    de: json['de']! as String,
    grupo: json['grupo']! as int,
    imagem: json['imagem']! as String,
  );

  /// `mz`.
  final String codigo;

  /// «Moçambique».
  final String pais;

  /// «de Moçambique», «da Zâmbia», «do Malawi».
  final String de;

  /// 1: Moçambique, vizinhos, Angola, Portugal e Brasil; 2: resto de
  /// África; 3: resto do mundo.
  final int grupo;

  /// `fl_mz.svg`.
  final String imagem;
}

/// O que a pessoa já conhece: por bandeira, em quantos jogos a acertou.
class ConhecidasBandeiras {
  const ConhecidasBandeiras({this.acertos = const {}});

  factory ConhecidasBandeiras.fromJson(Map<String, Object?> json) =>
      ConhecidasBandeiras(
        acertos: {
          for (final MapEntry(:key, :value)
              in (json['acertos'] as Map<String, Object?>? ?? const {}).entries)
            key: value! as int,
        },
      );

  /// Pelo código do país: os jogos diferentes em que a acertou.
  final Map<String, int> acertos;

  bool conhece(String codigo) =>
      (acertos[codigo] ?? 0) >= RegrasBandeiras.jogosParaConhecer;

  /// Quantas conhece.
  int get total => acertos.keys.where(conhece).length;

  /// Depois de um jogo: cada bandeira [acertadas] conta uma vez, por muito
  /// que tenha saído.
  ConhecidasBandeiras depoisDoJogo(Iterable<String> acertadas) =>
      ConhecidasBandeiras(
        acertos: {
          ...acertos,
          for (final codigo in acertadas.toSet())
            codigo: (acertos[codigo] ?? 0) + 1,
        },
      );

  Map<String, Object?> toJson() => {'acertos': acertos};
}

/// O grupo onde a pessoa está: o primeiro de que ainda não conhece 7 (ou
/// todos, se o grupo tem menos). Conhecendo tudo, o último.
int grupoAtual(List<PaisBandeira> todas, ConhecidasBandeiras conhecidas) {
  final grupos = {for (final p in todas) p.grupo}.toList()..sort();
  for (final grupo in grupos) {
    final doGrupo = todas.where((p) => p.grupo == grupo).toList();
    final precisa = min(RegrasBandeiras.paraAbrirGrupo, doGrupo.length);
    final sabe = doGrupo.where((p) => conhecidas.conhece(p.codigo)).length;
    if (sabe < precisa) return grupo;
  }
  return grupos.isEmpty ? 1 : grupos.last;
}

/// As 10 bandeiras de um jogo, dos grupos abertos (até ao [grupo]): 7 das
/// que ainda não conhece e 3 para rever; se faltarem de um lado, completa
/// com o outro. As novas vêm primeiro do grupo onde está. Baralhadas.
List<PaisBandeira> escolherBandeiras(
  List<PaisBandeira> todas,
  ConhecidasBandeiras conhecidas,
  Random sorte, {
  required int grupo,
}) {
  final abertas = todas.where((p) => p.grupo <= grupo).toList()..shuffle(sorte);
  // As novas do grupo onde está à frente das que ficaram para trás.
  final novas = abertas.where((p) => !conhecidas.conhece(p.codigo)).toList()
    ..sort((a, b) => b.grupo.compareTo(a.grupo));
  final rever = abertas.where((p) => conhecidas.conhece(p.codigo)).toList();
  const total = RegrasBandeiras.perguntas;
  final quantasNovas = min(
    novas.length,
    max(RegrasBandeiras.novas, total - rever.length),
  );
  final escolhidas = [
    ...novas.take(quantasNovas),
    ...rever.take(total - quantasNovas),
  ]..shuffle(sorte);
  return escolhidas;
}

/// Uma pergunta das bandeiras com a certa (só nos modos sem servidor) e o
/// «do/da» de cada opção («do Quénia»), para a folha da correcção.
typedef PerguntaComCerta = ({
  PerguntaQuiz pergunta,
  int certa,
  String codigo,
  List<String> de,
});

/// As perguntas dos [paises]: «De que país é?» (quatro nomes) ou «Toca na
/// bandeira do Malawi» (quatro bandeiras), ao acaso; Moçambique só no
/// segundo. As erradas são do mesmo grupo e nunca se repetem.
List<PerguntaComCerta> perguntasDasBandeiras(
  List<PaisBandeira> paises,
  List<PaisBandeira> todas,
  Random sorte,
) => [for (final pais in paises) perguntaDaBandeira(pais, todas, sorte)];

/// Uma pergunta da bandeira de [pais].
PerguntaComCerta perguntaDaBandeira(
  PaisBandeira pais,
  List<PaisBandeira> todas,
  Random sorte,
) {
  final outras =
      todas
          .where((p) => p.grupo == pais.grupo && p.codigo != pais.codigo)
          .toList()
        ..shuffle(sorte);
  final opcoes = [pais, ...outras.take(3)]..shuffle(sorte);
  final certa = opcoes.indexOf(pais);
  final tocar = pais.codigo == RegrasBandeiras.mocambique || sorte.nextBool();
  final pergunta = tocar
      ? PerguntaQuiz(
          id: 'bandeira-${pais.codigo}-tocar',
          enunciado: 'Toca na bandeira ${pais.de}',
          opcoes: [for (final p in opcoes) p.pais],
          imagensOpcoes: [for (final p in opcoes) p.imagem],
          forma: FormaPergunta.escolherImagem,
        )
      : PerguntaQuiz(
          id: 'bandeira-${pais.codigo}-pais',
          enunciado: 'De que país é?',
          opcoes: [for (final p in opcoes) p.pais],
          imagem: pais.imagem,
          forma: FormaPergunta.imagem,
        );
  return (
    pergunta: pergunta,
    certa: certa,
    codigo: pais.codigo,
    de: [for (final p in opcoes) p.de],
  );
}

/// Uma resposta do Dondo: a opção e quando responde.
typedef RespostaDondo = ({int escolhida, Duration tempo});

/// Antes do jogo, o Dondo sorteia as respostas: acerta exactamente [nivel]
/// das [perguntas], ao acaso; nas outras escolhe uma errada. Nunca vê o
/// que a pessoa responde.
List<RespostaDondo> sortearDondo(
  int nivel,
  List<PerguntaComCerta> perguntas,
  Random sorte,
) {
  final certas = ([
    for (var i = 0; i < perguntas.length; i++) i,
  ]..shuffle(sorte)).take(nivel.clamp(0, perguntas.length)).toSet();
  final cedo = RegrasBandeiras.dondoMaisCedo.inMilliseconds;
  final tarde = RegrasBandeiras.dondoMaisTarde.inMilliseconds;
  return [
    for (final (i, p) in perguntas.indexed)
      (
        escolhida: certas.contains(i)
            ? p.certa
            : _outra(p.certa, p.pergunta.opcoes.length, sorte),
        tempo: Duration(milliseconds: cedo + sorte.nextInt(tarde - cedo + 1)),
      ),
  ];
}

int _outra(int certa, int opcoes, Random sorte) {
  final i = sorte.nextInt(opcoes - 1);
  return i >= certa ? i + 1 : i;
}

/// O nível do Dondo no jogo seguinte: se a pessoa ganhou, sobe 1; se
/// perdeu, desce 1; no empate fica. Sempre entre 4 e 9.
int proximoNivelDondo(int nivel, {required int tu, required int dondo}) {
  final seguinte = tu > dondo
      ? nivel + 1
      : tu < dondo
      ? nivel - 1
      : nivel;
  return seguinte.clamp(
    RegrasBandeiras.dondoMinimo,
    RegrasBandeiras.dondoMaximo,
  );
}
