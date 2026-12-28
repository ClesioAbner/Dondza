import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/account/repositorio_conta.dart';
import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/design/movimento.dart';
import 'package:dondza/features/caminho/data/repositorio_caminho.dart';
import 'package:dondza/features/caminho/domain/caminho.dart';
import 'package:dondza/features/lembretes/servico_lembretes.dart';
import 'package:dondza/features/progresso/data/repositorio_registo.dart';
import 'package:dondza/features/progresso/domain/registo_estudo.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/dados_caminho.dart';
import '../support/quiz_png.dart';
import '../support/sessao.dart';

/// Percurso de nível (fluxo 2): Home → Caminho → Pergunta → Resultado →
/// Caminho (ou Subiu), com o lembrete e o Progresso.
void main() {
  late RepositorioCaminhoMemoria caminhos;
  late RepositorioRegistoMemoria registo;
  late ServicoLembretesFalso servico;

  setUp(() {
    caminhos = RepositorioCaminhoMemoria();
    registo = RepositorioRegistoMemoria();
    servico = ServicoLembretesFalso();
  });

  Future<void> abrir(
    WidgetTester tester,
    String rota, {
    List<Override> extra = const [],
  }) async {
    await pumpDondza(
      tester,
      rota,
      overrides: [
        ...sessao(
          profile: RepositorioContaFalso.sample.copyWith(reminderHour: 18),
        ),
        ...quizPng(),
        repositorioCaminhoProvider.overrideWithValue(caminhos),
        repositorioRegistoProvider.overrideWithValue(registo),
        ...lembretes(servico),
        ...extra,
      ],
    );
    await settleImages(tester);
  }

  Future<void> tocar(WidgetTester tester, String texto) async {
    await tester.tap(find.text(texto).last);
    await esperar(tester);
  }

  /// Responde às 5 perguntas da lição com a certa (x = 4).
  Future<void> fazerLicao(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tocar(tester, 'x = 4');
      await tocar(tester, 'Verificar');
      await tocar(tester, 'Continuar');
    }
    await settleImages(tester);
  }

  testWidgets('Home → Continuar abre o Caminho da disciplina', (tester) async {
    // Já respondeu a Matemática: o cartão do Início diz «Continuar».
    registo = RepositorioRegistoMemoria([
      DiaEstudo(
        dia: testNow,
        respostas: 0,
        certas: 0,
      ).mais(certa: true, disciplina: 'mat'),
    ]);
    await abrir(tester, Rotas.inicio);
    await tocar(tester, 'Continuar');
    await settleImages(tester);
    expect(find.text('Matemática, Iniciante'), findsOneWidget);
    expect(find.text('Avançar para a lição 2'), findsOneWidget);
    expect(find.bySemanticsLabel('Lição 1, a seguir'), findsOneWidget);
    expect(find.bySemanticsLabel('Médio, bloqueado'), findsOneWidget);
  });

  testWidgets(
    'uma lição: 5 perguntas → Resultado → lembrete → Caminho a andar',
    (tester) async {
      await abrir(tester, Rotas.caminho('mat'));
      await tocar(tester, 'Avançar para a lição 2');
      expect(find.text('1/5'), findsOneWidget);

      await fazerLicao(tester);
      expect(find.text('Lição concluída!'), findsOneWidget);
      expect(find.text('5/5'), findsOneWidget);
      expect(find.text('+50'), findsOneWidget);
      expect(caminhos.ler()['mat']!.passo, 1);
      // Cada resposta conta no registo do dia.
      expect(registo.ler().single.respostas, 5);

      await tocar(tester, 'Próximo passo');
      expect(find.text('Queres um lembrete diário?'), findsOneWidget);
      expect(
        find.text('Avisamos-te às 18:00 para não perderes a sequência.'),
        findsOneWidget,
      );
      await tocar(tester, 'Agora não');
      await settleImages(tester);

      // Sem movimento, a mascote chega logo ao nó 2.
      expect(find.text('Avançar para a lição 3'), findsOneWidget);
      expect(find.bySemanticsLabel('Lição 1, feita'), findsOneWidget);
      expect(find.bySemanticsLabel('Lição 2, a seguir'), findsOneWidget);
      expect(servico.horaAgendada, isNull);
    },
  );

  testWidgets('a folha do lembrete aparece só uma vez', (tester) async {
    await abrir(tester, Rotas.caminho('mat'));
    for (var i = 0; i < 2; i++) {
      await tocar(tester, 'Avançar para a lição ${i + 2}');
      await fazerLicao(tester);
      await tocar(tester, 'Próximo passo');
      if (i == 0) await tocar(tester, 'Agora não');
      await settleImages(tester);
    }
    expect(find.text('Queres um lembrete diário?'), findsNothing);
    expect(find.text('Avançar para a lição 4'), findsOneWidget);
    // Desliga o movimento outra vez: as animações sem fim param.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    await tester.pump();
    await tester.pump();
  });

  testWidgets('activar o lembrete com licença marca-o às 18h', (tester) async {
    await abrir(
      tester,
      Rotas.resultadoLicao('mat'),
      extra: comFim(fimResultado),
    );
    await tocar(tester, 'Próximo passo');
    await tocar(tester, 'Ativar lembrete');
    await settleImages(tester);
    expect(servico.horaAgendada, 18);
    expect(find.text('Matemática, Iniciante'), findsOneWidget);
  });

  testWidgets('sem licença abre os Lembretes desligados', (tester) async {
    servico.deixa = false;
    await abrir(
      tester,
      Rotas.resultadoLicao('mat'),
      extra: comFim(fimResultado),
    );
    await tocar(tester, 'Próximo passo');
    await tocar(tester, 'Ativar lembrete');
    await settleImages(tester);
    expect(find.text('Lembretes desligados'), findsOneWidget);

    await tocar(tester, 'Abrir definições');
    expect(servico.definicoesAbertas, 1);

    await tocar(tester, 'Continuar sem lembretes');
    await settleImages(tester);
    expect(find.text('Matemática, Iniciante'), findsOneWidget);
    expect(servico.horaAgendada, isNull);
  });

  testWidgets('fechar a folha fica no Resultado', (tester) async {
    await abrir(
      tester,
      Rotas.resultadoLicao('mat'),
      extra: comFim(fimResultado),
    );
    await tocar(tester, 'Próximo passo');
    await tester.tap(find.bySemanticsLabel('Fechar').last);
    await esperar(tester);
    expect(find.text('Lição concluída!'), findsOneWidget);
    expect(find.text('Queres um lembrete diário?'), findsNothing);
  });

  testWidgets('o exame abre o Subiu e depois o nível Médio', (tester) async {
    caminhos = RepositorioCaminhoMemoria({
      'mat': const ProgressoCaminho(passo: RegrasCaminho.exame),
    });
    await abrir(tester, Rotas.caminho('mat'));
    expect(find.text('Fazer o exame do nível'), findsOneWidget);
    await tocar(tester, 'Fazer o exame do nível');
    await fazerLicao(tester);
    await tocar(tester, 'Próximo passo');
    await tocar(tester, 'Agora não');
    await settleImages(tester);

    expect(find.text('Passaste para Médio!'), findsOneWidget);
    expect(
      find.text('Concluíste o nível Iniciante em Matemática.'),
      findsOneWidget,
    );
    await tocar(tester, 'Começar o nível Médio');
    await settleImages(tester);
    expect(find.text('Matemática, Médio'), findsOneWidget);
    expect(find.bySemanticsLabel('Iniciante, concluído'), findsOneWidget);
  });

  testWidgets('um nível concluído mostra-se com todos os nós feitos', (
    tester,
  ) async {
    caminhos = RepositorioCaminhoMemoria({
      'mat': const ProgressoCaminho(nivel: NivelTrilha.medio, passo: 1),
    });
    await abrir(tester, Rotas.caminho('mat'));
    await tester.tap(find.bySemanticsLabel('Iniciante, concluído'));
    await esperar(tester);
    expect(find.text('Matemática, Iniciante'), findsOneWidget);
    expect(find.bySemanticsLabel('Exame do nível, feita'), findsOneWidget);
    // O botão continua a abrir o nó em curso (Médio, lição 2).
    expect(find.text('Avançar para a lição 3'), findsOneWidget);
  });

  testWidgets('um nível ou um nó bloqueado não abre', (tester) async {
    await abrir(tester, Rotas.caminho('mat'));
    await tester.tap(find.bySemanticsLabel('Médio, bloqueado'));
    await tester.tap(find.bySemanticsLabel('Lição 3, bloqueada'));
    await esperar(tester);
    expect(find.text('Matemática, Iniciante'), findsOneWidget);
    expect(find.text('1/5'), findsNothing);
  });

  testWidgets('× na lição volta ao Caminho sem contar', (tester) async {
    await abrir(tester, Rotas.caminho('mat'));
    await tocar(tester, 'Avançar para a lição 2');
    await tester.tap(find.bySemanticsLabel('Sair'));
    await esperar(tester);
    expect(find.text('Matemática, Iniciante'), findsOneWidget);
    expect(caminhos.ler(), isEmpty);
  });

  testWidgets('Progresso: os números contam uma lição do Caminho', (
    tester,
  ) async {
    await abrir(tester, Rotas.caminho('mat'));
    await tocar(tester, 'Avançar para a lição 2');
    await fazerLicao(tester);
    await tocar(tester, 'Voltar ao início');
    await tester.tap(find.text('Progresso').last);
    await settleImages(tester);

    expect(find.text('5'), findsOneWidget);
    expect(find.text('perguntas'), findsOneWidget);
    await tocar(tester, '30 dias');
    expect(find.text('perguntas'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
  });

  testWidgets('com movimento, «A caminhar…» até a mascote chegar', (
    tester,
  ) async {
    caminhos = RepositorioCaminhoMemoria({
      'mat': const ProgressoCaminho(passo: 1),
    });
    await abrir(tester, Rotas.caminho('mat', andou: true));
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures();
    await tocar(tester, 'Avançar para a lição 3');
    await tester.tap(find.bySemanticsLabel('Sair'));
    await esperar(tester);
    // Sair da lição não conta; agora com movimento, uma lição conta e anda.
    await tocar(tester, 'Avançar para a lição 3');
    await fazerLicao(tester);
    await tocar(tester, 'Próximo passo');
    await tocar(tester, 'Agora não');
    expect(find.text('A caminhar…'), findsOneWidget);
    await tester.pump(Movimento.caminhar);
    await tester.pump();
    expect(find.text('A caminhar…'), findsNothing);
    expect(find.text('Avançar para a lição 4'), findsOneWidget);
    // A mascote e o nó em curso começam a flutuar e a pulsar: deixa as
    // animações arrancarem antes de o teste acabar.
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('Resultado sem lição acabada volta ao Caminho', (tester) async {
    await abrir(tester, Rotas.resultadoLicao('mat'));
    await settleImages(tester);
    expect(find.text('Matemática, Iniciante'), findsOneWidget);
  });

  testWidgets('letra a 200 %: Resultado e Subiu não transbordam', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await abrir(tester, Rotas.resultadoLicao('mat'), extra: comFim(fimExame));
    expect(tester.takeException(), isNull);
    await tocar(tester, 'Próximo passo');
    await tocar(tester, 'Agora não');
    await settleImages(tester);
    expect(find.text('Passaste para Médio!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
