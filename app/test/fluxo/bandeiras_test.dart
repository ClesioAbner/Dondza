import 'package:dondza/app/rotas.dart';
import 'package:dondza/design/design.dart';
import 'package:dondza/features/bandeiras/bandeiras_screen.dart';
import 'package:dondza/features/bandeiras/controlador_bandeiras.dart';
import 'package:dondza/features/bandeiras/data/repositorio_progresso_bandeiras.dart';
import 'package:dondza/features/bandeiras/domain/bandeiras.dart';
import 'package:dondza/features/bandeiras/jogo_bandeiras_screen.dart';
import 'package:dondza/features/bandeiras/widgets/corpo_bandeira.dart';
import 'package:dondza/features/bandeiras/widgets/resultado_bandeiras.dart';
import 'package:dondza/features/caminho/widgets/corpo_rever.dart';
import 'package:dondza/features/disciplinas/domain/pergunta_quiz.dart';
import 'package:dondza/features/jogar/domain/duelo.dart';
import 'package:dondza/features/salas/sala_screen.dart';
import 'package:flutter/widgets.dart' show Size;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/dados_bandeiras.dart';
import '../support/dados_jogar.dart';
import '../support/dados_salas.dart';
import '../support/sessao.dart';

/// As Bandeiras (`12-bandeiras`): com quem jogas; sozinho, com a folha da
/// correcção; contra o Dondo, com o relógio dele; com amigos, numa sala;
/// e o que fica guardado.
void main() {
  setUpAll(loadAppFonts);

  Future<void> abrir(
    WidgetTester tester,
    String rota, {
    List<Override>? bandeiras,
    List<Override> extra = const [],
  }) async {
    await pumpDondza(
      tester,
      rota,
      overrides: [
        ...sessao(),
        ...comJogar(),
        ...bandeiras ?? bandeirasTeste(),
        ...extra,
      ],
    );
    await settleImages(tester);
  }

  Future<void> tocar(WidgetTester tester, String texto) async {
    final alvo = find.text(texto).last;
    await tester.ensureVisible(alvo);
    await tester.tap(alvo);
    await esperar(tester);
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(EcraJogoBandeiras)));

  JogoBandeiras jogo(WidgetTester tester, ModoBandeiras modo) =>
      container(tester).read(controladorBandeirasProvider(modo)).requireValue;

  ProgressoBandeiras progresso(WidgetTester tester) =>
      container(tester).read(progressoBandeirasProvider);

  /// Toca na opção [i] (um nome ou uma das quatro bandeiras).
  Future<void> opcao(WidgetTester tester, int i) async {
    final alvo = find
        .descendant(
          of: find.byType(CorpoBandeira),
          matching: find.byType(Tocavel),
        )
        .at(i);
    await tester.ensureVisible(alvo);
    await tester.tap(alvo);
    await tester.pump();
  }

  /// Uma opção errada da pergunta em jogo.
  int errada(PerguntaComCerta p) => (p.certa + 1) % p.pergunta.opcoes.length;

  /// Sozinho: responde (certa ou não) e passa à seguinte.
  Future<void> sozinho(WidgetTester tester, {bool certa = true}) async {
    final p = jogo(tester, ModoBandeiras.sozinho).atual;
    await opcao(tester, certa ? p.certa : errada(p));
    await esperar(tester);
    await tocar(tester, certa ? 'Próxima' : 'Percebi, próxima');
  }

  /// Contra o Dondo: responde já, espera por ele e pelos 1,5 s da certa.
  Future<void> contraDondo(WidgetTester tester, {bool certa = true}) async {
    final j = jogo(tester, ModoBandeiras.dondo);
    await opcao(tester, certa ? j.atual.certa : errada(j.atual));
    await tester.pump(j.dondo[j.indice].tempo);
    await tester.pump(RegrasDuelo.mostrarCerta);
    await tester.pump();
  }

  testWidgets('Jogar → «Bandeiras»: com quem jogas e quantas conheces', (
    tester,
  ) async {
    await abrir(tester, Rotas.jogar);
    await tocar(tester, 'Bandeiras');
    await settleImages(tester);
    expect(find.byType(EcraBandeiras), findsOneWidget);
    expect(find.text('Com quem queres jogar?'), findsOneWidget);
    expect(find.text('Com calma, sem relógio'), findsOneWidget);
    expect(find.text('Ele joga ao teu nível'), findsOneWidget);
    expect(find.text('De 2 a 10 pessoas'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Bandeiras que já conheces: 0 de 46'),
      findsOneWidget,
    );
  });

  group('sozinho', () {
    testWidgets(
      '10 certas: «10 em 10», sem lista; em 2 jogos ficam conhecidas',
      (tester) async {
        await abrir(tester, Rotas.bandeiras);
        await tocar(tester, 'Sozinho');
        expect(find.byType(EcraJogoBandeiras), findsOneWidget);
        // Ao princípio: as 10 do grupo 1, sem relógio.
        expect(
          jogo(tester, ModoBandeiras.sozinho).perguntas.map((p) => p.codigo),
          unorderedEquals(
            paisesTeste.where((p) => p.grupo == 1).map((p) => p.codigo),
          ),
        );
        expect(find.bySemanticsLabel(RegExp('segundos')), findsNothing);
        for (var i = 0; i < 10; i++) {
          expect(find.text('Bandeiras'), findsOneWidget);
          await sozinho(tester);
        }
        expect(find.byType(ResultadoBandeirasSozinho), findsOneWidget);
        expect(find.text('10 em 10'), findsOneWidget);
        expect(find.text('Olha bem para estas'), findsNothing);
        // Acertou-as num jogo: ainda não as conhece.
        expect(progresso(tester).conhecidas.total, 0);

        await tocar(tester, 'Jogar outra vez');
        for (var i = 0; i < 10; i++) {
          await sozinho(tester);
        }
        expect(progresso(tester).conhecidas.total, 10);
        await tocar(tester, 'Voltar às bandeiras');
        await settleImages(tester);
        expect(find.byType(EcraBandeiras), findsOneWidget);
        expect(
          find.bySemanticsLabel('Bandeiras que já conheces: 10 de 46'),
          findsOneWidget,
        );
      },
    );

    testWidgets('a folha da correcção diz o que é cada bandeira', (
      tester,
    ) async {
      await abrir(tester, Rotas.jogoBandeiras('sozinho'));
      var tocarVista = false;
      var paisVisto = false;
      var certaVista = false;
      final falhadas = <String>[];
      for (var i = 0; i < 10; i++) {
        final p = jogo(tester, ModoBandeiras.sozinho).atual;
        final naBandeira = p.pergunta.forma == FormaPergunta.escolherImagem;
        final deCerta = p.de[p.certa];
        if (i == 0) {
          await opcao(tester, p.certa);
          await esperar(tester);
          expect(find.text('Certa.'), findsOneWidget);
          expect(find.text('É a bandeira $deCerta.'), findsOneWidget);
          certaVista = true;
          await tocar(tester, 'Próxima');
          continue;
        }
        final e = errada(p);
        await opcao(tester, e);
        await esperar(tester);
        falhadas.add(p.pergunta.opcoes[p.certa]);
        if (naBandeira) {
          expect(find.text('Essa é ${p.de[e]}.'), findsOneWidget);
          expect(
            find.text(
              'A $deCerta é a que tem o visto. Volta a aparecer noutro jogo.',
            ),
            findsOneWidget,
          );
          // A certa diz-se também ao leitor de ecrã, não só pela cor.
          expect(
            find.bySemanticsLabel(
              RegExp('Bandeira ${p.pergunta.opcoes[p.certa]}, certa'),
            ),
            findsOneWidget,
          );
          tocarVista = true;
        } else {
          expect(
            find.text('Era ${p.pergunta.opcoes[p.certa]}.'),
            findsOneWidget,
          );
          expect(find.text('Volta a aparecer noutro jogo.'), findsOneWidget);
          paisVisto = true;
        }
        await tocar(tester, 'Percebi, próxima');
      }
      expect(certaVista && tocarVista && paisVisto, isTrue);
      expect(find.text('1 em 10'), findsOneWidget);
      expect(find.text('Olha bem para estas'), findsOneWidget);
      for (final nome in falhadas.take(3)) {
        expect(find.text(nome), findsOneWidget);
      }
    });

    testWidgets('Moçambique só sai em «Toca na bandeira»', (tester) async {
      await abrir(tester, Rotas.jogoBandeiras('sozinho'));
      final mz = jogo(
        tester,
        ModoBandeiras.sozinho,
      ).perguntas.singleWhere((p) => p.codigo == 'mz');
      expect(mz.pergunta.enunciado, 'Toca na bandeira de Moçambique');
    });

    testWidgets('sair a meio não pergunta nada e não conta', (tester) async {
      await abrir(tester, Rotas.bandeiras);
      await tocar(tester, 'Sozinho');
      await sozinho(tester);
      await tester.tap(find.bySemanticsLabel('Parar').first);
      await esperar(tester);
      expect(find.byType(EcraBandeiras), findsOneWidget);
      expect(find.text('Queres parar aqui?'), findsNothing);
      final guardado = ProviderScope.containerOf(
        tester.element(find.byType(EcraBandeiras)),
      ).read(progressoBandeirasProvider);
      expect(guardado.conhecidas.acertos, isEmpty);
    });
  });

  group('contra o Dondo', () {
    testWidgets('responde, espera pelo Dondo, vê a cara dele e passa sozinho', (
      tester,
    ) async {
      await abrir(tester, Rotas.bandeiras);
      await tocar(tester, 'Contra o Dondo');
      expect(find.text('Bandeira 1 de 10'), findsOneWidget);
      expect(find.text('Tu'), findsOneWidget);
      expect(find.text('Dondo'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('segundos')), findsWidgets);

      final j = jogo(tester, ModoBandeiras.dondo);
      // O Dondo acerta 6 em 10 (o nível com que começa).
      expect(j.dondo.where((r) => r.escolhida >= 0), hasLength(10));
      await opcao(tester, j.atual.certa);
      expect(find.text('À espera do Dondo...'), findsOneWidget);
      // Ainda não se vê o que o Dondo escolheu.
      expect(
        find.bySemanticsLabel(RegExp('o Dondo escolheu esta')),
        findsNothing,
      );

      await tester.pump(j.dondo[0].tempo);
      await tester.pump();
      expect(find.text('À espera do Dondo...'), findsNothing);
      expect(
        find.bySemanticsLabel(RegExp('o Dondo escolheu esta')),
        findsOneWidget,
      );
      expect(find.text('Bandeira 1 de 10'), findsOneWidget);

      await tester.pump(RegrasDuelo.mostrarCerta);
      await tester.pump();
      expect(find.text('Bandeira 2 de 10'), findsOneWidget);
      expect(jogo(tester, ModoBandeiras.dondo).pontosTu, 1);
    });

    testWidgets('o tempo acaba: conta como errada', (tester) async {
      await abrir(tester, Rotas.jogoBandeiras('dondo'));
      await tester.pump(const Duration(seconds: RegrasBandeiras.segundos));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(RegrasDuelo.mostrarCerta);
      await tester.pump();
      final j = jogo(tester, ModoBandeiras.dondo);
      expect(j.indice, 1);
      expect(j.marcasTu, [false]);
      expect(find.text('Bandeira 2 de 10'), findsOneWidget);
    });

    testWidgets('ganhar: «Ganhaste!» e o Dondo sobe um nível', (tester) async {
      await abrir(tester, Rotas.jogoBandeiras('dondo'));
      for (var i = 0; i < 10; i++) {
        await contraDondo(tester);
      }
      await esperar(tester);
      expect(find.byType(ResultadoBandeirasDondo), findsOneWidget);
      expect(find.text('Bandeiras contra o Dondo'), findsOneWidget);
      expect(find.text('Ganhaste!'), findsOneWidget);
      expect(find.text('10 contra 6'), findsOneWidget);
      expect(find.text('Jogar outra vez'), findsOneWidget);
      expect(find.text('Voltar às bandeiras'), findsOneWidget);
      expect(progresso(tester).nivelDondo, 7);
    });

    testWidgets('perder: «Ganhou o Dondo», desforra e rever', (tester) async {
      await abrir(tester, Rotas.jogoBandeiras('dondo'));
      for (var i = 0; i < 10; i++) {
        await contraDondo(tester, certa: false);
      }
      await esperar(tester);
      expect(find.text('Ganhou\no Dondo'), findsOneWidget);
      expect(find.text('0 contra 6'), findsOneWidget);
      expect(progresso(tester).nivelDondo, 5);
      expect(find.text('Quero desforra'), findsOneWidget);

      await tocar(tester, 'Rever as 10 que falhei');
      expect(find.byType(CorpoRever), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Voltar ao resultado').first);
      await esperar(tester);
      expect(find.byType(ResultadoBandeirasDondo), findsOneWidget);

      // A desforra é outro jogo, com o Dondo um nível abaixo.
      await tocar(tester, 'Quero desforra');
      expect(find.text('Bandeira 1 de 10'), findsOneWidget);
      final j = jogo(tester, ModoBandeiras.dondo);
      expect(
        [
          for (final (i, r) in j.dondo.indexed)
            r.escolhida == j.perguntas[i].certa,
        ].where((c) => c),
        hasLength(5),
      );
    });

    testWidgets('sair a meio volta às Bandeiras e não conta', (tester) async {
      await abrir(tester, Rotas.bandeiras);
      await tocar(tester, 'Contra o Dondo');
      await contraDondo(tester);
      // O botão de voltar do telemóvel.
      await tester.binding.handlePopRoute();
      await esperar(tester);
      expect(find.byType(EcraBandeiras), findsOneWidget);
      final guardado = ProviderScope.containerOf(
        tester.element(find.byType(EcraBandeiras)),
      ).read(progressoBandeirasProvider);
      expect(guardado.nivelDondo, RegrasBandeiras.dondoInicio);
      expect(guardado.conhecidas.acertos, isEmpty);
    });
  });

  testWidgets('«Com amigos» abre uma sala já em «10 bandeiras»', (
    tester,
  ) async {
    await abrir(tester, Rotas.bandeiras, extra: comSalas(salasTeste()));
    await tocar(tester, 'Com amigos');
    await esperar(tester);
    expect(find.byType(EcraSala), findsOneWidget);
    expect(find.text('10 bandeiras'), findsOneWidget);
  });

  testWidgets('o progresso guardado volta a aparecer', (tester) async {
    final guardado = RepositorioProgressoBandeirasMemoria(
      ProgressoBandeiras(
        conhecidas: ConhecidasBandeiras(
          acertos: {for (final p in paisesTeste.take(12)) p.codigo: 2},
        ),
        nivelDondo: 8,
      ),
    );
    await abrir(
      tester,
      Rotas.bandeiras,
      bandeiras: bandeirasTeste(progresso: guardado),
    );
    expect(
      find.bySemanticsLabel('Bandeiras que já conheces: 12 de 46'),
      findsOneWidget,
    );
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

    testWidgets('com quem jogas', (tester) async {
      await abrir(tester, Rotas.bandeiras);
      expect(find.text('Com quem queres jogar?'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('sozinho, com a folha, e o resultado', (tester) async {
      await abrir(tester, Rotas.jogoBandeiras('sozinho'));
      final p = jogo(tester, ModoBandeiras.sozinho).atual;
      await opcao(tester, errada(p));
      await esperar(tester);
      expect(find.text('Percebi, próxima'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tocar(tester, 'Percebi, próxima');
      for (var i = 1; i < 10; i++) {
        await sozinho(tester);
      }
      expect(find.text('9 em 10'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('contra o Dondo e o resultado', (tester) async {
      await abrir(tester, Rotas.jogoBandeiras('dondo'));
      expect(tester.takeException(), isNull);
      for (var i = 0; i < 10; i++) {
        await contraDondo(tester);
      }
      await esperar(tester);
      expect(find.text('Ganhaste!'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('a 360 × 640, a folha da correcção não tapa as respostas', (
    tester,
  ) async {
    await abrir(tester, Rotas.jogoBandeiras('sozinho'));
    tester.view.physicalSize = const Size(360, 640) * 3;
    tester.view.devicePixelRatio = 3;
    await tester.pump();
    for (var i = 0; i < 10; i++) {
      final p = jogo(tester, ModoBandeiras.sozinho).atual;
      await opcao(tester, errada(p));
      await esperar(tester);
      expect(tester.takeException(), isNull);
      final folha = tester.getRect(find.byType(PainelCorreccao));
      final respostas = find.descendant(
        of: find.byType(CorpoBandeira),
        matching: find.byType(Tocavel),
      );
      for (var r = 0; r < p.pergunta.opcoes.length; r++) {
        await tester.ensureVisible(respostas.at(r));
        await tester.pump();
        expect(
          tester.getRect(respostas.at(r)).top,
          lessThan(folha.top),
          reason: 'a resposta ${r + 1} da bandeira ${i + 1}',
        );
      }
      await tocar(tester, 'Percebi, próxima');
    }
  });
}
