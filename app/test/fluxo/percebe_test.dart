import 'dart:convert';
import 'dart:io';

import 'package:dondza/app/rotas.dart';
import 'package:dondza/design/design.dart';
import 'package:dondza/features/aprender/data/repositorio_aulas.dart';
import 'package:dondza/features/aprender/domain/aula.dart';
import 'package:dondza/features/aprender/experimenta_screen.dart';
import 'package:dondza/features/aprender/percebe_screen.dart';
import 'package:dondza/features/disciplinas/disciplinas_screen.dart';
import 'package:dondza/features/disciplinas/domain/disciplina.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/quiz_png.dart';
import '../support/sessao.dart';

/// Percebe (design → 3-explicacao): o quadro de giz, o
/// Dondo e o balão, para as 13 disciplinas.
void main() {
  setUpAll(loadAppFonts);

  /// As aulas do ficheiro, para comparar com o ecrã (nada fica escrito
  /// no teste).
  final aulas = [
    for (final item in jsonDecode(
      File(RepositorioAulasLocal.ficheiro).readAsStringSync(),
    ) as List)
      Aula.deJson(item as Map<String, dynamic>),
  ];

  /// O id curto da app (`mat`) de cada id do fluxo (`matematica`).
  final idCurto = {
    for (final MapEntry(:key, :value) in Disciplina.idsFluxo.entries)
      value: key,
  };

  Future<void> abrir(WidgetTester tester, String rota) async {
    await pumpDondza(tester, rota, overrides: [...sessao(), ...quizPng()]);
    await settleImages(tester);
  }

  group('os dados', () {
    test('as 13 disciplinas têm aula e uma disciplina da app', () {
      expect(aulas, hasLength(13));
      for (final aula in aulas) {
        expect(idCurto[aula.idFluxo], isNotNull, reason: aula.idFluxo);
        expect(aula.aquecimentos, isNotEmpty, reason: aula.idFluxo);
        expect(aula.explicacao.quadro, startsWith('quadros/quadro_'));
        expect(
          File('assets/img/${aula.explicacao.quadro}').existsSync(),
          isTrue,
          reason: aula.explicacao.quadro,
        );
      }
    });

    test('Português tem três temas; as outras, uma pergunta', () {
      final portugues = aulas.firstWhere((a) => a.idFluxo == 'portugues');
      expect(portugues.aquecimentos.map((a) => a.tema), [
        'Gramática',
        'Vocabulário',
        'Interpretação',
      ]);
      final matematica = aulas.firstWhere((a) => a.idFluxo == 'matematica');
      expect(matematica.aquecimentos, hasLength(1));
      expect(matematica.aquecimentos.single.tema, isNull);
      expect(matematica.aquecimentos.single.texto, contains(Aquecimento.marca));
    });

    test('a pose do JSON, ou «boa» se não existe', () {
      expect(PoseDondo.deNome('ola'), PoseDondo.ola);
      expect(PoseDondo.deNome('nada'), PoseDondo.boa);
      expect(PoseDondo.deNome(null), PoseDondo.boa);
      expect(PoseDondo.sono.imagem, 'dondo3d/dondo3d_sono.png');
    });
  });

  group('o ecrã', () {
    for (final aula in aulas) {
      testWidgets('${aula.nome}: o quadro, o Dondo e a fala', (tester) async {
        final semantica = tester.ensureSemantics();
        await abrir(tester, Rotas.percebe(idCurto[aula.idFluxo]!));
        final explicacao = aula.explicacao;

        expect(find.byType(EcraPercebe), findsOneWidget);
        expect(find.text(aula.nome), findsOneWidget);
        expect(find.text(explicacao.assunto), findsOneWidget);
        expect(find.text(explicacao.fala), findsOneWidget);
        expect(find.bySemanticsLabel(explicacao.descricaoQuadro), findsOne);
        expect(find.bySemanticsLabel('Percebe, passo 1 de 3'), findsOne);
        final imagens = tester.widgetList<Imagem>(find.byType(Imagem));
        expect(
          imagens.map((i) => i.ficheiro),
          containsAll([
            explicacao.quadro,
            PoseDondo.deNome(explicacao.pose).imagem,
          ]),
        );
        expect(find.text('Percebi, quero experimentar'), findsOneWidget);
        expect(tester.takeException(), isNull);
        semantica.dispose();
      });
    }

    testWidgets('voltar leva às Disciplinas', (tester) async {
      await abrir(tester, Rotas.percebe('mat'));
      await tester.tap(find.bySemanticsLabel('Voltar'));
      await settleImages(tester);
      expect(find.byType(EcraDisciplinas), findsOneWidget);
    });

    testWidgets('«Percebi» abre o Experimenta', (tester) async {
      await abrir(tester, Rotas.percebe('his'));
      await tester.tap(find.text('Percebi, quero experimentar'));
      await settleImages(tester);
      expect(find.byType(EcraExperimenta), findsOneWidget);
    });

    testWidgets('uma disciplina sem aula mostra o erro e a seta', (
      tester,
    ) async {
      await abrir(tester, Rotas.percebe('xyz'));
      expect(find.text('Tentar outra vez'), findsOneWidget);
      expect(find.bySemanticsLabel('Voltar'), findsOneWidget);
    });

    testWidgets('com movimento, o botão não espera pelo quadro', (
      tester,
    ) async {
      await abrir(tester, Rotas.percebe('his'));
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures();
      // Volta e abre outra vez pelo caminho, com movimento: o quadro
      // começa a escrever-se.
      await tester.tap(find.bySemanticsLabel('Voltar'));
      await settleImages(tester);
      await tester.tap(find.text('História de Moçambique').last);
      await settleImages(tester);
      await tester.tap(find.text('Começar o passo 1'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(ShaderMask), findsOneWidget);

      await tester.tap(find.text('Percebi, quero experimentar'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(EcraExperimenta), findsOneWidget);
      await settleImages(tester);
    });

    testWidgets('sem movimento, o desenho aparece logo inteiro', (
      tester,
    ) async {
      await abrir(tester, Rotas.percebe('mat'));
      expect(find.byType(ShaderMask), findsNothing);
    });

    for (final (largura, altura) in [(360.0, 640.0), (393.0, 852.0)]) {
      testWidgets('${largura.toInt()}×${altura.toInt()} com letra a 130 %', (
        tester,
      ) async {
        await abrir(tester, Rotas.percebe('art'));
        tester.view.physicalSize = Size(largura, altura) * 3;
        tester.view.devicePixelRatio = 3;
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await settleImages(tester);
        expect(tester.takeException(), isNull);

        // O botão fica sempre à vista, por baixo do que faz scroll.
        final botao = tester.getRect(find.text('Percebi, quero experimentar'));
        expect(botao.bottom, lessThanOrEqualTo(altura));
        final titulo = tester.getRect(find.text('Escritores de Moçambique'));
        expect(titulo.right, lessThanOrEqualTo(largura));
      });
    }
  });
}
