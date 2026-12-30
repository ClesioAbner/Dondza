import 'dart:math';

import 'package:dondza/features/disciplinas/data/repositorio_quiz.dart';
import 'package:dondza/features/disciplinas/domain/fonte_ronda.dart';
import 'package:dondza/features/disciplinas/domain/pergunta_quiz.dart';
import 'package:dondza/features/mundo/controlador_mundo.dart';
import 'package:dondza/features/mundo/data/repositorio_mundo.dart';
import 'package:dondza/features/salas/controlador_cultura.dart';
import 'package:dondza/features/salas/controlador_jogo_grupo.dart';
import 'package:dondza/features/salas/domain/cultura.dart';
import 'package:dondza/features/salas/domain/jogo_grupo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/dados_salas.dart';
import '../support/pacote_por_rever.dart';

/// O Duelo de bandeiras com cultura e carimbo (`10-batalha-de-bandeiras`),
/// os lugares de Moçambique nas perguntas misturadas e os créditos das
/// fotografias.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// O índice de [texto] nas opções de [pergunta].
  int indice(PerguntaQuiz pergunta, String texto) =>
      pergunta.opcoes.indexOf(texto);

  group('Curiosidade', () {
    test('a primeira frase em grande, o resto no balão', () {
      expect(curiosidadePng.titulo, '«Jambo» é olá, em suaíli.');
      expect(curiosidadePng.resto, 'Também se fala no norte de Cabo Delgado.');
    });

    test('com uma frase só, não há balão', () {
      const so = Curiosidade(codigo: 'pt', pais: 'Portugal', sabias: 'Fado.');
      expect(so.titulo, 'Fado.');
      expect(so.resto, isNull);
    });
  });

  group('o servidor do Duelo de bandeiras', () {
    test('a cultura só depois de acertar a bandeira', () async {
      final salas = salasTeste();
      final jogo = await salas.perguntas(const DueloBandeiras());
      final quenia = jogo.perguntas.first;

      // Antes de responder, não há pergunta de cultura.
      await expectLater(
        salas.cultura(jogo.id, quenia.id),
        throwsA(isA<StateError>()),
      );
      final resposta = await salas.responder(
        jogo.id,
        quenia.id,
        indice(quenia, 'Quénia'),
      );
      expect(resposta.certa, isTrue);
      expect(resposta.curiosidade, isNull);

      final cultura = (await salas.cultura(jogo.id, quenia.id))!;
      expect(cultura.cultura, (codigo: 'ke', nome: 'Quénia'));
      expect(cultura.forma, FormaPergunta.fotografia);
      expect(cultura.imagem, 'lugares/pais_ke.jpg');
      expect(cultura.credito, 'Magnific, foto 13785214');

      final correcao = await salas.responderCultura(
        jogo.id,
        cultura.id,
        indice(cultura, 'Olá'),
      );
      expect(correcao.indiceCerto, indice(cultura, 'Olá'));
      expect(correcao.curiosidade?.daCarimbo, isTrue);
      // Só se responde uma vez.
      await expectLater(
        salas.responderCultura(jogo.id, cultura.id, 0),
        throwsA(isA<StateError>()),
      );
    });

    test('uma bandeira errada não dá a cultura', () async {
      final salas = salasTeste();
      final jogo = await salas.perguntas(const DueloBandeiras());
      final quenia = jogo.perguntas.first;
      final errada = (indice(quenia, 'Quénia') + 1) % quenia.opcoes.length;
      await salas.responder(jogo.id, quenia.id, errada);
      await expectLater(
        salas.cultura(jogo.id, quenia.id),
        throwsA(isA<StateError>()),
      );
    });

    test('Moçambique: a curiosidade vem com a resposta, sem carimbo', () async {
      final salas = salasTeste();
      final jogo = await salas.perguntas(const DueloBandeiras());
      final mocambique = jogo.perguntas[1];
      final resposta = await salas.responder(
        jogo.id,
        mocambique.id,
        indice(mocambique, 'As riquezas do solo'),
      );
      expect(resposta.certa, isTrue);
      expect(resposta.curiosidade?.codigo, 'mz');
      expect(resposta.curiosidade?.daCarimbo, isFalse);
    });

    test('um país sem pergunta de cultura salta-a', () async {
      final salas = salasTeste();
      final jogo = await salas.perguntas(const DueloBandeiras());
      final angola = jogo.perguntas[3];
      expect(angola.id, 'bandeira-ao');
      await salas.responder(jogo.id, angola.id, indice(angola, 'Angola'));
      expect(await salas.cultura(jogo.id, angola.id), isNull);
    });
  });

  group('ControladorCultura', () {
    ProviderContainer container() {
      final c = ProviderContainer(overrides: comSalas(salasTeste()));
      addTearDown(c.dispose);
      return c;
    }

    // O carimbo do país ficou para a fase 2: a Volta ao mundo só dá os das
    // zonas.
    test('acertar mostra a curiosidade no fim', () async {
      final c = container();
      await c.read(voltaProvider.future);
      final jogo = c.read(controladorJogoGrupoProvider.notifier);
      await jogo.comecar(const DueloBandeiras());
      var partida = c.read(controladorJogoGrupoProvider)!;
      jogo.escolher(indice(partida.atual, 'Quénia'));
      await jogo.verificar();
      partida = c.read(controladorJogoGrupoProvider)!;

      final cultura = c.read(controladorCulturaProvider.notifier);
      expect(await cultura.abrir(partida), isTrue);
      final pergunta = c.read(controladorCulturaProvider)!.pergunta!;
      cultura.escolher(indice(pergunta, 'Olá'));
      await cultura.verificar(partida.id);
      expect(c.read(controladorCulturaProvider)!.certa, isTrue);

      cultura.verFim();
      final fim = c.read(controladorCulturaProvider)!.fim!;
      expect(fim.ganhou, isTrue);
      expect(fim.curiosidade.pais, 'Quénia');

      cultura.fechar();
      expect(c.read(controladorCulturaProvider), isNull);
    });

    test('errar também mostra o fim', () async {
      final c = container();
      await c.read(voltaProvider.future);
      final jogo = c.read(controladorJogoGrupoProvider.notifier);
      await jogo.comecar(const DueloBandeiras());
      var partida = c.read(controladorJogoGrupoProvider)!;
      jogo.escolher(indice(partida.atual, 'Quénia'));
      await jogo.verificar();
      partida = c.read(controladorJogoGrupoProvider)!;

      final cultura = c.read(controladorCulturaProvider.notifier);
      await cultura.abrir(partida);
      final pergunta = c.read(controladorCulturaProvider)!.pergunta!;
      cultura.escolher(indice(pergunta, 'Adeus'));
      await cultura.verificar(partida.id);
      cultura.verFim();
      expect(c.read(controladorCulturaProvider)!.fim!.ganhou, isFalse);
    });
  });

  group('lugares de Moçambique nas misturadas', () {
    test('uma pergunta com a fotografia de um lugar de cá', () async {
      final mundo = RepositorioMundoLocal();
      final quiz = RepositorioQuizLocal(
        sorte: Random(3),
        lugares: mundo.lugares,
      );
      final ronda = await quiz.novaRonda(const FonteMistura(10));
      expect(ronda, hasLength(10));
      final fotos = ronda
          .where((p) => p.forma == FormaPergunta.fotografia)
          .toList();
      expect(fotos, hasLength(1));
      expect(fotos.single.enunciado, 'Que lugar é este?');
      expect(fotos.single.imagem, startsWith('lugares/'));
      expect(fotos.single.credito, isNotNull);
      final lugar = (await mundo.lugares()).firstWhere(
        (l) => l.foto == fotos.single.imagem,
      );
      expect(lugar.emMocambique, isTrue);
      // Corrige-se como as outras.
      final correcao = await quiz.verificar(
        fotos.single.id,
        fotos.single.opcoes.indexOf(lugar.nome),
      );
      expect(correcao.certa, isTrue);
    });

    test('sem lugares revistos, só as do banco', () async {
      final quiz = RepositorioQuizLocal(
        sorte: Random(3),
        lugares: RepositorioMundoLocal(null, PacotePorRever(), true).lugares,
      );
      final ronda = await quiz.novaRonda(const FonteMistura(10));
      expect(ronda, hasLength(10));
      expect(ronda.where((p) => p.forma == FormaPergunta.fotografia), isEmpty);
    });
  });

  test('os créditos das fotografias, revistas ou não', () async {
    // Mesmo com tudo por rever, os créditos estão todos.
    final mundo = RepositorioMundoLocal(null, PacotePorRever(), true);
    expect(await mundo.lugares(), isEmpty);
    final creditos = await mundo.creditos();
    // As fotografias dos 34 lugares e as das perguntas, cada autor uma
    // vez por lugar.
    expect(creditos.map((c) => c.lugar).toSet(), hasLength(34));
    expect(creditos.toSet(), hasLength(creditos.length));
    expect(
      creditos,
      contains((
        lugar: 'Parque da Gorongosa',
        credito: 'Judy Gallagher, CC BY 2.0',
      )),
    );
  });
}
