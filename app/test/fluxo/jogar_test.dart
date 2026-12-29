import 'package:dondza/app/rotas.dart';
import 'package:dondza/features/disciplinas/domain/fonte_ronda.dart';
import 'package:dondza/features/disciplinas/quiz_screen.dart';
import 'package:dondza/features/jogar/amigo_screen.dart';
import 'package:dondza/features/jogar/data/repositorio_duelos.dart';
import 'package:dondza/features/jogar/domain/duelo.dart';
import 'package:dondza/features/jogar/duelo_screen.dart';
import 'package:dondza/features/jogar/encontramos_screen.dart';
import 'package:dondza/features/jogar/fim_duelo_screen.dart';
import 'package:dondza/features/jogar/jogar_screen.dart';
import 'package:dondza/features/jogar/procurar_screen.dart';
import 'package:dondza/features/salas/jogo_grupo_screen.dart';
import 'package:dondza/features/salas/sala_screen.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/dados_jogar.dart';
import '../support/dados_salas.dart';
import '../support/quiz_png.dart';
import '../support/sessao.dart';

/// A aba Jogar (`6-jogar`): Jogar agora → À procura → Encontrámos (ou o
/// Dondo) → Duelo → VitoriaB; os outros modos (amigo, sala, sozinho).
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

  /// O Encontrámos com o [encontro], sem deixar passar a contagem.
  Future<void> encontrar(
    WidgetTester tester,
    Encontro encontro, {
    RepositorioDuelos? duelos,
  }) async {
    await pumpDondza(
      tester,
      Rotas.encontramos,
      overrides: [
        ...sessao(),
        ...comJogar(),
        ...comDuelos(duelos ?? duelosTeste()),
        ...comEncontro(encontro),
      ],
    );
    await tester.pump();
  }

  Future<void> tocar(WidgetTester tester, String texto) async {
    final alvo = find.text(texto).last;
    await tester.ensureVisible(alvo);
    await tester.tap(alvo);
    await esperar(tester);
  }

  /// Do Encontrámos ao Duelo: as páginas abrem e conta-se 3, 2, 1. Pára
  /// logo que o Duelo abre, para o relógio dele não andar.
  Future<void> contagem(WidgetTester tester) async {
    for (var i = 0; i < 60 && find.byType(EcraDuelo).evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(milliseconds: 300));
  }

  /// Responde à pergunta do Duelo com [opcao] e continua.
  Future<void> responder(WidgetTester tester, String opcao) async {
    await tocar(tester, opcao);
    await tocar(tester, 'Verificar');
    await tocar(tester, 'Continuar');
  }

  group('Batalha rápida', () {
    testWidgets(
      'Jogar agora → À procura → Encontrámos → 10 perguntas → VitoriaB',
      (tester) async {
        await abrir(tester, Rotas.jogar, extra: comDuelos(duelosTeste()));
        await tocar(tester, 'Jogar agora');

        // Alguém apareceu logo: Encontrámos, com a contagem.
        expect(find.byType(EcraEncontramos), findsOneWidget);
        expect(find.text('Encontrámos!'), findsOneWidget);
        expect(find.text('10 perguntas misturadas'), findsOneWidget);
        expect(find.text('Lápis na mão!'), findsOneWidget);
        expect(find.text('Só para treinar'), findsNothing);

        await contagem(tester);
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
        for (var i = 1; i < RegrasDuelo.perguntas; i++) {
          await responder(tester, 'x = 4');
        }

        expect(find.byType(EcraFimDuelo), findsOneWidget);
        expect(find.text('Ganhaste!'), findsOneWidget);
        expect(find.text('Por 9 respostas. Boa batalha.'), findsOneWidget);
        expect(find.text('+90'), findsOneWidget);
        expect(find.text('Desforra'), findsOneWidget);

        await tocar(tester, 'Voltar a Jogar');
        expect(find.byType(EcraJogar), findsOneWidget);
      },
    );

    testWidgets('a procura passa a qualquer nível a meio dos 10 s', (
      tester,
    ) async {
      await abrir(
        tester,
        Rotas.jogar,
        extra: comDuelos(duelosTeste(ninguem: true)),
      );
      await tocar(tester, 'Jogar agora');
      expect(find.byType(EcraProcurar), findsOneWidget);
      expect(find.text('À procura de alguém do teu nível'), findsOneWidget);
      expect(
        find.text('Se ninguém aparecer em 10 segundos, jogas contra o Dondo.'),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 5));
      expect(find.text('À procura de alguém para jogar'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await esperar(tester);

      // Ninguém apareceu: o Dondo, sempre dito como treino.
      expect(find.byType(EcraEncontramos), findsOneWidget);
      expect(find.text('Jogas comigo!'), findsOneWidget);
      expect(find.text('Só para treinar'), findsOneWidget);
      await contagem(tester);
      expect(find.byType(EcraDuelo), findsOneWidget);
      expect(find.text('DO'), findsOneWidget);
    });

    testWidgets('Cancelar sai da fila e volta a Jogar', (tester) async {
      final duelos = RepositorioDuelosFalso(
        quiz: RepositorioQuizPng(),
        espera: const Duration(seconds: 5),
      );
      await abrir(tester, Rotas.jogar, extra: comDuelos(duelos));
      await tocar(tester, 'Jogar agora');
      expect(duelos.naFila, isTrue);
      await tocar(tester, 'Cancelar');
      expect(find.byType(EcraJogar), findsOneWidget);
      expect(duelos.naFila, isFalse);
      // Quem aparecer depois já não conta.
      await tester.pump(const Duration(seconds: 5));
      await esperar(tester);
      expect(find.byType(EcraJogar), findsOneWidget);
      expect(find.byType(EcraEncontramos), findsNothing);
    });

    testWidgets('sem rede: «Tentar outra vez» procura de novo', (tester) async {
      final falha = DuelosParados(falhar: true);
      await abrir(tester, Rotas.procurar(), extra: comDuelos(falha));
      expect(find.text('Tentar outra vez'), findsOneWidget);
      await tocar(tester, 'Tentar outra vez');
      expect(falha.pedidos, 2);
      await tocar(tester, 'Cancelar');
      expect(find.byType(EcraJogar), findsOneWidget);
    });

    testWidgets('o adversário sai antes do início: procura-se outro', (
      tester,
    ) async {
      final duelos = RepositorioDuelosFalso(
        quiz: RepositorioQuizPng(),
        espera: const Duration(seconds: 2),
        adversarioSai: true,
      );
      await encontrar(tester, encontroAdelia, duelos: duelos);
      await esperar(tester);
      expect(find.byType(EcraProcurar), findsOneWidget);
      expect(find.text('A pessoa saiu. Vamos procurar outra.'), findsOneWidget);
      // A nova procura encontra outra pessoa, e essa fica.
      await tester.pump(const Duration(seconds: 2));
      await esperar(tester);
      expect(find.byType(EcraEncontramos), findsOneWidget);
      await contagem(tester);
      expect(find.byType(EcraDuelo), findsOneWidget);
    });

    testWidgets('o tempo acaba: conta como errada', (tester) async {
      await encontrar(tester, encontroAdelia);
      await contagem(tester);
      await tester.pump(const Duration(seconds: RegrasDuelo.segundos));
      await esperar(tester);
      expect(find.text('O tempo acabou.'), findsOneWidget);
      expect(find.text('Continuar'), findsOneWidget);
      // O relógio pára.
      await tester.pump(const Duration(seconds: 5));
      expect(find.text('0 s'), findsOneWidget);
    });

    testWidgets('× a meio volta a Jogar', (tester) async {
      await encontrar(tester, encontroAdelia);
      await contagem(tester);
      await responder(tester, 'x = 4');
      await tester.tap(find.bySemanticsLabel('Sair'));
      await esperar(tester);
      expect(find.byType(EcraJogar), findsOneWidget);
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
      expect(find.byType(EcraEncontramos), findsOneWidget);
      expect(find.text('Adélia'), findsOneWidget);
      await contagem(tester);
      expect(find.byType(EcraDuelo), findsOneWidget);
      expect(find.text('AD'), findsOneWidget);
    });

    testWidgets('contra o Dondo: treino e «Jogar outra vez»', (tester) async {
      await abrir(
        tester,
        Rotas.fimDuelo,
        extra: [
          ...comDuelos(DuelosParados()),
          ...comPartida(
            const PartidaDuelo(
              id: 'treino',
              disciplina: FonteMistura.id,
              adversario: Jogador.dondo,
              perguntas: [],
              pontosTu: 6,
              pontosAdversario: 4,
            ),
          ),
        ],
      );
      expect(find.text('Ganhaste ao Dondo!'), findsOneWidget);
      expect(
        find.text('Foi um treino: não conta para a liga.'),
        findsOneWidget,
      );
      expect(find.text('Desforra'), findsNothing);
      await tocar(tester, 'Jogar outra vez');
      expect(find.byType(EcraProcurar), findsOneWidget);
    });

    testWidgets('sem encontro, o Encontrámos volta a Jogar', (tester) async {
      await abrir(tester, Rotas.encontramos, extra: comDuelos(duelosTeste()));
      expect(find.byType(EcraJogar), findsOneWidget);
    });

    testWidgets('sem batalha, o Duelo volta a Jogar', (tester) async {
      await abrir(tester, Rotas.duelo, extra: comDuelos(duelosTeste()));
      expect(find.byType(EcraJogar), findsOneWidget);
    });
  });

  group('os outros modos', () {
    testWidgets('Com um amigo abre o desafio', (tester) async {
      await abrir(tester, Rotas.jogar);
      await tocar(tester, 'Com um amigo');
      await settleImages(tester);
      expect(find.byType(EcraDesafiarAmigo), findsOneWidget);
    });

    testWidgets('Sozinho → 5 de Português → «Treino guardado»', (tester) async {
      await abrir(tester, Rotas.jogar, extra: comDuelos(duelosTeste()));
      await tocar(tester, 'Sozinho');
      expect(find.text('Treino rápido'), findsOneWidget);
      await tocar(tester, 'Português');
      await tocar(tester, '5');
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
      // O aviso sai sozinho (3 s).
      await settleImages(tester);
      expect(find.text('Treino guardado: +50 XP'), findsNothing);
    });

    testWidgets('fechar a folha do treino não começa nada', (tester) async {
      await abrir(tester, Rotas.jogar);
      await tocar(tester, 'Sozinho');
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

  group('a sala da turma', () {
    testWidgets('«Criar sala» abre logo uma sala nova', (tester) async {
      await abrir(tester, Rotas.jogar, extra: comSalas(salasTeste()));
      await tocar(tester, 'Sala da turma');
      expect(find.text('Entrar com código'), findsOneWidget);
      await tocar(tester, 'Criar sala');
      await esperar(tester);
      expect(find.byType(EcraSala), findsOneWidget);
    });

    testWidgets('«Entrar com código» → sala aberta → o jogo', (tester) async {
      await abrir(
        tester,
        Rotas.jogar,
        extra: comSalas(salasTeste(abertas: true)),
      );
      await tocar(tester, 'Sala da turma');
      await tocar(tester, 'Entrar com código');
      expect(find.text('Entrar numa sala'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), codigoPng);
      // O botão só se activa no frame seguinte.
      await tester.pump();
      await tocar(tester, 'Entrar');
      // Quem criou a sala começa: o jogo abre sozinho.
      await esperar(tester);
      await esperar(tester);
      expect(find.byType(EcraJogoGrupo), findsOneWidget);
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
      await tocar(tester, 'Sozinho');
      expect(find.text('Começar treino'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('À procura', (tester) async {
      await abrir(tester, Rotas.procurar(), extra: comDuelos(DuelosParados()));
      expect(find.text('Cancelar'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Encontrámos, com o Dondo', (tester) async {
      await encontrar(tester, encontroDondo, duelos: DuelosParados());
      expect(find.text('Jogas comigo!'), findsOneWidget);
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
