import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/design/design.dart';
import 'package:dondza/features/caminho/domain/caminho.dart';
import 'package:dondza/features/caminho/widgets/corpo_rever.dart';
import 'package:dondza/features/disciplinas/disciplinas_screen.dart';
import 'package:dondza/features/jogar/domain/sozinho.dart';
import 'package:dondza/features/jogar/jogar_screen.dart';
import 'package:dondza/features/jogar/jogo_sozinho_screen.dart';
import 'package:dondza/features/jogar/sozinho_screen.dart';
import 'package:dondza/features/jogar/widgets/resultado_sozinho.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/dados_jogar.dart';
import '../support/dados_sozinho.dart';
import '../support/quiz_png.dart';
import '../support/sessao.dart';

/// O Sozinho (`11-sozinho`): só os passos já passados; a quantidade; o
/// jogo com os ecrãs da Marra; o resultado e a revisão.
void main() {
  setUpAll(loadAppFonts);

  List<Override> passados({int mat = 2, int por = 2}) =>
      passadosSozinho(mat: mat, por: por);

  Future<void> abrir(
    WidgetTester tester,
    String rota, {
    List<Override> extra = const [],
  }) async {
    await pumpDondza(
      tester,
      rota,
      overrides: [...sessao(), ...comJogar(), ...quizPng(), ...extra],
    );
    await settleImages(tester);
  }

  Future<void> tocar(WidgetTester tester, String texto) async {
    final alvo = find.text(texto).last;
    await tester.ensureVisible(alvo);
    await tester.tap(alvo);
    await esperar(tester);
  }

  /// Responde à pergunta com a primeira opção e passa à seguinte.
  Future<void> responder(WidgetTester tester) async {
    await tester.tap(
      find
          .descendant(
            of: find.byType(Respostas),
            matching: find.byType(Tocavel),
          )
          .first,
    );
    await esperar(tester);
    await tocar(tester, 'Confirmar');
    await tocar(
      tester,
      find.text('Próxima').evaluate().isNotEmpty
          ? 'Próxima'
          : 'Percebi, próxima',
    );
  }

  /// «Começar» e as perguntas a carregar.
  Future<void> comecar(WidgetTester tester) async {
    await tocar(tester, 'Começar');
    await settleImages(tester);
  }

  Segmento segmento(WidgetTester tester, int indice) =>
      tester.widget<Segmentos>(find.byType(Segmentos)).opcoes[indice];

  testWidgets('Jogar → «Sozinho» abre a escolha', (tester) async {
    await abrir(tester, Rotas.jogar, extra: passados());
    await tocar(tester, 'Sozinho');
    await settleImages(tester);
    expect(find.byType(EcraSozinho), findsOneWidget);
    expect(
      find.text('Só com perguntas dos\npassos que já passaste.'),
      findsOneWidget,
    );
  });

  testWidgets('sem passos: «Passa um destes» → Disciplinas', (tester) async {
    await abrir(tester, Rotas.sozinho, extra: passados(mat: 0, por: 0));
    expect(find.text('Aqui treinas o que já passaste.'), findsOneWidget);
    expect(find.text('Passa um destes e abre já'), findsOneWidget);
    // O passo 1 dos cadernos mais usados, cada um com «Começar».
    expect(find.text('Começar'), findsWidgets);
    await tocar(tester, 'Ver todas as disciplinas');
    await settleImages(tester);
    expect(find.byType(EcraDisciplinas), findsOneWidget);
  });

  testWidgets('só as disciplinas com passos passados, e quantos', (
    tester,
  ) async {
    await abrir(tester, Rotas.sozinho, extra: passados());
    expect(find.text('Tudo misturado'), findsOneWidget);
    expect(find.text('4 passos'), findsOneWidget);
    expect(find.text('Matemática'), findsOneWidget);
    expect(find.text('Português'), findsOneWidget);
    expect(find.text('2 passos'), findsNWidgets(2));
    expect(find.text('Física'), findsNothing);
    // 4 passos de 15 perguntas: chegam para 30.
    expect(segmento(tester, 1).bloqueado, isFalse);
    expect(segmento(tester, 2).bloqueado, isFalse);
  });

  testWidgets('um passo só (15 perguntas): 20 e 30 ficam a cinzento', (
    tester,
  ) async {
    await abrir(tester, Rotas.sozinho, extra: passados(mat: 1, por: 0));
    expect(find.text('1 passo'), findsNWidgets(2));
    expect(segmento(tester, 0).bloqueado, isFalse);
    expect(segmento(tester, 1).bloqueado, isTrue);
    expect(segmento(tester, 2).bloqueado, isTrue);
  });

  testWidgets(
    'tudo misturado: 10 perguntas só dos passos passados → resultado',
    (tester) async {
      await abrir(tester, Rotas.sozinho, extra: passados());
      await comecar(tester);
      expect(find.byType(EcraJogoSozinho), findsOneWidget);
      final daqui = RegExp(r'^(Matemática|Português), passo [12]$');
      for (var i = 0; i < 10; i++) {
        // Cada pergunta diz de onde vem, e vem de um passo passado.
        expect(find.textContaining(daqui), findsOneWidget);
        // No Sozinho, a errada não volta.
        expect(find.textContaining('Esta volta a aparecer.'), findsNothing);
        await responder(tester);
      }
      expect(find.byType(ResultadoSozinho), findsOneWidget);
      expect(find.text('Sozinho, tudo misturado'), findsOneWidget);
      expect(find.textContaining(' em 10'), findsOneWidget);
      expect(find.text('Jogar outra vez'), findsOneWidget);
    },
  );

  testWidgets('o resultado: rever as que falhei e jogar outra vez', (
    tester,
  ) async {
    await abrir(tester, Rotas.sozinho, extra: passados());
    await tocar(tester, 'Matemática');
    await comecar(tester);
    for (var i = 0; i < 10; i++) {
      await responder(tester);
    }
    expect(find.text('Sozinho, Matemática'), findsOneWidget);
    final rever = find.textContaining(RegExp(r'^Rever a'));
    expect(rever, findsOneWidget);
    expect(find.text('Falta-te perceber estas'), findsOneWidget);

    await tester.tap(rever);
    await esperar(tester);
    expect(find.byType(CorpoRever), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Voltar ao resultado').first);
    await esperar(tester);
    expect(find.byType(ResultadoSozinho), findsOneWidget);

    // Com a mesma escolha: Matemática outra vez, da pergunta 1.
    await tocar(tester, 'Jogar outra vez');
    await settleImages(tester);
    expect(find.byType(ResultadoSozinho), findsNothing);
    expect(find.textContaining(RegExp(r'^Matemática, passo')), findsOneWidget);
  });

  testWidgets('o × do resultado vai ao Jogar', (tester) async {
    await abrir(tester, Rotas.jogoSozinho('mat', 10), extra: passados());
    for (var i = 0; i < 10; i++) {
      await responder(tester);
    }
    await tester.tap(find.bySemanticsLabel('Fechar').first);
    await settleImages(tester);
    expect(find.byType(EcraJogar), findsOneWidget);
  });

  testWidgets('sair a meio não pergunta nada e não conta', (tester) async {
    await abrir(tester, Rotas.jogar, extra: passados());
    await tocar(tester, 'Sozinho');
    await settleImages(tester);
    await comecar(tester);
    await responder(tester);
    await tester.tap(find.bySemanticsLabel('Parar').first);
    await esperar(tester);
    expect(find.byType(EcraSozinho), findsOneWidget);
    expect(find.text('Queres parar aqui?'), findsNothing);
  });

  testWidgets('uma escolha que já não existe volta à escolha', (tester) async {
    await abrir(tester, Rotas.jogoSozinho('fis', 10), extra: passados());
    await esperar(tester);
    expect(find.byType(EcraSozinho), findsOneWidget);
  });

  group('regras', () {
    test('a frase do resultado', () {
      expect(
        fraseSozinho(certas: 8, total: 10),
        'Maningue nice!\nSó te faltaram duas.',
      );
      expect(
        fraseSozinho(certas: 9, total: 10),
        'Maningue nice!\nSó te faltou uma.',
      );
      expect(
        fraseSozinho(certas: 10, total: 10),
        'Maningue nice!\nNão falhaste nenhuma.',
      );
      expect(fraseSozinho(certas: 6, total: 10), 'Vais bem.\nFaltaram-te 4.');
      expect(
        fraseSozinho(certas: 2, total: 10),
        'Continua a treinar.\nFaltaram-te 8.',
      );
      expect(textoRever(1), 'Rever a que falhei');
      expect(textoRever(2), 'Rever as 2 que falhei');
    });

    test('10 dá sempre; 20 e 30 só com perguntas que cheguem', () {
      const opcao = OpcaoSozinho(
        id: 'mat',
        nome: 'Matemática',
        imagem: '',
        passos: [(disciplina: 'mat', nivel: NivelTrilha.iniciante, numero: 1)],
        perguntas: 15,
      );
      expect(opcao.chega(10), isTrue);
      expect(opcao.chega(20), isFalse);
      expect(opcao.textoPassos, '1 passo');
      expect(subtituloSozinho(opcao), 'Sozinho, Matemática');
      expect(RegrasCaminho.passosPorNivel, 5);
    });
  });

  group('letra a 200 %', () {
    setUp(() {
      TestWidgetsFlutterBinding
              .instance
              .platformDispatcher
              .textScaleFactorTestValue =
          2;
    });
    tearDown(
      TestWidgetsFlutterBinding
          .instance
          .platformDispatcher
          .clearTextScaleFactorTestValue,
    );

    testWidgets('a escolha', (tester) async {
      await abrir(tester, Rotas.sozinho, extra: passados());
      expect(find.text('Começar'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('sem passos', (tester) async {
      await abrir(tester, Rotas.sozinho, extra: passados(mat: 0, por: 0));
      expect(find.text('Passa um destes e abre já'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
