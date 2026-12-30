import 'package:dondza/app/rotas.dart';
import 'package:dondza/features/jogar/amigo_screen.dart';
import 'package:dondza/features/jogar/data/repositorio_duelos.dart';
import 'package:dondza/features/jogar/domain/duelo.dart';
import 'package:dondza/features/jogar/duelo_screen.dart';
import 'package:dondza/features/jogar/encontramos_screen.dart';
import 'package:dondza/features/jogar/fim_duelo_screen.dart';
import 'package:dondza/features/jogar/jogar_screen.dart';
import 'package:dondza/features/jogar/procurar_screen.dart';
import 'package:dondza/features/salas/entrar_sala_screen.dart';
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

  /// Toca em [opcao] (vai logo) e espera os 1,5 s da certa à vista.
  Future<void> responder(WidgetTester tester, String opcao) async {
    await tocar(tester, opcao);
    await tester.pump(RegrasDuelo.mostrarCerta);
    await esperar(tester);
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
        expect(find.bySemanticsLabel('15 segundos'), findsOneWidget);
        expect(find.text('Pergunta 1 de 10'), findsOneWidget);
        // Não há «Confirmar» nem «Verificar»: tocar envia.
        expect(find.text('Verificar'), findsNothing);

        await tocar(tester, 'x = 2');
        expect(find.bySemanticsLabel(RegExp('x = 4, certa')), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp('x = 2, errada')), findsOneWidget);
        // A certa fica 1,5 s à vista e segue sozinho.
        await tester.pump(RegrasDuelo.mostrarCerta);
        await esperar(tester);
        expect(find.text('Pergunta 2 de 10'), findsOneWidget);
        for (var i = 1; i < RegrasDuelo.perguntas; i++) {
          await responder(tester, 'x = 4');
        }

        expect(find.byType(EcraFimDuelo), findsOneWidget);
        expect(find.text('Batalha com Mércia'), findsOneWidget);
        expect(find.text('Ganhaste!'), findsOneWidget);
        expect(find.text('9 contra 0'), findsOneWidget);
        expect(find.text('Jogar outra vez'), findsOneWidget);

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
      expect(find.text('Jogas com o Dondo'), findsOneWidget);
      expect(find.text('Só para treinar'), findsOneWidget);
      expect(find.text('Treino'), findsOneWidget);
      await contagem(tester);
      expect(find.byType(EcraDuelo), findsOneWidget);
      expect(find.text('Dondo'), findsOneWidget);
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
      await encontrar(tester, encontroMercia, duelos: duelos);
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

    testWidgets('o tempo acaba: conta como errada e segue', (tester) async {
      await encontrar(tester, encontroMercia);
      await contagem(tester);
      await tester.pump(const Duration(seconds: RegrasDuelo.segundos));
      await tester.pump();
      await tester.pump();
      expect(find.text('O tempo acabou.'), findsOneWidget);
      await tester.pump(RegrasDuelo.mostrarCerta);
      await esperar(tester);
      expect(find.text('Pergunta 2 de 10'), findsOneWidget);
    });

    testWidgets('à espera do adversário: «À espera de Mércia...»', (
      tester,
    ) async {
      await encontrar(
        tester,
        encontroMercia,
        duelos: duelosTeste(esperaAdversario: const Duration(seconds: 3)),
      );
      await contagem(tester);
      await tester.tap(find.text('x = 4'));
      await tester.pump();
      expect(find.text('À espera de Mércia...'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('x = 4, escolhida')), findsOneWidget);
      // Outro toque já não muda nada.
      await tester.tap(find.text('x = 2'));
      await tester.pump(const Duration(seconds: 3));
      await tester.pump();
      expect(find.text('À espera de Mércia...'), findsNothing);
      expect(find.bySemanticsLabel(RegExp('x = 4, certa')), findsOneWidget);
    });

    testWidgets('voltar a meio pergunta; «Sair» perde e volta a Jogar', (
      tester,
    ) async {
      final duelos = duelosTeste();
      await encontrar(tester, encontroMercia, duelos: duelos);
      await contagem(tester);
      await responder(tester, 'x = 4');
      await tester.binding.handlePopRoute();
      await esperar(tester);
      expect(find.text('Queres sair da batalha?'), findsOneWidget);
      expect(find.text('Se saíres agora, Mércia ganha.'), findsOneWidget);
      // «Continuar a jogar» fica na batalha.
      await tocar(tester, 'Continuar a jogar');
      expect(find.byType(EcraDuelo), findsOneWidget);
      await tester.binding.handlePopRoute();
      await esperar(tester);
      await tocar(tester, 'Sair');
      expect(find.byType(EcraJogar), findsOneWidget);
      expect(duelos.desistencias, 1);
    });

    testWidgets('perdeste: «Quero desforra» chama a mesma pessoa', (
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
      expect(find.text('Nelson ganhou'), findsOneWidget);
      expect(find.text('2 contra 3'), findsOneWidget);
      await tocar(tester, 'Quero desforra');
      expect(find.byType(EcraEncontramos), findsOneWidget);
      expect(find.text('Nelson'), findsOneWidget);
      await contagem(tester);
      expect(find.byType(EcraDuelo), findsOneWidget);
      expect(find.text('Nelson'), findsOneWidget);
    });

    testWidgets('perdeste: «Rever as que falhei» mostra a certa', (
      tester,
    ) async {
      await encontrar(tester, encontroMercia, duelos: duelosTeste(acerto: 1));
      await contagem(tester);
      for (var i = 0; i < RegrasDuelo.perguntas; i++) {
        await responder(tester, i < 2 ? 'x = 2' : 'x = 4');
      }
      expect(find.text('Mércia ganhou'), findsOneWidget);
      await tocar(tester, 'Rever as 2 que falhei');
      expect(find.text('1 de 2'), findsOneWidget);
      expect(find.text('Era x = 4.'), findsOneWidget);
      await tocar(tester, 'Próxima');
      await tocar(tester, 'Voltar ao resultado');
      expect(find.byType(EcraFimDuelo), findsOneWidget);
    });

    testWidgets('empate: «Desempatar»', (tester) async {
      await abrir(
        tester,
        Rotas.fimDuelo,
        extra: [
          ...comDuelos(DuelosParados()),
          ...comPartida(partidaPng(tu: 6, adversario: 6)),
        ],
      );
      expect(find.text('Empate!'), findsOneWidget);
      expect(find.text('Desempatar'), findsOneWidget);
      expect(find.text('Voltar a Jogar'), findsOneWidget);
    });

    testWidgets('contra o Dondo: treino e «Jogar outra vez»', (tester) async {
      await abrir(
        tester,
        Rotas.fimDuelo,
        extra: [
          ...comDuelos(DuelosParados()),
          ...comPartida(
            partidaPng(tu: 6, adversario: 4, contra: Jogador.dondo),
          ),
        ],
      );
      expect(find.text('Treino com o Dondo'), findsOneWidget);
      expect(find.text('Ganhaste!'), findsOneWidget);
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

    testWidgets('«Tirar dúvidas» ainda não abre', (tester) async {
      await abrir(tester, Rotas.jogar);
      await tocar(tester, 'Tirar dúvidas');
      expect(find.text('As Dúvidas chegam em breve.'), findsOneWidget);
    });
  });

  group('a sala da turma', () {
    testWidgets('«Criar uma sala» abre logo uma sala nova', (tester) async {
      await abrir(tester, Rotas.jogar, extra: comSalas(salasTeste()));
      await tocar(tester, 'Criar uma sala');
      await esperar(tester);
      expect(find.byType(EcraSala), findsOneWidget);
    });

    testWidgets('«Entrar numa sala» → sala aberta → o jogo', (tester) async {
      await abrir(
        tester,
        Rotas.jogar,
        extra: comSalas(salasTeste(abertas: true)),
      );
      await tocar(tester, 'Entrar numa sala');
      expect(find.byType(EcraEntrarSala), findsOneWidget);
      // Entra sozinho ao 6.º algarismo.
      await tester.enterText(find.byType(EditableText), codigoPng);
      await esperar(tester);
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

    testWidgets('À procura', (tester) async {
      await abrir(tester, Rotas.procurar(), extra: comDuelos(DuelosParados()));
      expect(find.text('Cancelar'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Encontrámos, com o Dondo', (tester) async {
      await encontrar(tester, encontroDondo, duelos: DuelosParados());
      expect(find.text('Jogas com o Dondo'), findsOneWidget);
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
