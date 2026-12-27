import 'package:dondza/core/relogio.dart';
import 'package:dondza/features/disciplinas/domain/pergunta_quiz.dart';
import 'package:dondza/features/jogar/controlador_atividade.dart';
import 'package:dondza/features/jogar/data/repositorio_atividade.dart';
import 'package:dondza/features/jogar/domain/jogador.dart';
import 'package:dondza/features/progresso/data/repositorio_registo.dart';
import 'package:dondza/features/salas/controlador_jogo_grupo.dart';
import 'package:dondza/features/salas/data/repositorio_salas.dart';
import 'package:dondza/features/salas/domain/jogo_grupo.dart';
import 'package:dondza/features/salas/domain/sala.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/dados_salas.dart';
import '../support/sessao.dart';

/// As salas com amigos e os jogos a quatro (etapa 6, parte B).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Sala', () {
    test('o código com espaço e o convite', () {
      const sala = Sala(
        codigo: codigoPng,
        config: ConfigSala(),
        anfitriao: Jogador.tu,
        jogadores: [Jogador.tu],
      );
      expect(sala.textoCodigo, '482 915');
      expect(Sala.formatarCodigo('48'), '48');
      expect(Sala.formatarCodigo('4829'), '482 9');
      expect(sala.convite, contains('482 915'));
      expect(sala.convite, contains('Português'));
    });

    test('só o anfitrião começa, e com pelo menos 2', () {
      const sozinho = Sala(
        codigo: codigoPng,
        config: ConfigSala(),
        anfitriao: Jogador.tu,
        jogadores: [Jogador.tu],
      );
      expect(sozinho.podeComecar, isFalse);
      expect(
        sozinho.copyWith(jogadores: const [Jogador.tu, adelia]).podeComecar,
        isTrue,
      );
      expect(RepositorioSalasFalso.exemplo.podeComecar, isFalse);
    });

    test('as regras por omissão são as do PNG', () {
      const config = ConfigSala();
      expect(
        (config.nomeDisciplina, config.perguntas, config.segundos),
        ('Português', 10, 15),
      );
    });
  });

  group('PartidaGrupo', () {
    const pergunta = PerguntaQuiz(id: 'p', enunciado: '?', opcoes: ['a', 'b']);
    const partida = PartidaGrupo(
      id: 'g',
      origem: DueloBandeiras(),
      jogadores: [Jogador.tu, adelia, mario, neusa],
      perguntas: [pergunta, pergunta],
    );

    test('a correcção dá pontos a quem acertou', () {
      final corrigida = partida
          .escolher(1)
          .corrigir(
            const RespostaGrupo(
              escolhida: 1,
              indiceCerto: 1,
              outrosCertos: {'ad', 'ne'},
            ),
          );
      expect(
        [for (final j in corrigida.jogadores) corrigida.pontosDe(j)],
        [1, 1, 0, 1],
      );
      expect(corrigida.seguinte().indice, 1);
      expect(corrigida.seguinte().escolhida, isNull);
    });

    test('o tempo acabou conta como errada', () {
      final esgotada = partida.corrigir(
        const RespostaGrupo(escolhida: null, indiceCerto: 0, outrosCertos: {}),
      );
      expect(esgotada.esgotada, isTrue);
      expect(esgotada.pontosDe(Jogador.tu), 0);
    });

    test('a classificação: empates no mesmo lugar, pela ordem', () {
      const fim = PartidaGrupo(
        id: 'g',
        origem: DueloBandeiras(),
        jogadores: [Jogador.tu, adelia, mario, neusa],
        perguntas: [],
        pontos: {'tu': 3, 'ad': 5, 'mk': 3, 'ne': 1},
      );
      expect(
        [for (final c in fim.classificacao) (c.jogador.nome, c.lugar)],
        [('Adélia', 1), ('Tu', 2), ('Mário', 2), ('Neusa', 4)],
      );
      expect(fim.lugarDeTu, 2);
    });

    test('o que mede cada jogo', () {
      const sala = JogoDaSala(codigo: codigoPng, config: ConfigSala());
      expect(sala.medida(10), '10 perguntas');
      expect(sala.segundos, 15);
      expect(const DueloBandeiras().medida(8), '8 rondas');
      expect(const DueloBandeiras().segundos, isNull);
    });
  });

  group('RepositorioSalasFalso', () {
    test('criar: tu és o anfitrião; dois colegas entram', () async {
      final salas = salasTeste();
      final sala = await salas.criar(const ConfigSala(disciplina: 'mat'));
      expect(sala.codigo, codigoPng);
      expect(sala.souAnfitriao, isTrue);
      final vistas = await salas.acompanhar(codigoPng).take(3).toList();
      expect(vistas.last.jogadores.map((j) => j.nome), [
        'Tu',
        'Adélia',
        'Mário',
      ]);
    });

    test('entrar com um código que não existe', () async {
      final salas = salasTeste();
      await expectLater(
        salas.entrar('111111'),
        throwsA(isA<SalaNaoEncontrada>()),
      );
    });

    test('entrar na sala da Adélia: ela começa pouco depois', () async {
      final salas = salasTeste(abertas: true);
      final sala = await salas.entrar('482 915');
      expect(sala.souAnfitriao, isFalse);
      expect(sala.jogadores, contains(Jogador.tu));
      final vistas = await salas.acompanhar(codigoPng).take(2).toList();
      expect(vistas.last.comecou, isTrue);
    });

    test('bloquear tira o jogador da sala', () async {
      final salas = salasTeste(abertas: true);
      await salas.entrar(codigoPng);
      await salas.bloquear(codigoPng, 'mk');
      await salas.reportar(codigoPng, 'ad');
      final sala = await salas.acompanhar(codigoPng).first;
      expect(sala.jogadores.map((j) => j.id), ['ad', 'tu']);
      expect(salas.bloqueados, {'mk'});
      expect(salas.reportados, ['ad']);
    });

    test('o anfitrião a sair fecha a sala', () async {
      final salas = salasTeste();
      await salas.criar(const ConfigSala());
      await salas.sair(codigoPng);
      await expectLater(
        salas.entrar(codigoPng),
        throwsA(isA<SalaNaoEncontrada>()),
      );
    });

    test('as perguntas chegam sem a certa; não se responde 2 vezes', () async {
      final salas = salasTeste(acerto: 1);
      await salas.criar(const ConfigSala(disciplina: 'mat', perguntas: 5));
      final jogo = await salas.perguntas(
        const JogoDaSala(
          codigo: codigoPng,
          config: ConfigSala(disciplina: 'mat', perguntas: 5),
        ),
      );
      expect(jogo.perguntas, hasLength(5));
      expect(jogo.jogadores, [Jogador.tu]);
      final id = jogo.perguntas.first.id;
      final resposta = await salas.responder(jogo.id, id, 1);
      expect(resposta.certa, isTrue);
      expect(() => salas.responder(jogo.id, id, 1), throwsStateError);
    });

    test('o Duelo de bandeiras: 8 rondas e os 4', () async {
      final jogo = await salasTeste().perguntas(const DueloBandeiras());
      expect(jogo.perguntas, hasLength(DueloBandeiras.rondas));
      expect(jogo.jogadores.map((j) => j.iniciais), ['Tu', 'AD', 'MK', 'NE']);
      expect(
        jogo.perguntas.every((p) => p.forma == FormaPergunta.escolherImagem),
        isTrue,
      );
    });
  });

  group('ControladorJogoGrupo', () {
    ProviderContainer container() {
      final c = ProviderContainer(
        overrides: [
          relogioProvider.overrideWithValue(() => testNow),
          ...comSalas(salasTeste(acerto: 1)),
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

    test('um Duelo de bandeiras inteiro acaba na lista «Hoje»', () async {
      final c = container();
      final controlador = c.read(controladorJogoGrupoProvider.notifier);
      await controlador.comecar(const DueloBandeiras());
      for (var i = 0; i < DueloBandeiras.rondas; i++) {
        controlador.escolher(0);
        await controlador.verificar();
        controlador.seguinte();
      }
      final partida = c.read(controladorJogoGrupoProvider)!;
      expect(partida.terminada, isTrue);
      // Os colegas acertam sempre; tu escolheste sempre a errada.
      expect(partida.lugarDeTu, 4);
      await Future<void>.delayed(Duration.zero);
      final hoje = c.read(atividadeHojeProvider).single;
      expect(hoje.titulo, 'Duelo de bandeiras');
      expect(hoje.detalhe, '${partida.lugarDeTu}.º lugar');
    });

    test('sair a meio esquece o jogo', () async {
      final c = container();
      final controlador = c.read(controladorJogoGrupoProvider.notifier);
      await controlador.comecar(const DueloBandeiras());
      controlador.sair();
      expect(c.read(controladorJogoGrupoProvider), isNull);
    });
  });
}
