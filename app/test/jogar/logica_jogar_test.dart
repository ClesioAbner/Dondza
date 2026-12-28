import 'dart:math';

import 'package:dondza/core/relogio.dart';
import 'package:dondza/features/disciplinas/data/repositorio_quiz.dart';
import 'package:dondza/features/disciplinas/domain/fonte_ronda.dart';
import 'package:dondza/features/disciplinas/domain/pergunta_quiz.dart';
import 'package:dondza/features/jogar/controlador_atividade.dart';
import 'package:dondza/features/jogar/controlador_duelo.dart';
import 'package:dondza/features/jogar/data/repositorio_atividade.dart';
import 'package:dondza/features/jogar/data/repositorio_duelos.dart';
import 'package:dondza/features/jogar/domain/atividade.dart';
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
      dia: DateTime(testNow.year, testNow.month, testNow.day - antes),
      respostas: respostas,
      certas: 0,
    );

    test('conta de hoje para trás até ao primeiro dia sem jogar', () {
      expect(diasSeguidos([dia(0), dia(1), dia(2), dia(4)], hoje: testNow), 3);
    });

    test('hoje ainda sem jogar não corta a sequência de ontem', () {
      expect(diasSeguidos([dia(1), dia(2)], hoje: testNow), 2);
    });

    test('um dia sem respostas não conta', () {
      expect(diasSeguidos([dia(0), dia(1, respostas: 0)], hoje: testNow), 1);
      expect(diasSeguidos(const [], hoje: testNow), 0);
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

  group('Atividade', () {
    test('os textos das linhas do PNG', () {
      final [licao, batalha, sala] = atividadeExemplo();
      expect(
        (licao.titulo, licao.detalhe, licao.textoHora),
        ('Lição de Matemática', '4 de 5 certas, +40 XP', '08:20'),
      );
      expect(
        (batalha.titulo, batalha.detalhe),
        ('Batalha ganha', '6 contra 4'),
      );
      expect((sala.titulo, sala.detalhe), ('Sala de Português', '2.º lugar'));
    });

    test('batalhas perdidas e empatadas', () {
      final hora = hojeAs(9, 5);
      final perdida = Atividade.batalha(tu: 2, adversario: 5, hora: hora);
      final empate = Atividade.batalha(tu: 3, adversario: 3, hora: hora);
      expect(perdida.tipo, TipoAtividade.derrota);
      expect(perdida.titulo, 'Batalha perdida');
      expect(empate.tipo, TipoAtividade.empate);
      expect(empate.textoHora, '09:05');
    });

    test('treino, ronda e exame', () {
      final hora = hojeAs(10, 0);
      expect(
        Atividade.treino(
          disciplina: 'Física',
          certas: 2,
          total: 5,
          xp: 20,
          hora: hora,
        ).titulo,
        'Treino de Física',
      );
      expect(
        Atividade.ronda(
          disciplina: 'Geografia',
          certas: 8,
          total: 10,
          xp: 80,
          hora: hora,
        ).detalhe,
        '8 de 10 certas, +80 XP',
      );
      expect(
        Atividade.licao(
          disciplina: 'Matemática',
          exame: true,
          certas: 9,
          total: 10,
          xp: 90,
          hora: hora,
        ).titulo,
        'Exame de Matemática',
      );
    });

    test('guarda e lê em JSON', () {
      for (final atividade in atividadeExemplo()) {
        final lida = Atividade.fromJson(atividade.toJson());
        expect(lida.tipo, atividade.tipo);
        expect(lida.titulo, atividade.titulo);
        expect(lida.detalhe, atividade.detalhe);
        expect(lida.hora, atividade.hora);
      }
    });
  });

  group('lista «Hoje»', () {
    ProviderContainer container(List<Atividade> atividade) {
      final c = ProviderContainer(
        overrides: [
          relogioProvider.overrideWithValue(() => testNow),
          repositorioAtividadeProvider.overrideWithValue(
            RepositorioAtividadeMemoria(atividade),
          ),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('só a de hoje, por ordem de hora', () {
      final ontem = Atividade.batalha(
        tu: 1,
        adversario: 0,
        hora: testNow.subtract(const Duration(days: 1)),
      );
      final c = container([...atividadeExemplo().reversed, ontem]);
      expect(c.read(atividadeHojeProvider).map((a) => a.textoHora), [
        '08:20',
        '13:10',
        '18:40',
      ]);
    });

    test('registar junta e esquece o que tem mais de 7 dias', () async {
      final antiga = Atividade.batalha(
        tu: 1,
        adversario: 0,
        hora: testNow.subtract(const Duration(days: 9)),
      );
      final c = container([antiga]);
      await c
          .read(atividadeProvider.notifier)
          .registar(Atividade.batalha(tu: 4, adversario: 2, hora: testNow));
      expect(c.read(atividadeProvider).map((a) => a.detalhe), ['4 contra 2']);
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

    test('as últimas batalhas', () {
      final [vitoria, derrota] = RepositorioDuelosFalso.exemplo;
      expect(
        (vitoria.titulo, vitoria.detalhe),
        ('Vitória', '6 contra 4 em Matemática'),
      );
      expect(
        (derrota.titulo, derrota.detalhe),
        ('Derrota', '3 contra 5 em Português'),
      );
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
  });

  group('RepositorioDuelosFalso', () {
    test('as perguntas chegam sem a resposta certa', () async {
      final repo = duelosTeste();
      final duelo = await repo.comecar(
        'mat',
        RepositorioDuelosFalso.adversarios.first,
      );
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
      final duelo = await repo.comecar(
        'mat',
        RepositorioDuelosFalso.adversarios.first,
      );
      final id = duelo.perguntas.first.id;
      await repo.responder(duelo.id, id, 0);
      expect(() => repo.responder(duelo.id, id, 1), throwsStateError);
      expect(() => repo.responder('outro', id, 1), throwsStateError);
    });

    test('a batalha acabada entra nas últimas (no máximo 3)', () async {
      final repo = duelosTeste(acerto: 1);
      final duelo = await repo.comecar(
        'por',
        RepositorioDuelosFalso.adversarios[2],
      );
      for (final pergunta in duelo.perguntas) {
        await repo.responder(duelo.id, pergunta.id, null);
      }
      final ultimas = await repo.ultimas();
      expect(ultimas, hasLength(RepositorioDuelosFalso.quantasUltimas));
      expect(ultimas.first.adversario.nome, 'Neusa');
      expect(ultimas.first.detalhe, '0 contra 7 em Português');
    });

    test('a desforra é contra a mesma pessoa', () async {
      final repo = duelosTeste();
      expect((await repo.procurar('mat', contra: 'mk')).nome, 'Mário');
    });

    test('o banco verdadeiro dá treinos do tamanho pedido', () async {
      final quiz = RepositorioQuizLocal(sorte: Random(3));
      final treino = await quiz.novaRonda(
        const FonteTreino(disciplina: 'fis', quantidade: 5),
      );
      expect(treino, hasLength(5));
      expect(treino.every((p) => p.id.startsWith('fis-')), isTrue);
    });
  });

  group('ControladorDuelo', () {
    ProviderContainer container({double acerto = 0}) {
      final c = ProviderContainer(
        overrides: [
          relogioProvider.overrideWithValue(() => testNow),
          repositorioDuelosProvider.overrideWithValue(
            duelosTeste(acerto: acerto),
          ),
          repositorioAtividadeProvider.overrideWithValue(
            RepositorioAtividadeMemoria(),
          ),
          repositorioRegistoProvider.overrideWithValue(
            RepositorioRegistoMemoria(const []),
          ),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('uma batalha inteira acaba na lista «Hoje»', () async {
      final c = container(acerto: 1);
      final controlador = c.read(controladorDueloProvider.notifier);
      await controlador.comecar(
        'mat',
        RepositorioDuelosFalso.adversarios.first,
      );
      for (var i = 0; i < RegrasDuelo.perguntas; i++) {
        // «x = 4» é a certa das perguntas do PNG.
        controlador.escolher(i.isEven ? 1 : 0);
        await controlador.verificar();
        controlador.seguinte();
      }
      final partida = c.read(controladorDueloProvider)!;
      expect(partida.terminada, isTrue);
      expect((partida.pontosTu, partida.pontosAdversario), (4, 7));
      await Future<void>.delayed(Duration.zero);
      expect(c.read(atividadeHojeProvider).single.titulo, 'Batalha perdida');
      expect(c.read(registoProvider).single.respostas, 7);
    });

    test('sem escolha, «Verificar» não manda nada', () async {
      final c = container();
      final controlador = c.read(controladorDueloProvider.notifier);
      await controlador.comecar(
        'mat',
        RepositorioDuelosFalso.adversarios.first,
      );
      await controlador.verificar();
      expect(c.read(controladorDueloProvider)!.respondida, isFalse);
    });

    test('o tempo a acabar conta como errada', () async {
      final c = container();
      final controlador = c.read(controladorDueloProvider.notifier);
      await controlador.comecar(
        'mat',
        RepositorioDuelosFalso.adversarios.first,
      );
      controlador.escolher(1);
      await controlador.esgotar();
      final partida = c.read(controladorDueloProvider)!;
      expect(partida.esgotada, isTrue);
      expect(partida.pontosTu, 0);
    });

    test('sair a meio esquece a batalha', () async {
      final c = container();
      final controlador = c.read(controladorDueloProvider.notifier);
      await controlador.comecar(
        'mat',
        RepositorioDuelosFalso.adversarios.first,
      );
      controlador.sair();
      expect(c.read(controladorDueloProvider), isNull);
      expect(c.read(atividadeHojeProvider), isEmpty);
    });
  });
}
