import 'dart:convert';
import 'dart:io';

import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/design/design.dart';
import 'package:dondza/features/aprender/data/repositorio_aulas.dart';
import 'package:dondza/features/aprender/domain/aula.dart';
import 'package:dondza/features/aprender/experimenta_screen.dart';
import 'package:dondza/features/aprender/percebe_screen.dart';
import 'package:dondza/features/aprender/widgets/quadro_texto.dart';
import 'package:dondza/features/caminho/caminho_screen.dart';
import 'package:dondza/features/caminho/licao_screen.dart';
import 'package:dondza/features/disciplinas/domain/disciplina.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/dados_caminho.dart';
import '../support/passos_ficheiro.dart';
import '../support/quiz_png.dart';
import '../support/sessao.dart';

/// Percebe (design → 3-explicacao): o quadro de giz de um passo, o Dondo
/// e o balão, para as 13 disciplinas; o quadro escrito a giz
/// (3-explicacao/passos) e «Já sei isto».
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
  Aula aula(String idFluxo) => aulas.firstWhere((a) => a.idFluxo == idFluxo);

  Future<void> abrir(
    WidgetTester tester,
    String rota, {
    List<Override> caminho = const [],
  }) async {
    await pumpDondza(
      tester,
      rota,
      overrides: [...sessao(), ...quizPng(), ...caminho],
    );
    await settleImages(tester);
  }

  Future<void> abrirPasso(WidgetTester tester, PassoAberto passo) =>
      abrir(tester, passo.percebe, caminho: passo.caminho);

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

    test('cada passo tem um quadro (imagem ou linhas) e um aquecimento', () {
      for (final idFluxo in Disciplina.idsFluxo.values) {
        final passos = passosDe(idFluxo).doNivel(NivelTrilha.iniciante);
        expect(passos, hasLength(5), reason: idFluxo);
        for (final passo in passos) {
          final onde = '$idFluxo ${passo.numero}';
          expect(passo.aquecimento, isNotNull, reason: onde);
          if (passo.quadro case final quadro?) {
            expect(
              File('assets/img/quadros/$quadro').existsSync(),
              isTrue,
              reason: onde,
            );
          } else {
            expect(passo.linhasQuadro, isNotEmpty, reason: onde);
          }
        }
        // O passo com imagem é o das referências: o quadro da disciplina.
        expect(
          'quadros/${passoComImagem(idFluxo).quadro}',
          aula(idFluxo).explicacao.quadro,
          reason: idFluxo,
        );
      }
    });

    test('o passo com o quadro da disciplina usa os aquecimentos dela', () {
      final portugues = Aula.doPasso(
        aula('portugues'),
        passoComImagem('portugues'),
      );
      expect(portugues.aquecimentos.map((a) => a.tema), [
        'Gramática',
        'Vocabulário',
        'Interpretação',
      ]);
      expect(portugues.visual, 'caderno_linhas');
    });

    test('um passo escrito a giz: as linhas, o papel quadriculado', () {
      final passo = passosDe('matematica').passo(NivelTrilha.iniciante, 4)!;
      final quatro = Aula.doPasso(aula('matematica'), passo);
      expect(quatro.explicacao.quadro, isNull);
      expect(quatro.explicacao.linhas, passo.linhasQuadro);
      expect(quatro.explicacao.assunto, passo.assunto);
      expect(quatro.visual, Aula.visualOmissao);
      expect(quatro.aquecimentos.single, same(passo.aquecimento));
      expect(
        quatro.explicacao.descricaoQuadro,
        Aula.lerLinhas(passo.linhasQuadro),
      );
      expect(quatro.explicacao.descricaoQuadro, isNot(contains('. .')));
    });

    test('Português tem três temas; as outras, uma pergunta', () {
      final matematica = aula('matematica');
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
        await abrirPasso(tester, PassoAberto.comImagem(aula.idFluxo));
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
        expect(find.text('Já sei isto'), findsOneWidget);
        expect(find.text('Percebi, quero experimentar'), findsOneWidget);
        expect(tester.takeException(), isNull);
        semantica.dispose();
      });
    }

    testWidgets('um quadro escrito a giz: as linhas, lidas por ordem', (
      tester,
    ) async {
      final semantica = tester.ensureSemantics();
      final passo = passosDe('matematica').passo(NivelTrilha.iniciante, 4)!;
      await abrirPasso(tester, PassoAberto('mat', 4));
      expect(find.byType(QuadroTexto), findsOneWidget);
      expect(find.text(passo.assunto), findsOneWidget);
      for (final linha in passo.linhasQuadro) {
        if (linha.separador) continue;
        expect(find.text(linha.texto, findRichText: true), findsOneWidget);
      }
      expect(
        find.bySemanticsLabel(Aula.lerLinhas(passo.linhasQuadro)),
        findsOne,
      );
      expect(tester.takeException(), isNull);
      semantica.dispose();
    });

    testWidgets('as linhas compridas encolhem: nada sai do quadro', (
      tester,
    ) async {
      // Todos os quadros escritos a giz, a 360 de largura.
      tester.view.physicalSize = const Size(360, 640) * 3;
      tester.view.devicePixelRatio = 3;
      for (final idFluxo in Disciplina.idsFluxo.values) {
        for (final passo in passosDe(idFluxo).doNivel(NivelTrilha.iniciante)) {
          if (passo.quadro != null) continue;
          await tester.pumpWidget(
            MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: Center(
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: SizedBox(
                    width: 360 - 16,
                    child: QuadroEscola(
                      desenho: QuadroTexto(passo.linhasQuadro),
                    ),
                  ),
                ),
              ),
            ),
          );
          expect(
            tester.takeException(),
            isNull,
            reason: '$idFluxo ${passo.numero}',
          );
        }
      }
    });

    testWidgets('voltar leva ao caminho', (tester) async {
      await abrirPasso(tester, PassoAberto.comImagem('matematica'));
      await tester.tap(find.bySemanticsLabel('Voltar'));
      await settleImages(tester);
      expect(find.byType(EcraCaminho), findsOneWidget);
    });

    testWidgets('«Percebi» abre o Experimenta do passo', (tester) async {
      final passo = PassoAberto.comImagem('historia_mocambique');
      await abrirPasso(tester, passo);
      await tester.tap(find.text('Percebi, quero experimentar'));
      await settleImages(tester);
      final ecra = tester.widget<EcraExperimenta>(find.byType(EcraExperimenta));
      expect((ecra.id, ecra.no), (passo.id, passo.no));
    });

    testWidgets('«Já sei isto» abre logo a Marra deste passo', (tester) async {
      final passo = PassoAberto.comImagem('matematica');
      await abrirPasso(tester, passo);
      await tester.tap(find.text('Já sei isto'));
      await settleImages(tester);
      expect(find.byType(EcraExperimenta), findsNothing);
      final ecra = tester.widget<EcraLicao>(find.byType(EcraLicao));
      expect(
        (ecra.disciplina, ecra.nivel, ecra.no),
        (passo.id, NivelTrilha.iniciante, passo.no),
      );
    });

    testWidgets('um passo fechado não abre por link: vai ao caminho', (
      tester,
    ) async {
      await abrir(tester, PassoAberto('mat', 3).percebe);
      expect(find.byType(EcraPercebe), findsNothing);
      expect(find.byType(EcraCaminho), findsOneWidget);
    });

    testWidgets('um passo por escrever volta ao caminho', (tester) async {
      await abrir(
        tester,
        Rotas.percebe('mat', NivelTrilha.medio, 0),
        caminho: caminhoMat(progressoAte(NivelTrilha.medio, 0)),
      );
      expect(find.byType(EcraPercebe), findsNothing);
      expect(find.byType(EcraCaminho), findsOneWidget);
    });

    testWidgets('um passo que não existe vai ao caminho', (tester) async {
      await abrir(tester, '/caminho/mat/percebe/iniciante/7');
      expect(find.byType(EcraCaminho), findsOneWidget);
    });

    testWidgets('uma disciplina sem aula mostra o erro e a seta', (
      tester,
    ) async {
      await abrir(tester, PassoAberto('xyz', 1).percebe);
      expect(find.text('Tentar outra vez'), findsOneWidget);
      expect(find.bySemanticsLabel('Voltar'), findsOneWidget);
    });

    testWidgets('com movimento, o botão não espera pelo quadro', (
      tester,
    ) async {
      final passo = PassoAberto.comImagem('historia_mocambique');
      await abrir(tester, Rotas.caminho(passo.id), caminho: passo.caminho);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures();
      // Abre pelo caminho, com movimento: o quadro começa a escrever-se.
      await tester.tap(find.text('Começar o passo ${passo.numero}'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(EcraPercebe), findsOneWidget);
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
      await abrirPasso(tester, PassoAberto.comImagem('matematica'));
      expect(find.byType(ShaderMask), findsNothing);
    });

    for (final (largura, altura) in [(360.0, 640.0), (393.0, 852.0)]) {
      for (final passo in [
        PassoAberto.comImagem('artistas_mocambique'),
        PassoAberto('his', 1),
      ]) {
        testWidgets(
          '${passo.id} ${passo.numero}: ${largura.toInt()}×${altura.toInt()} '
          'com letra a 130 %',
          (tester) async {
            await abrirPasso(tester, passo);
            tester.view.physicalSize = Size(largura, altura) * 3;
            tester.view.devicePixelRatio = 3;
            tester.platformDispatcher.textScaleFactorTestValue = 1.3;
            addTearDown(
              tester.platformDispatcher.clearTextScaleFactorTestValue,
            );
            await settleImages(tester);
            expect(tester.takeException(), isNull);

            // O botão fica sempre à vista, por baixo do que faz scroll.
            final botao = tester.getRect(
              find.text('Percebi, quero experimentar'),
            );
            expect(botao.bottom, lessThanOrEqualTo(altura));
            final atalho = tester.getRect(find.text('Já sei isto'));
            expect(atalho.right, lessThanOrEqualTo(largura));
          },
        );
      }
    }
  });
}
