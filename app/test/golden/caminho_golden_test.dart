// Capturas da etapa 4 (Caminho e progresso), para comparar com
// o PNG do design com o mesmo ID.
import 'dart:async';

import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/conta/repositorio_conta.dart';
import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/design/movimento.dart';
import 'package:dondza/features/caminho/caminho_screen.dart';
import 'package:dondza/features/caminho/data/repositorio_caminho.dart';
import 'package:dondza/features/disciplinas/data/repositorio_quiz.dart';
import 'package:dondza/features/disciplinas/domain/disciplina.dart';
import 'package:dondza/features/lembretes/servico_lembretes.dart';
import 'package:flutter_riverpod/misc.dart';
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
    // `2-caminho`: o caminho de Inglês, nos 5 momentos da referência.
    List<Override> ingles(
      int passados, {
      NivelTrilha nivel = NivelTrilha.iniciante,
    }) => [
      ...quizPng(),
      repositorioCaminhoProvider.overrideWithValue(
        RepositorioCaminhoMemoria({'ing': progressoAte(nivel, passados)}),
      ),
    ];

    testWidgets(
      'CaminhoAComecar',
      (tester) => capturarFluxo(
        tester,
        Rotas.caminho('ing'),
        'CaminhoAComecar',
        extra: ingles(0),
      ),
    );

    testWidgets(
      'CaminhoPasso3',
      (tester) => capturarFluxo(
        tester,
        Rotas.caminho('ing'),
        'CaminhoPasso3',
        extra: ingles(2),
      ),
    );

    // A meio do caminho do passo 2 para o 3, com «A caminho do passo 3».
    testWidgets('CaminhoAAndar', (tester) async {
      await comSombras(() async {
        await pumpDondza(
          tester,
          Rotas.caminho('ing'),
          overrides: [...sessao(), ...ingles(2)],
          bottomInset: gestosFluxo,
        );
        await settleImages(tester);
        // Com movimento, para o Dondo andar.
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures();
        GoRouter.of(tester.element(find.byType(EcraCaminho)))
            .go(Rotas.caminho('ing', andou: true));
        await tester.pump();
        await tester.pump(Movimento.caminhar * 0.5);
        expect(find.text('A caminho do passo 3'), findsOneWidget);
        await expectScreen('CaminhoAAndar');
      });
    });

    // Tocou no passo 5, fechado: o anel e a frase (antes dos 3 s).
    testWidgets('CaminhoFechado', (tester) async {
      await comSombras(() async {
        await pumpDondza(
          tester,
          Rotas.caminho('ing'),
          overrides: [...sessao(), ...ingles(2)],
          bottomInset: gestosFluxo,
        );
        await settleImages(tester);
        await tester.tap(
          find.bySemanticsLabel(RegExp(r'^Passo 5, .*, fechado$')),
        );
        await tester.pump();
        expect(
          find.text('Ainda não. Passa primeiro o passo 3.'),
          findsOneWidget,
        );
        await expectScreen('CaminhoFechado');
        // Deixa a frase sair antes de o teste acabar.
        await tester.pump(EcraCaminho.duracaoAviso);
      });
    });

    testWidgets(
      'CaminhoFeito',
      (tester) => capturarFluxo(
        tester,
        Rotas.caminho('ing'),
        'CaminhoFeito',
        extra: ingles(0, nivel: NivelTrilha.medio),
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
