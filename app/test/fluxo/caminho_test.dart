import 'package:dondza/app/app.dart';
import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/conta/controlador_conta.dart';
import 'package:dondza/core/conta/lembretes.dart';
import 'package:dondza/core/conta/repositorio_conta.dart';
import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/design/movimento.dart';
import 'package:dondza/features/caminho/caminho_screen.dart';
import 'package:dondza/features/caminho/data/repositorio_caminho.dart';
import 'package:dondza/features/caminho/domain/caminho.dart';
import 'package:dondza/features/lembretes/lembretes_screen.dart';
import 'package:dondza/features/lembretes/primeiro_lembrete_screen.dart';
import 'package:dondza/features/lembretes/servico_lembretes.dart';
import 'package:dondza/features/progresso/data/repositorio_registo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/dados_caminho.dart';
import '../support/quiz_png.dart';
import '../support/sessao.dart';

/// O caminho de uma disciplina (`2-caminho`): os passos, a Marra, o
/// resultado, o lembrete e o Progresso.
void main() {
  late RepositorioCaminhoMemoria caminhos;
  late RepositorioRegistoMemoria registo;
  late ServicoLembretesFalso servico;

  ProviderContainer contentor(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(DondzaApp)));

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
          perfil: RepositorioContaFalso.exemplo.copyWith(
            lembretes: const Lembretes(hora: 18),
          ),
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

  /// Responde às 10 perguntas da Marra com a certa (144).
  Future<void> fazerMarra(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tocar(tester, '144');
      await tocar(tester, 'Confirmar');
      await tocar(tester, 'Próxima');
    }
    await settleImages(tester);
  }

  String marra(int no) => Rotas.licao('mat', NivelTrilha.iniciante, no);

  testWidgets('a começar: «Começar o passo 1», os nomes e os níveis', (
    tester,
  ) async {
    await abrir(tester, Rotas.caminho('ing'));
    expect(find.text('Inglês'), findsOneWidget);
    expect(find.text('Começar o passo 1'), findsOneWidget);
    expect(find.text('O verbo «to be»'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Passo 1, O verbo «to be», actual'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(RegExp(r'^Passo 2, .*, fechado$')),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Médio, fechado'), findsOneWidget);
    expect(find.bySemanticsLabel('Fim do nível, fechado'), findsOneWidget);
  });

  testWidgets('o passo em curso abre o quadro; voltar leva ao caminho', (
    tester,
  ) async {
    await abrir(tester, Rotas.caminho('ing'));
    await tocar(tester, 'Começar o passo 1');
    await settleImages(tester);
    expect(find.text('Percebi, quero experimentar'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Voltar').first);
    await esperar(tester);
    expect(find.text('Começar o passo 1'), findsOneWidget);
  });

  testWidgets('um passo fechado não abre: a frase fica 3 segundos', (
    tester,
  ) async {
    caminhos = RepositorioCaminhoMemoria({
      'ing': progressoAte(NivelTrilha.iniciante, 2),
    });
    await abrir(tester, Rotas.caminho('ing'));
    await tester.tap(find.bySemanticsLabel(RegExp(r'^Passo 5, .*, fechado$')));
    await tester.pump();
    expect(find.text('Ainda não. Passa primeiro o passo 3.'), findsOneWidget);
    expect(find.text('Começar o passo 3'), findsOneWidget);
    await tester.pump(EcraCaminho.duracaoAviso);
    await tester.pump();
    expect(find.text('Ainda não. Passa primeiro o passo 3.'), findsNothing);
  });

  testWidgets('um passo feito abre a folha com o melhor e «Repetir»', (
    tester,
  ) async {
    caminhos = RepositorioCaminhoMemoria({
      'mat': const ProgressoCaminho(
        passados: {'iniciante-1'},
        melhores: {'iniciante-1': 9},
      ),
    });
    await abrir(tester, Rotas.caminho('mat'));
    await tester.tap(find.bySemanticsLabel(RegExp(r'^Passo 1, .*, feito$')));
    await esperar(tester);
    expect(find.text('9 certas em 10'), findsOneWidget);
    await tocar(tester, 'Repetir');
    await settleImages(tester);
    expect(find.text('1 de 10'), findsOneWidget);
  });

  testWidgets('o Iniciante feito, sem Médio: «Escolher outra disciplina»', (
    tester,
  ) async {
    caminhos = RepositorioCaminhoMemoria({
      'ing': progressoAte(NivelTrilha.medio, 0),
    });
    await abrir(tester, Rotas.caminho('ing'));
    expect(find.text('Escolher outra disciplina'), findsOneWidget);
    expect(find.bySemanticsLabel('Iniciante, feito'), findsOneWidget);
    expect(find.bySemanticsLabel('Médio em breve'), findsOneWidget);
    expect(find.bySemanticsLabel('Fim do nível, feito'), findsOneWidget);
    await tocar(tester, 'Escolher outra disciplina');
    await settleImages(tester);
    expect(find.text('Disciplinas'), findsOneWidget);
  });

  testWidgets(
    'uma Marra: 10 perguntas → resultado → lembrete → caminho no passo 2',
    (tester) async {
      await abrir(tester, marra(0));
      expect(find.text('1 de 10'), findsOneWidget);

      await fazerMarra(tester);
      expect(find.text('Todas certas!'), findsOneWidget);
      expect(find.text('10 em 10.\nManingue nice!'), findsOneWidget);
      expect(caminhos.ler()['mat']!.passo, 1);
      // Cada resposta conta no registo do dia.
      expect(registo.ler().single.respostas, 10);

      await tocar(tester, 'Ir para o passo 2');
      expect(find.byType(EcraPrimeiroLembrete), findsOneWidget);
      expect(find.text('A que horas te lembro de marrar?'), findsOneWidget);
      expect(find.text('Lembra-me às 18:00'), findsOneWidget);
      await tocar(tester, 'Agora não');
      await settleImages(tester);

      // Sem movimento, o Dondo chega logo ao passo 2.
      expect(find.text('Começar o passo 2'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp(r'^Passo 1, .*, feito$')),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp(r'^Passo 2, .*, actual$')),
        findsOneWidget,
      );
      // «Agora não» desliga o lembrete: nada fica marcado.
      expect(servico.avisos, isEmpty);
    },
  );

  testWidgets('a folha do lembrete aparece só uma vez', (tester) async {
    await abrir(tester, marra(0));
    await fazerMarra(tester);
    await tocar(tester, 'Ir para o passo 2');
    await tocar(tester, 'Agora não');
    await settleImages(tester);
    // O passo 2 pelo quadro e o aquecimento, como o aluno.
    await tocar(tester, 'Começar o passo 2');
    await tocar(tester, 'Percebi, quero experimentar');
    await tocar(tester, 'Continuar a marrar');
    await settleImages(tester);
    await fazerMarra(tester);
    await tocar(tester, 'Ir para o passo 3');
    await settleImages(tester);
    expect(find.byType(EcraPrimeiroLembrete), findsNothing);
    expect(find.text('Começar o passo 3'), findsOneWidget);
  });

  testWidgets('«Ao fim da tarde» com licença marca o lembrete às 18h', (
    tester,
  ) async {
    await abrir(
      tester,
      Rotas.resultadoLicao('mat'),
      extra: comFim(fimMarra(TipoFim.passaste)),
    );
    await tocar(tester, 'Ir para o passo 4');
    await tocar(tester, 'Ao fim da tarde');
    await tocar(tester, 'Lembra-me às 18:00');
    await settleImages(tester);
    final lembrete = contentor(tester).read(contaProvider).perfil!.lembretes;
    expect((lembrete.ligado, lembrete.hora), (true, 18));
    expect(servico.avisos, isNotEmpty);
    expect(servico.avisos.every((a) => a.quando.hour == 18), isTrue);
    expect(find.text('Começar o passo 1'), findsOneWidget);
  });

  testWidgets('sem licença abre os Lembretes desligados', (tester) async {
    servico.deixa = false;
    await abrir(
      tester,
      Rotas.resultadoLicao('mat'),
      extra: comFim(fimMarra(TipoFim.passaste)),
    );
    await tocar(tester, 'Ir para o passo 4');
    await tocar(tester, 'Lembra-me às 18:00');
    await settleImages(tester);
    expect(find.byType(EcraLembretes), findsOneWidget);
    expect(
      find.text('Os avisos estão desligados no telemóvel'),
      findsOneWidget,
    );

    await tocar(tester, 'Ligar os avisos');
    expect(servico.definicoesAbertas, 1);
  });

  testWidgets('o passo 5 sem Médio escrito: «Acabaste o Iniciante!»', (
    tester,
  ) async {
    caminhos = RepositorioCaminhoMemoria({
      'mat': progressoAte(NivelTrilha.iniciante, 4),
    });
    await abrir(tester, marra(4));
    await fazerMarra(tester);
    expect(find.text('Acabaste o Iniciante!'), findsOneWidget);
    expect(
      find.text('10 certas em 10 no último passo do Iniciante.'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Iniciante, 5 de 5'), findsOneWidget);
    expect(find.bySemanticsLabel('Médio, Em breve'), findsOneWidget);
    expect(find.bySemanticsLabel('Difícil, Depois do Médio'), findsOneWidget);
    await tocar(tester, 'Escolher outra disciplina');
    await tocar(tester, 'Agora não');
    await settleImages(tester);
    expect(find.text('Disciplinas'), findsOneWidget);
  });

  testWidgets('um passo fechado não se abre por link', (tester) async {
    await abrir(tester, marra(4));
    await settleImages(tester);
    expect(find.text('1 de 10'), findsNothing);
    expect(find.text('Começar o passo 1'), findsOneWidget);
  });

  testWidgets('× na Marra volta ao caminho sem contar', (tester) async {
    await abrir(tester, marra(0));
    await tester.tap(find.bySemanticsLabel('Parar'));
    await esperar(tester);
    await tocar(tester, 'Parar por agora');
    await settleImages(tester);
    expect(find.text('Começar o passo 1'), findsOneWidget);
    expect(caminhos.ler(), isEmpty);
  });

  testWidgets('Progresso: os números contam uma Marra', (tester) async {
    await abrir(tester, marra(0));
    await fazerMarra(tester);
    await tocar(tester, 'Voltar ao Início');
    await tester.tap(find.text('Progresso').last);
    await settleImages(tester);

    expect(find.text('10 perguntas esta semana'), findsOneWidget);
    await tester.ensureVisible(find.text('30 dias'));
    await tocar(tester, '30 dias');
    expect(find.text('10 perguntas em 30 dias'), findsOneWidget);
  });

  testWidgets('com movimento, «A caminho do passo 2» até o Dondo chegar', (
    tester,
  ) async {
    caminhos = RepositorioCaminhoMemoria({
      'mat': progressoAte(NivelTrilha.iniciante, 1),
    });
    await abrir(tester, Rotas.caminho('mat'));
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures();
    GoRouter.of(tester.element(find.byType(EcraCaminho)))
        .go(Rotas.caminho('mat', andou: true));
    await tester.pump();
    await tester.pump();
    expect(find.text('A caminho do passo 2'), findsOneWidget);
    // 1,2 s a andar, mais o primeiro tique.
    await tester.pump(Movimento.caminhar + const Duration(milliseconds: 200));
    await tester.pump();
    expect(find.text('A caminho do passo 2'), findsNothing);
    expect(find.text('Começar o passo 2'), findsOneWidget);
    // Desliga o movimento outra vez: as animações sem fim param.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('resultado sem Marra acabada volta ao caminho', (tester) async {
    await abrir(tester, Rotas.resultadoLicao('mat'));
    await settleImages(tester);
    expect(find.text('Começar o passo 1'), findsOneWidget);
  });

  testWidgets('letra a 200 %: os 7 resultados não transbordam', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final (fim, progresso) in finsReferencia.values) {
      caminhos = RepositorioCaminhoMemoria({fim.disciplina: progresso});
      await abrir(
        tester,
        Rotas.resultadoLicao(fim.disciplina),
        extra: comFim(fim),
      );
      expect(tester.takeException(), isNull, reason: fim.tipo.name);
    }
  });
}
