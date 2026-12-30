import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../disciplinas/data/repositorio_quiz.dart';
import '../../disciplinas/domain/fonte_ronda.dart';
import '../domain/duelo.dart';

/// As batalhas 1 contra 1.
///
/// Regras do fluxo: a pontuação e as respostas são do servidor, e o cliente
/// não recebe a resposta certa de uma pergunta antes de responder. Sem
/// servidor por agora: [RepositorioDuelosFalso] faz esse papel, com um
/// adversário simulado (como no protótipo).
abstract interface class RepositorioDuelos {
  /// Procura alguém para a Batalha rápida: primeiro do teu nível e, a meio
  /// de [RegrasDuelo.procura], de qualquer nível. Se ninguém aparecer a
  /// tempo, o encontro é com o [Jogador.dondo] (treino). Com [contra], é a
  /// desforra contra essa pessoa.
  Future<Encontro> procurar({String? contra});

  /// «Cancelar»: sai da fila.
  Future<void> sair();

  /// Começa a batalha: as perguntas misturadas, sem a resposta certa.
  /// Devolve `null` se o adversário saiu antes do início (volta-se a
  /// procurar, sem penalizar ninguém). Num [Encontro.desafio], são as
  /// mesmas 10 perguntas para os dois.
  Future<DueloNovo?> comecar(Encontro encontro);

  /// Manda a resposta da pergunta [pergunta]; [escolhida] é `null` se o
  /// tempo acabou. Responde quando o adversário também respondeu (ou o
  /// tempo dele acabou), com a correcção e se ele acertou. Num desafio que
  /// o amigo ainda não jogou, responde logo, sem as certas dele. O servidor é que
  /// conta o tempo: fora dele, a resposta conta como errada.
  Future<RespostaDuelo> responder(
    String duelo,
    String pergunta,
    int? escolhida,
  );

  /// Sair a meio: conta como derrota (o adversário ganha).
  Future<void> desistir(String duelo);
}

/// Sem servidor: as perguntas vêm do banco do quiz e o adversário acerta
/// cada uma com a probabilidade [acertoAdversario].
class RepositorioDuelosFalso implements RepositorioDuelos {
  RepositorioDuelosFalso({
    required this._quiz,
    Random? sorte,
    this.espera = const Duration(milliseconds: 2500),
    this.esperaAdversario = const Duration(milliseconds: 1200),
    this.acertoAdversario = 0.6,
    this.ninguem = false,
    this.adversarioSai = false,
  }) : _sorte = sorte ?? Random();

  final RepositorioQuiz _quiz;
  final Random _sorte;

  /// O tempo até aparecer alguém.
  final Duration espera;

  /// O tempo que o adversário leva a responder («À espera de Nelson…»).
  final Duration esperaAdversario;
  final double acertoAdversario;

  /// Ninguém aparece: ao fim de [RegrasDuelo.procura], o Dondo.
  final bool ninguem;

  /// O próximo adversário sai antes do início (só uma vez).
  bool adversarioSai;

  /// Na fila: entre procurar e começar (ou sair).
  bool get naFila => _naFila;
  var _naFila = false;

  /// O teu nível e as tuas vitórias, como o servidor os mandaria.
  static const nivel = 'Iniciante';
  static const vitorias = 12;

  /// Os colegas dos ecrãs.
  static const adversarios = [
    Jogador(
      id: 'me',
      nome: 'Mércia',
      iniciais: 'ME',
      nivel: 'Iniciante',
      vitorias: 9,
    ),
    Jogador(
      id: 'nl',
      nome: 'Nelson',
      iniciais: 'NL',
      nivel: 'Iniciante',
      vitorias: 14,
    ),
    Jogador(
      id: 'ne',
      nome: 'Neusa',
      iniciais: 'NE',
      nivel: 'Médio',
      vitorias: 21,
    ),
  ];

  var _contador = 0;
  _Jogo? _jogo;

  @override
  Future<Encontro> procurar({String? contra}) async {
    _naFila = true;
    await Future<void>.delayed(ninguem ? RegrasDuelo.procura : espera);
    Encontro com(Jogador adversario) =>
        Encontro(adversario: adversario, nivel: nivel, vitorias: vitorias);
    // Ninguém apareceu, ou é a desforra de um treino: o Dondo.
    if (ninguem || contra == Jogador.dondo.id) return com(Jogador.dondo);
    for (final pessoa in adversarios) {
      if (pessoa.id == contra) return com(pessoa);
    }
    return com(adversarios[_sorte.nextInt(adversarios.length)]);
  }

  @override
  Future<void> sair() async => _naFila = false;

  @override
  Future<DueloNovo?> comecar(Encontro encontro) async {
    final desafio = encontro.desafio;
    if (adversarioSai && !encontro.treino && desafio == null) {
      adversarioSai = false;
      return null;
    }
    _naFila = false;
    final perguntas = await _quiz.novaRonda(
      const FonteMistura(RegrasDuelo.perguntas),
    );
    final id = 'duelo-${++_contador}';
    _jogo = _Jogo(
      id: id,
      perguntas: [for (final p in perguntas) p.id],
      desafio: desafio != null,
      semAdversario: desafio != null && !desafio.amigoJogou,
    );
    return DueloNovo(id: id, perguntas: perguntas);
  }

  @override
  Future<RespostaDuelo> responder(
    String duelo,
    String pergunta,
    int? escolhida,
  ) async {
    final jogo = _jogo;
    if (jogo == null ||
        jogo.id != duelo ||
        jogo.respondidas.contains(pergunta)) {
      throw StateError('A pergunta $pergunta não está em jogo.');
    }
    // A chave fica no banco: pede-se a correcção como o servidor faria.
    final correcao = await _quiz.verificar(pergunta, escolhida ?? 0);
    // O adversário ainda está a pensar (num desafio, já jogou ou joga
    // depois).
    if (!jogo.desafio &&
        escolhida != null &&
        esperaAdversario > Duration.zero) {
      await Future<void>.delayed(esperaAdversario);
    }
    final resposta = RespostaDuelo(
      escolhida: escolhida,
      indiceCerto: correcao.indiceCerto,
      adversarioCerta: jogo.semAdversario
          ? null
          : _sorte.nextDouble() < acertoAdversario,
      explicacao: correcao.explicacao,
    );
    jogo.respondidas.add(pergunta);
    // A última: o servidor guarda o resultado e, se não for treino com o
    // Dondo, conta-o para a liga.
    if (jogo.respondidas.length == jogo.perguntas.length) _jogo = null;
    return resposta;
  }

  @override
  Future<void> desistir(String duelo) async {
    if (_jogo?.id == duelo) _jogo = null;
    desistencias++;
  }

  /// As batalhas abandonadas a meio (cada uma é uma derrota).
  var desistencias = 0;
}

/// A batalha em curso, do lado do «servidor».
class _Jogo {
  _Jogo({
    required this.id,
    required this.perguntas,
    required this.desafio,
    required this.semAdversario,
  });

  final String id;
  final List<String> perguntas;

  /// Um desafio: cada um joga quando pode.
  final bool desafio;

  /// O amigo ainda não jogou.
  final bool semAdversario;
  final respondidas = <String>{};
}

final repositorioDuelosProvider = Provider<RepositorioDuelos>(
  (ref) => RepositorioDuelosFalso(quiz: ref.watch(repositorioQuizProvider)),
);
