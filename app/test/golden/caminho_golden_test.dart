// Capturas da etapa 4 (Caminho e progresso), para comparar com
// o PNG do design com o mesmo ID.
import 'dart:async';

import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/conta/repositorio_conta.dart';
import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/design/movimento.dart';
import 'package:dondza/features/caminho/caminho_screen.dart';
import 'package:dondza/features/caminho/domain/caminho.dart';
import 'package:dondza/features/disciplinas/data/repositorio_quiz.dart';
import 'package:dondza/features/disciplinas/domain/disciplina.dart';
import 'package:dondza/features/lembretes/servico_lembretes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/captura_fluxo.dart';
import '../support/dados_caminho.dart';
import '../support/quiz_png.dart';
import '../support/sessao.dart';

void main() {
  setUpAll(loadAppFonts);

  group('etapa 4: caminho', () {
    // T1: a meio do caminho da lição 2 para a 3, com «A caminhar…».
    testWidgets('T1', (tester) async {
      await comSombras(() async {
        await pumpDondza(
          tester,
          Rotas.caminho('mat'),
          overrides: [
            ...sessao(),
            ...quizPng(),
            ...caminhoMat(const ProgressoCaminho(passo: 2)),
          ],
          bottomInset: gestosFluxo,
        );
        await settleImages(tester);
        // Com movimento, para a mascote andar.
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures();
        GoRouter.of(tester.element(find.byType(EcraCaminho)))
            .go(Rotas.caminho('mat', andou: true));
        await tester.pump();
        await tester.pump(Movimento.caminhar * 0.4);
        expect(find.text('A caminhar…'), findsOneWidget);
        await expectScreen('T1');
      });
    });

    testWidgets(
      'T2',
      (tester) => capturarFluxo(
        tester,
        Rotas.caminho('mat'),
        'T2',
        extra: [
          ...quizPng(),
          ...caminhoMat(const ProgressoCaminho(nivel: NivelTrilha.medio)),
        ],
      ),
    );

    testWidgets(
      'T3',
      (tester) => capturarFluxo(
        tester,
        Rotas.caminho('mat'),
        'T3',
        extra: [
          ...quizPng(),
          ...caminhoMat(const ProgressoCaminho(nivel: NivelTrilha.dificil)),
        ],
      ),
    );

    // SkCaminho: as disciplinas ainda não chegaram.
    testWidgets(
      'SkCaminho',
      (tester) => capturarFluxo(
        tester,
        Rotas.caminho('mat'),
        'SkCaminho',
        extra: [repositorioQuizProvider.overrideWithValue(_QuizParado())],
      ),
    );

    // SkHome: o Início à espera das disciplinas.
    testWidgets(
      'SkHome',
      (tester) => capturarFluxo(
        tester,
        Rotas.inicio,
        'SkHome',
        extra: [repositorioQuizProvider.overrideWithValue(_QuizParado())],
      ),
    );

    testWidgets(
      'Resultado',
      (tester) => capturarFluxo(
        tester,
        Rotas.resultadoLicao('mat'),
        'Resultado',
        extra: comFim(fimResultado),
      ),
    );

    // O lembrete às 18h de uma conta nova (Plano).
    testWidgets(
      'Permissoes',
      (tester) => capturarFluxo(
        tester,
        Rotas.resultadoLicao('mat'),
        'Permissoes',
        perfil: RepositorioContaFalso.exemplo.copyWith(horaLembrete: 18),
        extra: [...comFim(fimResultado), ...lembretes(ServicoLembretesFalso())],
        preparar: (tester) async {
          await tester.tap(find.text('Próximo passo'));
          await esperar(tester);
        },
      ),
    );

    testWidgets(
      'Subiu',
      (tester) => capturarFluxo(
        tester,
        Rotas.subiu('mat'),
        'Subiu',
        extra: comFim(fimExame),
      ),
    );

    testWidgets(
      'SemPermissao',
      (tester) => capturarFluxo(
        tester,
        Rotas.lembretesDepois(Rotas.caminho('mat')),
        'SemPermissao',
      ),
    );
  });

  group('etapa 4: progresso', () {
    testWidgets(
      'Prog7',
      (tester) => capturarFluxo(
        tester,
        Rotas.progresso,
        'Prog7',
        extra: comRegisto(registoBoletim()),
      ),
    );

    testWidgets(
      'Prog30',
      (tester) => capturarFluxo(
        tester,
        Rotas.progresso,
        'Prog30',
        extra: comRegisto(registoExemplo()),
        preparar: (tester) async {
          await tester.tap(find.text('30 dias'));
          await esperar(tester);
        },
      ),
    );

    testWidgets(
      'ProgVazio',
      (tester) =>
          capturarFluxo(tester, Rotas.progresso, 'ProgVazio', extra: comXp(0)),
    );

    testWidgets(
      'ProgBoletim',
      (tester) => capturarFluxo(
        tester,
        Rotas.progresso,
        'ProgBoletim',
        extra: [...quizPng(), ...comRegisto(registoBoletim())],
        preparar: (tester) async {
          await tester.drag(
            find.byType(SingleChildScrollView),
            const Offset(0, -490),
          );
          await esperar(tester);
        },
      ),
    );
  });
}

/// Um banco que nunca responde: o ecrã fica a carregar.
class _QuizParado extends RepositorioQuizPng {
  @override
  Future<List<Disciplina>> disciplinas() =>
      Completer<List<Disciplina>>().future;
}
