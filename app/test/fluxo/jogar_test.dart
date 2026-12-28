import 'package:dondza/app/rotas.dart';
import 'package:dondza/features/disciplinas/quiz_screen.dart';
import 'package:dondza/features/jogar/batalhas_screen.dart';
import 'package:dondza/features/jogar/data/repositorio_duelos.dart';
import 'package:dondza/features/jogar/duelo_screen.dart';
import 'package:dondza/features/jogar/fim_duelo_screen.dart';
import 'package:dondza/features/jogar/jogar_screen.dart';
import 'package:dondza/features/jogar/procurar_screen.dart';
import 'package:dondza/features/salas/jogo_grupo_screen.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/dados_jogar.dart';
import '../support/dados_salas.dart';
import '../support/sessao.dart';

/// A aba Jogar e as batalhas: Praticar sozinho → treino → «Treino guardado»;
/// a última batalha e a desforra; a sala por código;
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

  group('Praticar sozinho', () {
    testWidgets('5 → treino de Português → «Treino guardado»', (tester) async {
      await abrir(tester, Rotas.jogar, extra: comDuelos(duelosTeste()));
      await tocar(tester, '5');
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
      expect(find.text('Treino guardado: +50 XP'), findsOneWidget);
      // A lista «Hoje» saiu do Jogar; o aviso sai sozinho (3 s).
      expect(find.text('Hoje'), findsNothing);
      await settleImages(tester);
      expect(find.text('Treino guardado: +50 XP'), findsNothing);
    });

    testWidgets('fechar a folha não começa nada', (tester) async {
      await abrir(tester, Rotas.jogar);
      await tocar(tester, '5');
      await tester.tap(find.bySemanticsLabel('Fechar').last);
      await esperar(tester);
      expect(find.text('Treino rápido'), findsNothing);
      expect(find.byType(EcraQuiz), findsNothing);
    });

    testWidgets('«Tirar dúvidas» ainda não abre', (tester) async {
      await abrir(tester, Rotas.jogar);
      await tocar(tester, 'Tirar dúvidas');
      expect(find.text('As Dúvidas chegam em breve.'), findsOneWidget);
    });
  });

  group('Batalha', () {
    testWidgets('Jogar → Batalhas → Procurar → 7 perguntas → VitoriaB', (
      tester,
    ) async {
      await abrir(tester, Rotas.jogar, extra: comDuelos(duelosTeste()));
      // O placar da última batalha abre as batalhas.
      await tester.tap(find.text('Adélia'));
      await esperar(tester);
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
      // A batalha acabada passa a ser a última, em grande.
      expect(find.text('6'), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
      expect(find.text('Desforra'), findsOneWidget);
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
      // Nas últimas batalhas continuam só as duas de antes.
      expect(find.text('Vitória'), findsOneWidget);
      expect(find.text('Derrota'), findsOneWidget);
    });

    testWidgets('Cancelar a procura volta a Batalhas', (tester) async {
      await abrir(tester, Rotas.batalhas, extra: comDuelos(DuelosParados()));
      await tocar(tester, 'Procurar adversário');
      expect(find.byType(EcraProcurar), findsOneWidget);
      expect(find.text('Matemática, Iniciante'), findsOneWidget);
      await tocar(tester, 'Cancelar');
      expect(find.byType(EcraBatalhas), findsOneWidget);
    });

    testWidgets('a disciplina escolhida vai para a procura', (tester) async {
      await abrir(tester, Rotas.batalhas, extra: comDuelos(DuelosParados()));
      await tocar(tester, 'Português');
      await tocar(tester, 'Procurar adversário');
      expect(find.text('Português, Iniciante'), findsOneWidget);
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

  group('a última batalha', () {
    testWidgets('ganhaste: 6 a 4, «Desforra» contra a Adélia', (tester) async {
      final semantica = tester.ensureSemantics();
      await abrir(tester, Rotas.jogar, extra: comDuelos(duelosTeste()));
      expect(
        find.bySemanticsLabel(
          'Última batalha, contra Adélia: ganhaste, 6 a 4. Ver as batalhas',
        ),
        findsOneWidget,
      );
      await tocar(tester, 'Desforra');
      expect(find.byType(EcraDuelo), findsOneWidget);
      expect(find.text('AD'), findsOneWidget);
      semantica.dispose();
    });

    testWidgets('perdeste: «Desforra»', (tester) async {
      await abrir(
        tester,
        Rotas.jogar,
        extra: comDuelos(
          duelosTeste(historico: [RepositorioDuelosFalso.exemplo.last]),
        ),
      );
      expect(find.text('Mário'), findsOneWidget);
      await tocar(tester, 'Desforra');
      expect(find.byType(EcraDuelo), findsOneWidget);
      expect(find.text('MK'), findsOneWidget);
    });

    testWidgets('sem batalhas: 0 a 0 e «Primeira batalha»', (tester) async {
      await abrir(
        tester,
        Rotas.jogar,
        extra: comDuelos(duelosTeste(historico: const [])),
      );
      expect(find.text('0'), findsNWidgets(2));
      await tocar(tester, 'Primeira batalha');
      expect(find.byType(EcraBatalhas), findsOneWidget);
    });

    testWidgets('a carregar e erro, com «Tentar outra vez»', (tester) async {
      final falha = DuelosParados(falhar: true);
      await abrir(tester, Rotas.jogar, extra: comDuelos(falha));
      expect(find.text('Tentar outra vez'), findsOneWidget);
      // O resto do Jogar continua à mão.
      expect(find.text('Praticar sozinho'), findsOneWidget);
      await tocar(tester, 'Tentar outra vez');
      expect(falha.pedidos, 2);
    });
  });

  group('a sala por código', () {
    testWidgets('6 dígitos de uma sala aberta entram nela', (tester) async {
      await abrir(
        tester,
        Rotas.jogar,
        extra: comSalas(salasTeste(abertas: true)),
      );
      await tester.enterText(find.byType(TextField), codigoPng);
      // Quem criou a sala começa logo: o jogo abre sozinho.
      await esperar(tester);
      await esperar(tester);
      expect(find.byType(EcraJogoGrupo), findsOneWidget);
    });

    testWidgets('um código sem sala diz que não há', (tester) async {
      await abrir(tester, Rotas.jogar, extra: comSalas(salasTeste()));
      await tester.enterText(find.byType(TextField), '111111');
      await esperar(tester);
      expect(find.byType(EcraJogar), findsOneWidget);
      expect(find.text('Não há nenhuma sala com este código.'), findsOneWidget);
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

    testWidgets('a folha do treino', (tester) async {
      await abrir(tester, Rotas.jogar);
      await tocar(tester, '5');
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
