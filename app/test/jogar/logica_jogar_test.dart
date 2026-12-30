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
import '../support/quiz_png.dart';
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
      adversario: Jogador(id: 'ne', nome: 'Nelson', iniciais: 'NE'),
      perguntas: [pergunta, pergunta],
    );

    test('tocar envia; à espera; corrigir soma e guarda os traços', () {
      final enviada = partida.escolher(1);
      expect(enviada.escolhida, 1);
      expect(enviada.aEsperar, isTrue);
      // Depois de enviar já não se troca.
      expect(enviada.escolher(0).escolhida, 1);
      final corrigida = enviada.corrigir(
        const RespostaDuelo(
          escolhida: 1,
          indiceCerto: 1,
          adversarioCerta: true,
        ),
      );
      expect(corrigida.aEsperar, isFalse);
      expect((corrigida.pontosTu, corrigida.pontosAdversario), (1, 1));
      expect(corrigida.marcasTu, [true]);
      expect(corrigida.marcasAdversario, [true]);
      expect(corrigida.erradas, isEmpty);

      final seguinte = corrigida.seguinte();
      expect(seguinte.indice, 1);
      expect(seguinte.escolhida, isNull);
      expect(seguinte.respondida, isFalse);
      expect(seguinte.ultima, isTrue);
    });

    test('sem resposta corrigida não avança', () {
      expect(partida.escolher(0).seguinte().indice, 0);
    });

    test('o tempo acabou conta como errada e entra no rever', () {
      final esgotada = partida.corrigir(
        const RespostaDuelo(
          escolhida: null,
          indiceCerto: 0,
          adversarioCerta: false,
        ),
      );
      expect(esgotada.esgotada, isTrue);
      expect(esgotada.pontosTu, 0);
      expect(esgotada.erradas.single.correcao.indiceCerto, 0);
    });

    test('sem rede, as que faltam contam como erradas', () {
      final acabada = partida.semRede();
      expect(acabada.terminada, isTrue);
      expect(acabada.marcasTu, [false, false]);
    });

    test('empate é empate', () {
      expect(ResultadoDuelo.de(6, 4), ResultadoDuelo.vitoria);
      expect(ResultadoDuelo.de(3, 5), ResultadoDuelo.derrota);
      expect(ResultadoDuelo.de(2, 2), ResultadoDuelo.empate);
    });
  });

  group('TextosFimDuelo', () {
    test('ganhaste, perdeste e empate, sem artigo no nome', () {
      final vitoria = TextosFimDuelo.de(partidaPng(tu: 7, adversario: 5));
      expect(
        (vitoria.subtitulo, vitoria.titulo, vitoria.corpo, vitoria.principal),
        ('Batalha com Nelson', 'Ganhaste!', '7 contra 5', 'Jogar outra vez'),
      );
      expect(vitoria.rever, isNull);
      final derrota = TextosFimDuelo.de(partidaPng(tu: 5, adversario: 7));
      expect(
        (derrota.titulo, derrota.corpo, derrota.principal),
        ('Nelson ganhou', '5 contra 7', 'Quero desforra'),
      );
      final empate = TextosFimDuelo.de(partidaPng(tu: 6, adversario: 6));
      expect(
        (empate.titulo, empate.corpo, empate.principal),
        ('Empate!', '6 contra 6', 'Desempatar'),
      );
    });

    test('contra o Dondo diz sempre que foi treino', () {
      PartidaDuelo comDondo(int tu, int dondo) =>
          partidaPng(tu: tu, adversario: dondo, contra: Jogador.dondo);
      expect(TextosFimDuelo.de(comDondo(6, 4)).subtitulo, 'Treino com o Dondo');
      expect(TextosFimDuelo.de(comDondo(2, 5)).titulo, 'O Dondo ganhou');
      expect(TextosFimDuelo.de(comDondo(3, 3)).titulo, 'Empate!');
    });
  });

  group('RepositorioDuelosFalso', () {
    test('as perguntas chegam misturadas e sem a resposta certa', () async {
      final repo = duelosTeste();
      final duelo = (await repo.comecar(encontroMercia))!;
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
      final duelo = (await repo.comecar(encontroMercia))!;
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
      expect((await repo.procurar(contra: 'nl')).adversario.nome, 'Nelson');
      // A desforra de um treino é outra vez com o Dondo.
      expect((await repo.procurar(contra: 'dondo')).treino, isTrue);
    });

    test('se o adversário sai, começar dá nada (só uma vez)', () async {
      final repo = duelosTeste(adversarioSai: true);
      expect(await repo.comecar(encontroMercia), isNull);
      expect(await repo.comecar(encontroMercia), isNotNull);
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
    ProviderContainer container({
      double acerto = 0,
      RepositorioDuelos? duelos,
    }) {
      final c = ProviderContainer(
        overrides: [
          relogioProvider.overrideWithValue(() => agoraTeste),
          repositorioDuelosProvider.overrideWithValue(
            duelos ?? duelosTeste(acerto: acerto),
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
      await controlador.comecar(encontroMercia);
      for (var i = 0; i < RegrasDuelo.perguntas; i++) {
        // «x = 4» é a certa das perguntas do PNG. Sem esperar 1,5 s.
        await controlador.responder(i.isEven ? 1 : 0);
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

    test('um segundo toque não manda outra resposta', () async {
      final c = container();
      final controlador = c.read(controladorDueloProvider.notifier);
      await controlador.comecar(encontroMercia);
      final primeira = controlador.responder(1);
      await controlador.responder(0);
      await primeira;
      final partida = c.read(controladorDueloProvider)!;
      expect(partida.resposta!.escolhida, 1);
      expect(partida.marcasTu, hasLength(1));
    });

    // Num testWidgets, para o relógio ser falso.
    testWidgets('depois de 1,5 s segue sozinho para a seguinte', (
      tester,
    ) async {
      final c = container();
      final controlador = c.read(controladorDueloProvider.notifier);
      await controlador.comecar(encontroMercia);
      await controlador.responder(1);
      expect(c.read(controladorDueloProvider)!.respondida, isTrue);
      await tester.pump(const Duration(milliseconds: 1400));
      expect(c.read(controladorDueloProvider)!.indice, 0);
      await tester.pump(const Duration(milliseconds: 200));
      expect(c.read(controladorDueloProvider)!.indice, 1);
    });

    test('o tempo a acabar conta como errada', () async {
      final c = container();
      final controlador = c.read(controladorDueloProvider.notifier);
      await controlador.comecar(encontroMercia);
      await controlador.esgotar();
      final partida = c.read(controladorDueloProvider)!;
      expect(partida.esgotada, isTrue);
      expect(partida.pontosTu, 0);
    });

    test('sair a meio conta como derrota e esquece a batalha', () async {
      final duelos = duelosTeste();
      final c = container(duelos: duelos);
      final controlador = c.read(controladorDueloProvider.notifier);
      await controlador.comecar(encontroMercia);
      controlador.sair();
      await Future<void>.delayed(Duration.zero);
      expect(c.read(controladorDueloProvider), isNull);
      expect(c.read(registoProvider), isEmpty);
      expect(duelos.desistencias, 1);
    });

    testWidgets('sem rede, tenta 15 s e depois as que faltam contam erradas', (
      tester,
    ) async {
      final duelos = _DuelosSemRede();
      final c = container(duelos: duelos);
      final controlador = c.read(controladorDueloProvider.notifier);
      await controlador.comecar(encontroMercia);
      final resposta = controlador.responder(1);
      await tester.pump(const Duration(seconds: 14));
      expect(c.read(controladorDueloProvider)!.terminada, isFalse);
      await tester.pump(const Duration(seconds: 2));
      await resposta;
      final partida = c.read(controladorDueloProvider)!;
      expect(partida.terminada, isTrue);
      expect(partida.pontosTu, 0);
      // A primeira tentativa e mais cinco, de 3 em 3 segundos.
      expect(duelos.tentativas, 6);
    });
  });
}

/// Começa bem e depois a rede cai: todas as respostas falham.
class _DuelosSemRede extends RepositorioDuelosFalso {
  _DuelosSemRede() : super(quiz: RepositorioQuizPng(), espera: Duration.zero);

  var tentativas = 0;

  @override
  Future<RespostaDuelo> responder(String d, String p, int? e) async {
    tentativas++;
    throw Exception('sem rede');
  }
}
