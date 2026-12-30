import 'dart:convert';
import 'dart:io';

import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/features/aprender/data/repositorio_aulas.dart';
import 'package:dondza/features/aprender/domain/aula.dart';
import 'package:dondza/features/aprender/domain/tentativa.dart';
import 'package:dondza/features/aprender/experimenta_screen.dart';
import 'package:dondza/features/aprender/percebe_screen.dart';
import 'package:dondza/features/aprender/widgets/lacuna.dart';
import 'package:dondza/features/aprender/widgets/miolo_aquecimento.dart';
import 'package:dondza/features/caminho/caminho_screen.dart';
import 'package:dondza/features/caminho/licao_screen.dart';
import 'package:dondza/features/progresso/data/repositorio_registo.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/passos_ficheiro.dart';
import '../support/quiz_png.dart';
import '../support/sessao.dart';

/// Experimenta (design → 4-pergunta): a pergunta de aquecimento de um
/// passo, nas 13 disciplinas, certa e errada, e o percurso inteiro
/// Caminho → Percebe → Experimenta → Marra.
void main() {
  setUpAll(loadAppFonts);

  /// As aulas do ficheiro: nada do que se compara fica escrito no teste.
  final aulas = [
    for (final item in jsonDecode(
      File(RepositorioAulasLocal.ficheiro).readAsStringSync(),
    ) as List)
      Aula.deJson(item as Map<String, dynamic>),
  ];
  Aula aula(String idFluxo) => aulas.firstWhere((a) => a.idFluxo == idFluxo);

  const quase = 'Quase! Olha outra vez para o quadro.';
  const regra = '10 perguntas. Passas com 7 certas.';

  Future<void> abrir(
    WidgetTester tester,
    String rota, {
    List<Override> mais = const [],
  }) async {
    await pumpDondza(
      tester,
      rota,
      overrides: [...sessao(), ...quizPng(), ...mais],
    );
    await settleImages(tester);
  }

  /// O Experimenta do passo com imagem de [idFluxo], com o caminho lá.
  Future<void> abrirPasso(
    WidgetTester tester,
    PassoAberto passo, {
    List<Override> mais = const [],
  }) => abrir(tester, passo.experimenta, mais: [...passo.caminho, ...mais]);

  Future<void> tocar(WidgetTester tester, String texto) async {
    final alvo = find.text(texto).last;
    await tester.ensureVisible(alvo);
    await tester.tap(alvo);
    await settleImages(tester);
  }

  group('a tentativa', () {
    final pergunta = aula('matematica').aquecimentos.single;
    final certa = pergunta.certa;
    final errada = (certa + 1) % pergunta.opcoes.length;

    test('antes de responder não há resposta', () {
      final tentativa = Tentativa(pergunta);
      expect(tentativa.respondeu, isFalse);
      expect(tentativa.resposta, isNull);
    });

    test('errar conta e deixa tocar noutra', () {
      final uma = Tentativa(pergunta).escolher(errada);
      expect(uma.errou, isTrue);
      expect(uma.erros, 1);
      final outra = uma.escolher(certa);
      expect(outra.acertou, isTrue);
      expect(outra.erros, 1);
      expect(outra.resposta, pergunta.opcoes[certa]);
    });

    test('depois de acertar fica fechada', () {
      final feita = Tentativa(pergunta).escolher(certa);
      expect(identical(feita.escolher(errada), feita), isTrue);
    });

    test('uma opção que não existe não conta', () {
      final tentativa = Tentativa(pergunta);
      expect(identical(tentativa.escolher(9), tentativa), isTrue);
      expect(identical(tentativa.escolher(-1), tentativa), isTrue);
    });
  });

  group('o desenho', () {
    test('cada visual do ficheiro tem desenho', () {
      for (final aula in aulas) {
        expect(
          Visual.deNome(aula.visual),
          isNot(Visual.simples),
          reason: aula.visual,
        );
      }
      expect(Visual.deNome('novo'), Visual.simples);
    });

    test('a lacuna: «?» laranja, depois a resposta na sua cor', () {
      const texto = '1 byte = {r} bits';
      const falta = Lacuna();
      expect(falta.lido(texto), '1 byte = qual? bits');
      expect(falta.texto, '?');
      const certa = Lacuna(resposta: '8', certa: true);
      expect(certa.lido(texto), '1 byte = 8 bits');
      expect(
        certa.partes(texto).map((p) => p.toPlainText()).join(),
        '1 byte = 8 bits',
      );
      expect(const Lacuna(resposta: '4').cor, isNot(certa.cor));
    });
  });

  group('o ecrã', () {
    for (final aula in aulas) {
      testWidgets('${aula.nome}: a pergunta e as opções', (tester) async {
        final semantica = tester.ensureSemantics();
        final passo = PassoAberto.comImagem(aula.idFluxo);
        await abrirPasso(tester, passo);
        final pergunta = aula.aquecimentos.first;
        expect(find.byType(EcraExperimenta), findsOneWidget);
        expect(find.text(aula.nome), findsOneWidget);
        expect(
          find.text('Iniciante, passo ${passo.numero} de 5'),
          findsOneWidget,
        );
        expect(find.bySemanticsLabel('Experimenta, passo 2 de 3'), findsOne);
        expect(
          find.bySemanticsLabel(const Lacuna().lido(pergunta.texto)),
          findsOneWidget,
        );
        for (final opcao in pergunta.opcoes) {
          expect(find.bySemanticsLabel(opcao), findsOneWidget, reason: opcao);
        }
        expect(find.text(regra, findRichText: true), findsOneWidget);
        expect(find.text('Continuar a marrar'), findsOneWidget);
        expect(tester.takeException(), isNull);
        semantica.dispose();
      });
    }

    testWidgets('errar: «Quase!», a opção a vermelho, «Voltar ao quadro»', (
      tester,
    ) async {
      final semantica = tester.ensureSemantics();
      final pergunta = aula('matematica').aquecimentos.single;
      final errada = pergunta.opcoes[(pergunta.certa + 1) % 4];
      await abrirPasso(tester, PassoAberto.comImagem('matematica'));
      await tocar(tester, errada);
      expect(find.text(quase), findsOneWidget);
      expect(find.bySemanticsLabel('$errada, resposta errada'), findsOne);
      expect(find.text('Voltar ao quadro'), findsOneWidget);

      // Pode tocar noutra: a certa fecha a pergunta.
      final certa = pergunta.opcoes[pergunta.certa];
      await tocar(tester, certa);
      expect(find.text(quase), findsNothing);
      expect(find.text(pergunta.explicacao), findsOneWidget);
      expect(find.bySemanticsLabel('$certa, resposta certa'), findsOne);
      expect(find.text('Boa! Continuar a marrar'), findsOneWidget);
      semantica.dispose();
    });

    testWidgets('depois de acertar, as opções já não mudam', (tester) async {
      final pergunta = aula('quimica').aquecimentos.single;
      await abrirPasso(tester, PassoAberto.comImagem('quimica'));
      await tocar(tester, pergunta.opcoes[pergunta.certa]);
      await tocar(tester, pergunta.opcoes[(pergunta.certa + 1) % 4]);
      expect(find.text(quase), findsNothing);
      expect(find.text(pergunta.explicacao), findsOneWidget);
    });

    testWidgets('Português: um tema por separador, cada um com a sua', (
      tester,
    ) async {
      final temas = aula('portugues').aquecimentos;
      await abrirPasso(tester, PassoAberto.comImagem('portugues'));
      expect(find.text(temas[0].opcoes.first), findsOneWidget);

      // Erra no primeiro tema e passa ao segundo: começa do zero.
      await tocar(tester, temas[0].opcoes[1 - temas[0].certa]);
      expect(find.text(quase), findsOneWidget);
      await tocar(tester, temas[1].tema!);
      expect(find.text(quase), findsNothing);
      expect(find.text(temas[1].opcoes.first), findsOneWidget);
      await tocar(tester, temas[1].opcoes[temas[1].certa]);
      expect(find.text(temas[1].explicacao), findsOneWidget);

      // De volta ao primeiro, o erro ficou lá.
      await tocar(tester, temas[0].tema!);
      expect(find.text(quase), findsOneWidget);
    });

    testWidgets('a seta volta ao quadro do passo', (tester) async {
      final passo = PassoAberto.comImagem('fisica');
      await abrirPasso(tester, passo);
      await tester.tap(find.bySemanticsLabel('Voltar'));
      await settleImages(tester);
      final ecra = tester.widget<EcraPercebe>(find.byType(EcraPercebe));
      expect((ecra.id, ecra.no), (passo.id, passo.no));
    });

    testWidgets('um passo sem visual: o papel quadriculado com o texto', (
      tester,
    ) async {
      final semantica = tester.ensureSemantics();
      final passo = passosDe('matematica').passo(NivelTrilha.iniciante, 4)!;
      final pergunta = passo.aquecimento!;
      await abrirPasso(tester, PassoAberto('mat', 4));
      final miolo = tester.widget<MioloAquecimento>(
        find.byType(MioloAquecimento),
      );
      expect(Visual.deNome(miolo.aula.visual), Visual.papelQuadriculado);
      expect(find.text('Iniciante, passo 4 de 5'), findsOneWidget);
      expect(
        find.bySemanticsLabel(const Lacuna().lido(pergunta.texto)),
        findsOneWidget,
      );
      await tocar(tester, pergunta.opcoes[pergunta.certa]);
      expect(find.text(pergunta.explicacao), findsOneWidget);
      semantica.dispose();
    });

    testWidgets('um passo fechado não abre por link', (tester) async {
      await abrir(tester, PassoAberto('mat', 3).experimenta);
      expect(find.byType(EcraExperimenta), findsNothing);
      expect(find.byType(EcraCaminho), findsOneWidget);
    });

    testWidgets('é só aquecimento: não mexe no registo', (tester) async {
      final registo = RepositorioRegistoMemoria();
      final pergunta = aula('ingles').aquecimentos.single;
      await abrirPasso(
        tester,
        PassoAberto.comImagem('ingles'),
        mais: [repositorioRegistoProvider.overrideWithValue(registo)],
      );
      await tocar(tester, pergunta.opcoes[(pergunta.certa + 1) % 4]);
      await tocar(tester, pergunta.opcoes[pergunta.certa]);
      expect(registo.ler(), isEmpty);
    });

    testWidgets('«Continuar a marrar» abre a Marra deste passo', (
      tester,
    ) async {
      final passo = PassoAberto.comImagem('geografia');
      await abrirPasso(tester, passo);
      await tocar(tester, 'Continuar a marrar');
      final ecra = tester.widget<EcraLicao>(find.byType(EcraLicao));
      expect((ecra.disciplina, ecra.no), (passo.id, passo.no));
    });

    for (final passo in [
      PassoAberto.comImagem('portugues'),
      PassoAberto.comImagem('artistas_mocambique'),
      PassoAberto.comImagem('informatica'),
      PassoAberto('his', 1),
    ]) {
      testWidgets('${passo.id} ${passo.numero} a 360×640 com letra a 130 %', (
        tester,
      ) async {
        await abrirPasso(tester, passo);
        tester.view.physicalSize = const Size(360, 640) * 3;
        tester.view.devicePixelRatio = 3;
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await settleImages(tester);
        expect(tester.takeException(), isNull);
        final botao = tester.getRect(find.text('Continuar a marrar'));
        expect(botao.bottom, lessThanOrEqualTo(640));
      });
    }
  });

  testWidgets('percurso: caminho, perceber, errar, voltar, acertar, marrar', (
    tester,
  ) async {
    final pergunta = aula('fisica').aquecimentos.single;
    final certa = pergunta.opcoes[pergunta.certa];
    final errada = pergunta.opcoes[(pergunta.certa + 1) % 4];
    await abrir(tester, Rotas.disciplinas);

    // Escolhe: Física abre o caminho, e o passo em curso o quadro.
    await tocar(tester, 'Física');
    expect(find.byType(EcraCaminho), findsOneWidget);
    await tocar(tester, 'Começar o passo 1');
    expect(find.byType(EcraPercebe), findsOneWidget);

    // Percebe → Experimenta.
    await tocar(tester, 'Percebi, quero experimentar');
    expect(find.byType(EcraExperimenta), findsOneWidget);

    // Erra e volta ao quadro.
    await tocar(tester, errada);
    expect(find.text(quase), findsOneWidget);
    await tocar(tester, 'Voltar ao quadro');
    expect(find.byType(EcraPercebe), findsOneWidget);

    // Volta a experimentar, acerta e vai praticar.
    await tocar(tester, 'Percebi, quero experimentar');
    expect(find.text(quase), findsNothing);
    await tocar(tester, certa);
    expect(find.text(pergunta.explicacao), findsOneWidget);
    await tocar(tester, 'Boa! Continuar a marrar');
    expect(find.byType(EcraLicao), findsOneWidget);
  });
}
