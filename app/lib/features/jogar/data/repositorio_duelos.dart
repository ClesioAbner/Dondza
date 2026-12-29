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
  /// procurar, sem penalizar ninguém).
  Future<DueloNovo?> comecar(Encontro encontro);

  /// Manda a resposta da pergunta [pergunta]; [escolhida] é `null` se o
  /// tempo acabou. Devolve a correcção e se o adversário acertou.
  Future<RespostaDuelo> responder(
    String duelo,
    String pergunta,
    int? escolhida,
  );
}

/// Sem servidor: as perguntas vêm do banco do quiz e o adversário acerta
/// cada uma com a probabilidade [acertoAdversario].
class RepositorioDuelosFalso implements RepositorioDuelos {
  RepositorioDuelosFalso({
    required this._quiz,
    Random? sorte,
    this.espera = const Duration(milliseconds: 2500),
    this.acertoAdversario = 0.6,
    this.ninguem = false,
    this.adversarioSai = false,
  }) : _sorte = sorte ?? Random();

  final RepositorioQuiz _quiz;
  final Random _sorte;

  /// O tempo até aparecer alguém.
  final Duration espera;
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
      id: 'ad',
      nome: 'Adélia',
      iniciais: 'AD',
      nivel: 'Iniciante',
      vitorias: 9,
    ),
    Jogador(
      id: 'mk',
      nome: 'Mário',
      iniciais: 'MK',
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
    if (ninguem) return com(Jogador.dondo);
    for (final pessoa in adversarios) {
      if (pessoa.id == contra) return com(pessoa);
    }
    return com(adversarios[_sorte.nextInt(adversarios.length)]);
  }

  @override
  Future<void> sair() async => _naFila = false;

  @override
  Future<DueloNovo?> comecar(Encontro encontro) async {
    if (adversarioSai && !encontro.treino) {
      adversarioSai = false;
      return null;
    }
    _naFila = false;
    final perguntas = await _quiz.novaRonda(
      const FonteMistura(RegrasDuelo.perguntas),
    );
    final id = 'duelo-${++_contador}';
    _jogo = _Jogo(id: id, perguntas: [for (final p in perguntas) p.id]);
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
    final resposta = RespostaDuelo(
      escolhida: escolhida,
      indiceCerto: correcao.indiceCerto,
      adversarioCerta: _sorte.nextDouble() < acertoAdversario,
    );
    jogo.respondidas.add(pergunta);
    // A última: o servidor guarda o resultado e, se não for treino com o
    // Dondo, conta-o para a liga.
    if (jogo.respondidas.length == jogo.perguntas.length) _jogo = null;
    return resposta;
  }
}

/// A batalha em curso, do lado do «servidor».
class _Jogo {
  _Jogo({required this.id, required this.perguntas});

  final String id;
  final List<String> perguntas;
  final respondidas = <String>{};
}

final repositorioDuelosProvider = Provider<RepositorioDuelos>(
  (ref) => RepositorioDuelosFalso(quiz: ref.watch(repositorioQuizProvider)),
);
