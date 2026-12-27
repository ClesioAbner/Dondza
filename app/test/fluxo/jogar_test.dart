import 'package:dondza/app/rotas.dart';
import 'package:dondza/features/disciplinas/quiz_screen.dart';
import 'package:dondza/features/jogar/batalhas_screen.dart';
import 'package:dondza/features/jogar/duelo_screen.dart';
import 'package:dondza/features/jogar/fim_duelo_screen.dart';
import 'package:dondza/features/jogar/jogar_screen.dart';
import 'package:dondza/features/jogar/procurar_screen.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/dados_jogar.dart';
import '../support/sessao.dart';

/// A aba Jogar e as batalhas (fluxo 7): Praticar → treino → JogarOk;
/// Batalhas → Procurar → Duelo → VitoriaB → Desforra.
void main() {
  setUpAll(loadAppFonts);

  Future<void> abrir(
    WidgetTester tester,
    String rota, {
    List<Override> extra = const [],
  }) async {
    await pumpDondza(
      tester,
      rota,
      overrides: [...sessao(), ...comJogar(), ...extra],
    );
    await settleImages(tester);
  }

  Future<void> tocar(WidgetTester tester, String texto) async {
    final alvo = find.text(texto).last;
    await tester.ensureVisible(alvo);
    await tester.tap(alvo);
    await esperar(tester);
  }

  /// Responde à pergunta do Duelo com [opcao] e continua.
  Future<void> responder(WidgetTester tester, String opcao) async {
    await tocar(tester, opcao);
    await tocar(tester, 'Verificar');
    await tocar(tester, 'Continuar');
  }

  group('Praticar', () {
    testWidgets('JogarVazio → treino de 5 → JogarOk com a linha nova', (
      tester,
    ) async {
      await abrir(tester, Rotas.jogar, extra: comDuelos(duelosTeste()));
      expect(find.text('Ainda não jogaste hoje'), findsOneWidget);

      await tocar(tester, 'Jogar a primeira');
      expect(find.text('Treino rápido'), findsOneWidget);
      await tocar(tester, 'Português');
      await tocar(tester, 'Começar treino');
      await settleImages(tester);
      expect(find.byType(EcraQuiz), findsOneWidget);

      for (var i = 0; i < 5; i++) {
        await tocar(tester, '1962');
        await tocar(tester, 'Verificar');
        await tocar(tester, 'Continuar');
      }
      expect(find.text('Ronda concluída!'), findsOneWidget);
      await tocar(tester, 'Voltar');

      expect(find.byType(EcraJogar), findsOneWidget);
      expect(find.text('Treino guardado · +50 XP'), findsOneWidget);
      // A chama conta o dia de hoje.
      expect(find.bySemanticsLabel('1 dia seguido'), findsOneWidget);

      // O nome da disciplina vem dos ficheiros; entretanto o aviso sai
      // sozinho (3 s).
      await settleImages(tester);
      expect(find.text('Treino de Português'), findsOneWidget);
      expect(find.text('5 de 5 certas · +50 XP'), findsOneWidget);
      expect(find.text('Treino guardado · +50 XP'), findsNothing);
    });

    testWidgets('fechar a folha não começa nada', (tester) async {
      await abrir(tester, Rotas.jogar);
      await tocar(tester, 'Praticar');
      await tester.tap(find.bySemanticsLabel('Fechar').last);
      await esperar(tester);
      expect(find.text('Treino rápido'), findsNothing);
      expect(find.byType(EcraQuiz), findsNothing);
    });

    testWidgets('Dúvidas ainda não abre', (tester) async {
      await abrir(tester, Rotas.jogar);
      await tocar(tester, 'Dúvidas');
      expect(find.text('As Dúvidas chegam em breve.'), findsOneWidget);
    });
  });

  group('Batalha', () {
    testWidgets('Jogar → Batalhas → Procurar → 7 perguntas → VitoriaB', (
      tester,
    ) async {
      await abrir(tester, Rotas.jogar, extra: comDuelos(duelosTeste()));
      await tocar(tester, 'Batalha');
      expect(find.byType(EcraBatalhas), findsOneWidget);
      expect(find.text('Vitória'), findsOneWidget);

      await tocar(tester, 'Procurar adversário');
      expect(find.byType(EcraDuelo), findsOneWidget);
      expect(find.text('15 s'), findsOneWidget);

      // Sem escolha, «Verificar» não faz nada.
      await tocar(tester, 'Verificar');
      expect(find.text('Continuar'), findsNothing);

      await tocar(tester, 'x = 2');
      await tocar(tester, 'Verificar');
      expect(
        find.bySemanticsLabel(RegExp('x = 4, resposta certa')),
        findsOneWidget,
      );
      await tocar(tester, 'Continuar');
      for (var i = 1; i < 7; i++) {
        await responder(tester, 'x = 4');
      }

      expect(find.byType(EcraFimDuelo), findsOneWidget);
      expect(find.text('Ganhaste!'), findsOneWidget);
      expect(find.text('Por 6 respostas. Boa batalha.'), findsOneWidget);
      expect(find.text('+60'), findsOneWidget);

      await tocar(tester, 'Voltar a Jogar');
      expect(find.byType(EcraJogar), findsOneWidget);
      expect(find.text('Batalha ganha'), findsOneWidget);
      expect(find.text('6 contra 0'), findsOneWidget);
    });

    testWidgets('o tempo acaba: conta como errada', (tester) async {
      await abrir(tester, Rotas.batalhas, extra: comDuelos(duelosTeste()));
      await tocar(tester, 'Procurar adversário');
      await tester.pump(const Duration(seconds: 15));
      await esperar(tester);
      expect(find.text('O tempo acabou.'), findsOneWidget);
      expect(find.text('Continuar'), findsOneWidget);
      // O relógio pára.
      await tester.pump(const Duration(seconds: 5));
      expect(find.text('0 s'), findsOneWidget);
    });

    testWidgets('× a meio volta a Batalhas e a batalha não conta', (
      tester,
    ) async {
      await abrir(tester, Rotas.batalhas, extra: comDuelos(duelosTeste()));
      await tocar(tester, 'Procurar adversário');
      await responder(tester, 'x = 4');
      await tester.tap(find.bySemanticsLabel('Sair'));
      await esperar(tester);
      expect(find.byType(EcraBatalhas), findsOneWidget);
      expect(find.text('Batalha ganha'), findsNothing);
    });

    testWidgets('Cancelar a procura volta a Batalhas', (tester) async {
      await abrir(tester, Rotas.batalhas, extra: comDuelos(DuelosParados()));
      await tocar(tester, 'Procurar adversário');
      expect(find.byType(EcraProcurar), findsOneWidget);
      expect(find.text('Matemática · Iniciante'), findsOneWidget);
      await tocar(tester, 'Cancelar');
      expect(find.byType(EcraBatalhas), findsOneWidget);
    });

    testWidgets('a disciplina escolhida vai para a procura', (tester) async {
      await abrir(tester, Rotas.batalhas, extra: comDuelos(DuelosParados()));
      await tocar(tester, 'Português');
      await tocar(tester, 'Procurar adversário');
      expect(find.text('Português · Iniciante'), findsOneWidget);
    });

    testWidgets('uma das últimas batalhas pede a desforra', (tester) async {
      await abrir(tester, Rotas.batalhas, extra: comDuelos(duelosTeste()));
      await tocar(tester, 'Derrota');
      expect(find.byType(EcraDuelo), findsOneWidget);
      expect(find.text('MK'), findsOneWidget);
    });

    testWidgets('a VitoriaB pede a desforra contra a mesma pessoa', (
      tester,
    ) async {
      await abrir(
        tester,
        Rotas.fimDuelo,
        extra: [
          ...comDuelos(duelosTeste()),
          ...comPartida(partidaPng(tu: 2, adversario: 3)),
        ],
      );
      expect(find.text('Perdeste'), findsOneWidget);
      await tocar(tester, 'Desforra');
      await settleImages(tester);
      expect(find.byType(EcraDuelo), findsOneWidget);
      expect(find.text('AD'), findsOneWidget);
    });

    testWidgets('sem batalha, o Duelo e o fim voltam a Batalhas', (
      tester,
    ) async {
      await abrir(tester, Rotas.duelo, extra: comDuelos(duelosTeste()));
      expect(find.byType(EcraBatalhas), findsOneWidget);
    });

    testWidgets('as últimas batalhas: a carregar e erro', (tester) async {
      final falha = DuelosParados(falhar: true);
      await abrir(tester, Rotas.batalhas, extra: comDuelos(falha));
      expect(find.text('Não foi possível ver as batalhas'), findsOneWidget);
      await tocar(tester, 'Não foi possível ver as batalhas');
      expect(falha.pedidos, 2);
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

    testWidgets('a folha do Praticar', (tester) async {
      await abrir(tester, Rotas.jogar);
      await tocar(tester, 'Praticar');
      expect(find.text('Começar treino'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a VitoriaB', (tester) async {
      await abrir(
        tester,
        Rotas.fimDuelo,
        extra: comPartida(partidaPng(tu: 6, adversario: 4)),
      );
      expect(find.text('Ganhaste!'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
