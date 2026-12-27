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
  /// Procura um adversário para [disciplina]; com [contra], é a desforra
  /// contra essa pessoa.
  Future<Jogador> procurar(String disciplina, {String? contra});

  /// Começa a batalha: as perguntas, sem a resposta certa.
  Future<DueloNovo> comecar(String disciplina, Jogador adversario);

  /// Manda a resposta da pergunta [pergunta]; [escolhida] é `null` se o
  /// tempo acabou. Devolve a correcção e se o adversário acertou.
  Future<RespostaDuelo> responder(
    String duelo,
    String pergunta,
    int? escolhida,
  );

  /// As últimas batalhas, da mais recente para a mais antiga.
  Future<List<BatalhaPassada>> ultimas();
}

/// Sem servidor: as perguntas vêm do banco do quiz e o adversário acerta
/// cada uma com a probabilidade [acertoAdversario].
class RepositorioDuelosFalso implements RepositorioDuelos {
  RepositorioDuelosFalso({
    required this._quiz,
    Random? sorte,
    this.espera = const Duration(milliseconds: 2500),
    this.acertoAdversario = 0.6,
    List<BatalhaPassada>? historico,
  }) : _sorte = sorte ?? Random(),
       _historico = [...(historico ?? exemplo)];

  final RepositorioQuiz _quiz;
  final Random _sorte;

  /// O tempo de «A procurar adversário…».
  final Duration espera;
  final double acertoAdversario;

  final List<BatalhaPassada> _historico;

  /// Quantas «Últimas batalhas» se mostram.
  static const quantasUltimas = 3;

  /// Os colegas dos ecrãs.
  static const adversarios = [
    Jogador(id: 'ad', nome: 'Adélia', iniciais: 'AD'),
    Jogador(id: 'mk', nome: 'Mário', iniciais: 'MK'),
    Jogador(id: 'ne', nome: 'Neusa', iniciais: 'NE'),
  ];

  /// As duas batalhas do PNG de Batalhas.
  static const exemplo = [
    BatalhaPassada(
      adversario: Jogador(id: 'ad', nome: 'Adélia', iniciais: 'AD'),
      disciplina: 'mat',
      tu: 6,
      outro: 4,
    ),
    BatalhaPassada(
      adversario: Jogador(id: 'mk', nome: 'Mário', iniciais: 'MK'),
      disciplina: 'por',
      tu: 3,
      outro: 5,
    ),
  ];

  var _contador = 0;
  _Jogo? _jogo;

  @override
  Future<Jogador> procurar(String disciplina, {String? contra}) async {
    await Future<void>.delayed(espera);
    for (final pessoa in adversarios) {
      if (pessoa.id == contra) return pessoa;
    }
    return adversarios[_sorte.nextInt(adversarios.length)];
  }

  @override
  Future<DueloNovo> comecar(String disciplina, Jogador adversario) async {
    final perguntas = await _quiz.novaRonda(
      FonteTreino(disciplina: disciplina, quantidade: RegrasDuelo.perguntas),
    );
    final id = 'duelo-${++_contador}';
    _jogo = _Jogo(
      id: id,
      disciplina: disciplina,
      adversario: adversario,
      perguntas: [for (final p in perguntas) p.id],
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
    final resposta = RespostaDuelo(
      escolhida: escolhida,
      indiceCerto: correcao.indiceCerto,
      adversarioCerta: _sorte.nextDouble() < acertoAdversario,
    );
    jogo.respondidas.add(pergunta);
    if (resposta.certa) jogo.tu++;
    if (resposta.adversarioCerta) jogo.outro++;
    if (jogo.respondidas.length == jogo.perguntas.length) {
      _historico.insert(
        0,
        BatalhaPassada(
          adversario: jogo.adversario,
          disciplina: jogo.disciplina,
          tu: jogo.tu,
          outro: jogo.outro,
        ),
      );
      _jogo = null;
    }
    return resposta;
  }

  @override
  Future<List<BatalhaPassada>> ultimas() async =>
      List.unmodifiable(_historico.take(quantasUltimas));
}

/// A batalha em curso, do lado do «servidor».
class _Jogo {
  _Jogo({
    required this.id,
    required this.disciplina,
    required this.adversario,
    required this.perguntas,
  });

  final String id;
  final String disciplina;
  final Jogador adversario;
  final List<String> perguntas;
  final respondidas = <String>{};
  var tu = 0;
  var outro = 0;
}

final repositorioDuelosProvider = Provider<RepositorioDuelos>(
  (ref) => RepositorioDuelosFalso(quiz: ref.watch(repositorioQuizProvider)),
);

/// As «Últimas batalhas» de Batalhas.
final ultimasBatalhasProvider =
    FutureProvider.autoDispose<List<BatalhaPassada>>(
      (ref) => ref.watch(repositorioDuelosProvider).ultimas(),
      retry: (_, _) => null,
    );
