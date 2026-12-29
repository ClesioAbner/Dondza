import 'dart:math';

import 'package:dondza/core/relogio.dart';
import 'package:dondza/features/disciplinas/data/repositorio_quiz.dart';
import 'package:dondza/features/disciplinas/domain/fonte_ronda.dart';
import 'package:dondza/features/disciplinas/domain/pergunta_quiz.dart';
import 'package:dondza/features/jogar/controlador_duelo.dart';
import 'package:dondza/features/jogar/data/repositorio_duelos.dart';
import 'package:dondza/features/jogar/domain/duelo.dart';
import 'package:dondza/features/jogar/fim_duelo_screen.dart';
import 'package:dondza/features/progresso/controlador_registo.dart';
import 'package:dondza/features/progresso/data/repositorio_registo.dart';
import 'package:dondza/features/progresso/domain/registo_estudo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/dados_jogar.dart';
import '../support/sessao.dart';

/// A aba Jogar e as batalhas 1 contra 1 (etapa 6): a sequência de dias, a
/// lista «Hoje», o placar, o adversário simulado e o fim.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('diasSeguidos', () {
    DiaEstudo dia(int antes, {int respostas = 5}) => DiaEstudo(
      dia: DateTime(agoraTeste.year, agoraTeste.month, agoraTeste.day - antes),
      respostas: respostas,
      certas: 0,
    );

    test('conta de hoje para trás até ao primeiro dia sem jogar', () {
      expect(
        diasSeguidos([dia(0), dia(1), dia(2), dia(4)], hoje: agoraTeste),
        3,
      );
    });

    test('hoje ainda sem jogar não corta a sequência de ontem', () {
      expect(diasSeguidos([dia(1), dia(2)], hoje: agoraTeste), 2);
    });

    test('um dia sem respostas não conta', () {
      expect(diasSeguidos([dia(0), dia(1, respostas: 0)], hoje: agoraTeste), 1);
      expect(diasSeguidos(const [], hoje: agoraTeste), 0);
    });

    test('atravessa a mudança de mês', () {
      final primeiro = DateTime(2026, 12, 1, 9);
      expect(
        diasSeguidos([
          DiaEstudo(dia: DateTime(2026, 12), respostas: 3, certas: 1),
          DiaEstudo(dia: DateTime(2026, 11, 30), respostas: 3, certas: 1),
        ], hoje: primeiro),
        2,
      );
    });
  });

  group('PartidaDuelo', () {
    const pergunta = PerguntaQuiz(id: 'p1', enunciado: '?', opcoes: ['a', 'b']);
    const partida = PartidaDuelo(
      id: 'd',
      disciplina: 'mat',
      adversario: Jogador(id: 'ad', nome: 'Adélia', iniciais: 'AD'),
      perguntas: [pergunta, pergunta],
    );

    test('escolher → corrigir → seguinte soma os pontos dos dois', () {
      final escolhida = partida.escolher(1);
      expect(escolhida.escolhida, 1);
      final corrigida = escolhida.corrigir(
        const RespostaDuelo(
          escolhida: 1,
          indiceCerto: 1,
          adversarioCerta: true,
        ),
      );
      expect((corrigida.pontosTu, corrigida.pontosAdversario), (1, 1));
      // Depois de responder não se troca a escolha.
      expect(corrigida.escolher(0).escolhida, 1);

      final seguinte = corrigida.seguinte();
      expect(seguinte.indice, 1);
      expect(seguinte.escolhida, isNull);
      expect(seguinte.respondida, isFalse);
      expect(seguinte.ultima, isTrue);
    });

    test('sem responder não avança', () {
      expect(partida.escolher(0).seguinte().indice, 0);
    });

    test('o tempo acabou conta como errada', () {
      final esgotada = partida.corrigir(
        const RespostaDuelo(
          escolhida: null,
          indiceCerto: 0,
          adversarioCerta: false,
        ),
      );
      expect(esgotada.esgotada, isTrue);
      expect(esgotada.pontosTu, 0);
    });

    test('resultado e XP', () {
      expect(ResultadoDuelo.de(6, 4), ResultadoDuelo.vitoria);
      expect(ResultadoDuelo.de(3, 5), ResultadoDuelo.derrota);
      expect(ResultadoDuelo.de(2, 2), ResultadoDuelo.empate);
      expect(partidaPng(tu: 6, adversario: 4).xp, 60);
    });
  });

  group('TextosFimDuelo', () {
    test('vitória, derrota e empate', () {
      final vitoria = TextosFimDuelo.de(partidaPng(tu: 6, adversario: 4));
      expect(
        (vitoria.titulo, vitoria.subtitulo, vitoria.mascote),
        ('Ganhaste!', 'Por duas respostas. Boa batalha.', 'masc_festa.png'),
      );
      final derrota = TextosFimDuelo.de(partidaPng(tu: 3, adversario: 4));
      expect(
        (derrota.titulo, derrota.subtitulo, derrota.mascote),
        ('Perdeste', 'Por uma resposta. Pede a desforra.', 'masc_pensa.png'),
      );
      final empate = TextosFimDuelo.de(partidaPng(tu: 4, adversario: 4));
      expect(
        (empate.titulo, empate.subtitulo, empate.mascote),
        ('Empate!', 'Os dois com 4 certas. Joga a desforra.', 'masc_boa.png'),
      );
      expect(
        TextosFimDuelo.de(partidaPng(tu: 7, adversario: 2)).subtitulo,
        'Por 5 respostas. Boa batalha.',
      );
    });

    test('contra o Dondo diz sempre que foi treino', () {
      PartidaDuelo comDondo(int tu, int dondo) => PartidaDuelo(
        id: 'd',
        disciplina: FonteMistura.id,
        adversario: Jogador.dondo,
        perguntas: const [],
        pontosTu: tu,
        pontosAdversario: dondo,
      );
      final vitoria = TextosFimDuelo.de(comDondo(6, 4));
      expect(
        (vitoria.titulo, vitoria.subtitulo),
        ('Ganhaste ao Dondo!', 'Foi um treino: não conta para a liga.'),
      );
      expect(TextosFimDuelo.de(comDondo(2, 5)).titulo, 'O Dondo ganhou');
      expect(TextosFimDuelo.de(comDondo(3, 3)).titulo, 'Empate com o Dondo');
    });
  });

  group('RepositorioDuelosFalso', () {
    test('as perguntas chegam misturadas e sem a resposta certa', () async {
      final repo = duelosTeste();
      final duelo = (await repo.comecar(encontroAdelia))!;
      expect(duelo.perguntas, hasLength(RegrasDuelo.perguntas));
      // PerguntaQuiz só tem enunciado e opções: a certa vem na resposta.
      final resposta = await repo.responder(
        duelo.id,
        duelo.perguntas.first.id,
        1,
      );
      expect(resposta.indiceCerto, 1);
      expect(resposta.certa, isTrue);
    });

    test('não aceita a mesma pergunta duas vezes', () async {
      final repo = duelosTeste();
      final duelo = (await repo.comecar(encontroAdelia))!;
      final id = duelo.perguntas.first.id;
      await repo.responder(duelo.id, id, 0);
      expect(() => repo.responder(duelo.id, id, 1), throwsStateError);
      expect(() => repo.responder('outro', id, 1), throwsStateError);
    });

    test('procurar põe na fila; sair ou começar tira', () async {
      final repo = duelosTeste();
      final encontro = await repo.procurar();
      expect(repo.naFila, isTrue);
      expect(encontro.treino, isFalse);
      expect(encontro.nivel, RepositorioDuelosFalso.nivel);
      await repo.sair();
      expect(repo.naFila, isFalse);

      await repo.comecar(await repo.procurar());
      expect(repo.naFila, isFalse);
    });

    test('a desforra é contra a mesma pessoa', () async {
      final repo = duelosTeste();
      expect((await repo.procurar(contra: 'mk')).adversario.nome, 'Mário');
    });

    test('se o adversário sai, começar dá nada (só uma vez)', () async {
      final repo = duelosTeste(adversarioSai: true);
      expect(await repo.comecar(encontroAdelia), isNull);
      expect(await repo.comecar(encontroAdelia), isNotNull);
    });

    test('o Dondo nunca sai e diz que é treino', () async {
      final repo = duelosTeste(adversarioSai: true);
      expect(encontroDondo.treino, isTrue);
      expect(Jogador.dondo.bot, isTrue);
      expect(await repo.comecar(encontroDondo), isNotNull);
    });

    test('o banco verdadeiro dá treinos do tamanho pedido', () async {
      final quiz = RepositorioQuizLocal(sorte: Random(3));
      final treino = await quiz.novaRonda(
        const FonteTreino(disciplina: 'fis', quantidade: 5),
      );
      expect(treino, hasLength(5));
      expect(treino.every((p) => p.id.startsWith('fis-')), isTrue);
    });

    test('o banco verdadeiro mistura as disciplinas', () async {
      final quiz = RepositorioQuizLocal(sorte: Random(3));
      final ronda = await quiz.novaRonda(
        const FonteMistura(RegrasDuelo.perguntas),
      );
      expect(ronda, hasLength(RegrasDuelo.perguntas));
      final disciplinas = {for (final p in ronda) p.id.split('-').first};
      expect(disciplinas.length, greaterThan(1));
    });
  });

  group('ControladorDuelo', () {
    ProviderContainer container({double acerto = 0}) {
      final c = ProviderContainer(
        overrides: [
          relogioProvider.overrideWithValue(() => agoraTeste),
          repositorioDuelosProvider.overrideWithValue(
            duelosTeste(acerto: acerto),
          ),
          repositorioRegistoProvider.overrideWithValue(
            RepositorioRegistoMemoria(const []),
          ),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('uma batalha inteira conta as respostas do dia', () async {
      final c = container(acerto: 1);
      final controlador = c.read(controladorDueloProvider.notifier);
      await controlador.comecar(encontroAdelia);
      for (var i = 0; i < RegrasDuelo.perguntas; i++) {
        // «x = 4» é a certa das perguntas do PNG.
        controlador.escolher(i.isEven ? 1 : 0);
        await controlador.verificar();
        controlador.seguinte();
      }
      final partida = c.read(controladorDueloProvider)!;
      expect(partida.terminada, isTrue);
      expect((partida.pontosTu, partida.pontosAdversario), (5, 10));
      await Future<void>.delayed(Duration.zero);
      final dia = c.read(registoProvider).single;
      expect((dia.respostas, dia.certas), (10, 5));
      // As misturadas contam no dia, não no boletim de uma disciplina.
      expect(dia.disciplinas, isEmpty);
      expect(partida.resultado, ResultadoDuelo.derrota);
    });

    test('sem escolha, «Verificar» não manda nada', () async {
      final c = container();
      final controlador = c.read(controladorDueloProvider.notifier);
      await controlador.comecar(encontroAdelia);
      await controlador.verificar();
      expect(c.read(controladorDueloProvider)!.respondida, isFalse);
    });

    test('o tempo a acabar conta como errada', () async {
      final c = container();
      final controlador = c.read(controladorDueloProvider.notifier);
      await controlador.comecar(encontroAdelia);
      controlador.escolher(1);
      await controlador.esgotar();
      final partida = c.read(controladorDueloProvider)!;
      expect(partida.esgotada, isTrue);
      expect(partida.pontosTu, 0);
    });

    test('sair a meio esquece a batalha', () async {
      final c = container();
      final controlador = c.read(controladorDueloProvider.notifier);
      await controlador.comecar(encontroAdelia);
      controlador.sair();
      expect(c.read(controladorDueloProvider), isNull);
      expect(c.read(registoProvider), isEmpty);
    });
  });
}
