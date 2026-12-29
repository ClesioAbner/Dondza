import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/partilha.dart';
import 'package:dondza/design/design.dart';
import 'package:dondza/features/jogar/data/repositorio_duelos.dart';
import 'package:dondza/features/jogar/domain/jogador.dart';
import 'package:dondza/features/jogar/jogar_screen.dart';
import 'package:dondza/features/mundo/controlador_mundo.dart';
import 'package:dondza/features/salas/controlador_cultura.dart';
import 'package:dondza/features/salas/criar_sala_screen.dart';
import 'package:dondza/features/salas/data/repositorio_salas.dart';
import 'package:dondza/features/salas/domain/sala.dart';
import 'package:dondza/features/salas/jogo_grupo_screen.dart';
import 'package:dondza/features/salas/podio_screen.dart';
import 'package:dondza/features/salas/sala_screen.dart';
import 'package:dondza/features/salas/widgets/fim_cultura.dart';
import 'package:flutter/services.dart' show SystemChannels;
import 'package:flutter/widgets.dart' show EditableText;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/dados_jogar.dart';
import '../support/dados_salas.dart';
import '../support/quiz_png.dart';
import '../support/sessao.dart';

/// A sala da turma: Criar sala → Sala → jogo → Podio; Codigo_Sala;
/// Jogador; e o Duelo de bandeiras (Duelo4).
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

  /// A sala da Adélia já com o Mário e contigo sentados: sem nada a mudar
  /// sozinho (o jogo não começa enquanto se testa).
  Sala salaDaAdelia({int lugares = 4}) => Sala(
    codigo: codigoPng,
    config: const ConfigSala(),
    anfitriao: adelia,
    jogadores: const [adelia, mario, Jogador.tu],
    lugares: lugares,
  );

  /// Salas onde já está aberta [sala].
  RepositorioSalasFalso salasCom(Sala sala) => RepositorioSalasFalso(
    quiz: RepositorioQuizPng(),
    chegada: Duration.zero,
    acerto: 0,
    abertas: [sala],
  );

  /// Abre a sala nova (Criar sala) e espera os dois colegas sentarem-se.
  Future<void> criarSala(WidgetTester tester, RepositorioSalas salas) async {
    await abrir(tester, Rotas.criarSala, extra: comSalas(salas));
    await esperar(tester);
  }

  testWidgets('Jogar → Sala da turma → Criar sala → Sala → Pódio → de novo', (
    tester,
  ) async {
    await abrir(tester, Rotas.jogar, extra: comSalas(salasTeste()));
    await tocar(tester, 'Sala da turma');
    await tocar(tester, 'Criar sala');
    await esperar(tester);
    // A sala abre logo, com o código a giz e o jogo por omissão.
    expect(find.byType(EcraSala), findsOneWidget);
    expect(find.text('Sala de Ana'), findsOneWidget);
    expect(find.text('482 915'), findsOneWidget);
    expect(find.text('10 perguntas misturadas'), findsOneWidget);
    expect(find.text('Nelson'), findsOneWidget);
    expect(find.text('Mércia'), findsOneWidget);
    expect(find.text('Livre'), findsOneWidget);

    await tocar(tester, 'Mudar o jogo');
    await tocar(tester, 'Matemática');
    await tocar(tester, '5');
    await tocar(tester, '10 s');
    await tocar(tester, 'Guardar');
    expect(find.text('5 perguntas de Matemática'), findsOneWidget);

    await tocar(tester, 'Começar');
    expect(find.byType(EcraJogoGrupo), findsOneWidget);
    expect(find.text('10 s'), findsOneWidget);
    expect(find.text('1/5'), findsOneWidget);

    for (var i = 0; i < 5; i++) {
      await tocar(tester, 'x = 4');
      await tocar(tester, 'Verificar');
      expect(find.text('Certo!'), findsOneWidget);
      await tocar(tester, 'Continuar');
    }
    expect(find.byType(EcraPodio), findsOneWidget);
    expect(find.text('Matemática, 5 perguntas'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('1.º Tu, 5 certas')), findsOneWidget);

    await tocar(tester, 'Jogar de novo');
    expect(find.byType(EcraSala), findsOneWidget);
    expect(find.text('Começar'), findsOneWidget);

    // A criação não fica para trás: voltar leva ao Jogar.
    await tester.tap(find.bySemanticsLabel('Sair da sala').first);
    await esperar(tester);
    expect(find.byType(EcraCriarSala), findsNothing);
  });

  testWidgets('o tempo acaba: «O tempo acabou» e conta como errada', (
    tester,
  ) async {
    await criarSala(tester, salasTeste());
    await tocar(tester, 'Mudar o jogo');
    await tocar(tester, '10 s');
    await tocar(tester, 'Guardar');
    await tocar(tester, 'Começar');
    await tester.pump(const Duration(seconds: 10));
    await esperar(tester);
    expect(find.textContaining('O tempo acabou.'), findsOneWidget);
    expect(find.bySemanticsLabel('Tu: 0 pontos'), findsOneWidget);
  });

  testWidgets('× a meio do jogo volta a Jogar e não conta', (tester) async {
    await criarSala(tester, salasTeste());
    await tocar(tester, 'Começar');
    await tester.tap(find.bySemanticsLabel('Sair'));
    await esperar(tester);
    expect(find.byType(EcraJogoGrupo), findsNothing);
  });

  group('Codigo_Sala', () {
    Future<void> abrirCodigo(
      WidgetTester tester,
      RepositorioSalas salas,
    ) async {
      await abrir(tester, Rotas.jogar, extra: comSalas(salas));
      await tocar(tester, 'Sala da turma');
      await tocar(tester, 'Entrar com código');
    }

    testWidgets('um código sem sala diz o erro', (tester) async {
      await abrirCodigo(tester, salasTeste());
      await tester.enterText(find.byType(EditableText), '111111');
      await esperar(tester);
      expect(find.text('111 111'), findsOneWidget);
      await tocar(tester, 'Entrar');
      expect(find.text('Não há nenhuma sala com este código.'), findsOneWidget);
    });

    testWidgets('uma sala cheia diz que está cheia', (tester) async {
      await abrirCodigo(
        tester,
        salasCom(
          const Sala(
            codigo: codigoPng,
            config: ConfigSala(),
            anfitriao: adelia,
            jogadores: [adelia, mario],
            lugares: 2,
          ),
        ),
      );
      await tester.enterText(find.byType(EditableText), codigoPng);
      await tester.pump();
      await tocar(tester, 'Entrar');
      expect(find.text('Esta sala já está cheia.'), findsOneWidget);
    });

    testWidgets('a sala da Adélia: esperar e jogar', (tester) async {
      await abrirCodigo(tester, salasTeste(abertas: true));
      // Sem os 6 algarismos, «Entrar» não faz nada.
      await tester.enterText(find.byType(EditableText), '4829');
      await tocar(tester, 'Entrar');
      expect(find.text('Entrar numa sala'), findsOneWidget);

      await tester.enterText(find.byType(EditableText), codigoPng);
      // O botão só se activa no frame seguinte.
      await tester.pump();
      await tocar(tester, 'Entrar');
      // Quem criou a sala começa: o jogo abre sozinho.
      await esperar(tester);
      await esperar(tester);
      expect(find.byType(EcraJogoGrupo), findsOneWidget);
      expect(find.text('1/10'), findsOneWidget);
    });
  });

  group('Sala', () {
    testWidgets('«Quantos jogam?»: 2, 4, 6, 8 e 10 carteiras', (tester) async {
      await criarSala(tester, salasTeste());
      // Três sentados: 4 lugares deixam 1 livre.
      expect(find.text('Livre'), findsOneWidget);
      for (final n in [6, 8, 10, 4]) {
        await tocar(tester, '$n');
        expect(find.text('Livre'), findsNWidgets(n - 3), reason: '$n');
      }
      // Não se pode ter menos carteiras do que os três sentados.
      await tocar(tester, '2');
      expect(find.text('Livre'), findsOneWidget);
    });

    testWidgets('reportar e bloquear um colega', (tester) async {
      final salas = salasTeste();
      await criarSala(tester, salas);

      await tocar(tester, 'Nelson');
      await tocar(tester, 'Reportar nome ou comportamento');
      expect(salas.reportados, ['ne']);
      expect(find.text('Obrigado. Vamos rever.'), findsOneWidget);

      await tocar(tester, 'Mércia');
      expect(find.text('Jogador desta sala'), findsOneWidget);
      await tocar(tester, 'Bloquear jogador');
      expect(find.text('Mércia'), findsNothing);
      expect(find.text('Livre'), findsNWidgets(2));
    });

    testWidgets('«Chamar mais» partilha o código; tocar no quadro copia-o', (
      tester,
    ) async {
      final partilha = PartilhaFalsa();
      await abrir(
        tester,
        Rotas.criarSala,
        extra: comSalas(salasTeste(), partilha: partilha),
      );
      await esperar(tester);
      await tocar(tester, 'Chamar mais');
      expect(partilha.partilhados.single.noWhatsApp, isFalse);
      expect(partilha.partilhados.single.texto, contains('482 915'));

      String? copiado;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (chamada) async {
          if (chamada.method == 'Clipboard.setData') {
            copiado = (chamada.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await tocar(tester, '482 915');
      expect(copiado, codigoPng);
      expect(find.text('Código copiado.'), findsOneWidget);
    });

    testWidgets('cheia: «Chamar mais» desaparece', (tester) async {
      await abrir(
        tester,
        Rotas.sala(codigoPng),
        extra: comSalas(
          salasCom(
            const Sala(
              codigo: codigoPng,
              config: ConfigSala(),
              anfitriao: Jogador.tu,
              jogadores: [Jogador.tu, adelia],
              lugares: 2,
            ),
          ),
        ),
      );
      expect(find.text('Chamar mais'), findsNothing);
      expect(find.text('Livre'), findsNothing);
      expect(find.text('Começar'), findsOneWidget);
    });

    testWidgets('na sala de outra pessoa: espera por ela e não muda nada', (
      tester,
    ) async {
      await abrir(
        tester,
        Rotas.sala(codigoPng),
        extra: comSalas(salasCom(salaDaAdelia())),
      );
      expect(find.text('Sala de Adélia'), findsOneWidget);
      expect(find.text('À espera de Adélia'), findsOneWidget);
      expect(find.text('Começar'), findsNothing);
      expect(find.text('Mudar o jogo'), findsNothing);
      // Tu apareces com o teu nome, não «Tu».
      expect(find.text('Ana'), findsOneWidget);
    });

    testWidgets('quem criou sai: a sala passa ao seguinte, com o nome certo', (
      tester,
    ) async {
      final salas = salasCom(salaDaAdelia());
      await abrir(tester, Rotas.sala(codigoPng), extra: comSalas(salas));
      salas.sairJogador(codigoPng, adelia.id);
      await esperar(tester);
      expect(find.text('Sala de Mário'), findsOneWidget);
      expect(find.text('À espera de Mário'), findsOneWidget);
      expect(find.text('Adélia'), findsNothing);
    });

    testWidgets('uma sala que já fechou', (tester) async {
      await abrir(tester, Rotas.sala('999999'), extra: comSalas(salasTeste()));
      expect(find.text('Esta sala já fechou'), findsOneWidget);
    });

    for (final n in Sala.opcoesLugares) {
      testWidgets('letra a 200 %: sala de $n lugares', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await abrir(
          tester,
          Rotas.sala(codigoPng),
          extra: comSalas(salasCom(salaDaAdelia(lugares: n))),
        );
        expect(find.byType(EcraSala), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('Duelo de bandeiras', () {
    Future<void> escolher(WidgetTester tester, String opcao) async {
      final alvo = find.widgetWithText(OpcaoResposta, opcao);
      await tester.ensureVisible(alvo);
      await tester.tap(alvo);
      await esperar(tester);
    }

    Future<void> responder(WidgetTester tester, String opcao) async {
      await escolher(tester, opcao);
      await tocar(tester, 'Verificar');
      await tocar(tester, 'Continuar');
    }

    /// Uma ronda qualquer: a primeira opção (e, se vier, a primeira da
    /// pergunta de cultura), até à bandeira seguinte.
    Future<void> jogarRonda(WidgetTester tester) async {
      Future<void> primeira() async {
        final alvo = find.byType(OpcaoResposta).first;
        await tester.ensureVisible(alvo);
        await tester.tap(alvo);
        await esperar(tester);
        await tocar(tester, 'Verificar');
        await tocar(tester, 'Continuar');
      }

      await primeira();
      if (find.text('Vale o carimbo').evaluate().isNotEmpty) await primeira();
      if (find.byType(FimDaCultura).evaluate().isNotEmpty) {
        await tocar(
          tester,
          find.text('Próxima bandeira').evaluate().isNotEmpty
              ? 'Próxima bandeira'
              : 'Continuar',
        );
      }
    }

    ProviderContainer containerDe(WidgetTester tester) =>
        ProviderScope.containerOf(tester.element(find.byType(EcraJogoGrupo)));

    testWidgets('bandeira certa → cultura → Carimbado; o carimbo fica', (
      tester,
    ) async {
      await abrir(tester, Rotas.bandeiras, extra: comSalas(salasTeste()));
      expect(find.text('De que país é?'), findsOneWidget);
      expect(
        find.text('Acerta e ganhas a pergunta do carimbo.'),
        findsOneWidget,
      );

      await responder(tester, 'Quénia');
      expect(find.text('Vale o carimbo'), findsOneWidget);
      expect(
        find.text('Em Nairobi dizem-te «Jambo!». O que quer dizer?'),
        findsOneWidget,
      );
      // A cultura não é uma ronda nova.
      expect(find.text('1/8'), findsOneWidget);

      await responder(tester, 'Olá');
      expect(find.text('Carimbado!'), findsOneWidget);
      expect(find.text('«Jambo» é olá, em suaíli.'), findsOneWidget);
      expect(
        find.text('Também se fala no norte de Cabo Delgado.'),
        findsOneWidget,
      );
      final container = containerDe(tester);
      expect(container.read(voltaProvider).value!.temCarimbo('ke'), isTrue);
      await tocar(tester, 'Próxima bandeira');

      // Moçambique: sem «De que país é?», logo a pergunta de cultura. Não
      // dá carimbo (os de cá são das províncias).
      expect(find.text('2/8'), findsOneWidget);
      expect(find.text('De que país é?'), findsNothing);
      expect(
        find.text('O que representa o verde da bandeira?'),
        findsOneWidget,
      );
      await responder(tester, 'A paz');
      expect(find.text('Quase!'), findsOneWidget);
      expect(find.textContaining('O preto representa'), findsOneWidget);
      expect(container.read(voltaProvider).value!.temCarimbo('mz'), isFalse);
      await tocar(tester, 'Próxima bandeira');

      // Brasil: a bandeira certa, a cultura errada. Vê a curiosidade, sem
      // carimbo.
      await responder(tester, 'Brasil');
      await responder(tester, 'Inglês');
      expect(find.text('Quase!'), findsOneWidget);
      expect(
        find.text('Moçambique e o Brasil falam a mesma língua oficial.'),
        findsOneWidget,
      );
      expect(container.read(voltaProvider).value!.temCarimbo('br'), isFalse);
      await tocar(tester, 'Próxima bandeira');

      // Angola não tem pergunta de cultura: segue logo para a bandeira
      // seguinte.
      await responder(tester, 'Angola');
      expect(find.text('5/8'), findsOneWidget);
      expect(find.text('De que país é?'), findsOneWidget);

      // Uma bandeira errada não dá a pergunta de cultura.
      final errada = find.byWidgetPredicate(
        (w) => w is OpcaoResposta && w.texto != 'Zâmbia',
      );
      await tester.tap(errada.first);
      await esperar(tester);
      await tocar(tester, 'Verificar');
      await tocar(tester, 'Continuar');
      expect(find.text('6/8'), findsOneWidget);

      for (var i = 0; i < 3; i++) {
        await jogarRonda(tester);
      }
      expect(find.byType(EcraPodio), findsOneWidget);
      expect(find.text('Duelo de bandeiras, 8 rondas'), findsOneWidget);
    });

    testWidgets('Jogar → 8 rondas → Pódio → de novo', (tester) async {
      await abrir(
        tester,
        Rotas.jogar,
        extra: [
          ...comSalas(salasTeste()),
          repositorioDuelosProvider.overrideWithValue(duelosTeste()),
        ],
      );
      await tocar(tester, 'Duelo de bandeiras');
      await settleImages(tester);
      expect(find.byType(EcraJogoGrupo), findsOneWidget);
      expect(find.text('1/8'), findsOneWidget);
      // Sem relógio, como no PNG.
      expect(find.textContaining(' s'), findsNothing);

      for (var i = 0; i < 8; i++) {
        await jogarRonda(tester);
      }
      expect(find.byType(EcraPodio), findsOneWidget);

      await tocar(tester, 'Jogar de novo');
      await settleImages(tester);
      expect(find.byType(EcraJogoGrupo), findsOneWidget);
      expect(find.text('1/8'), findsOneWidget);
      expect(find.text('De que país é?'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Sair'));
      await esperar(tester);
      expect(find.byType(EcraJogar), findsOneWidget);
    });

    testWidgets('sair a meio da cultura esquece-a', (tester) async {
      await abrir(tester, Rotas.bandeiras, extra: comSalas(salasTeste()));
      await responder(tester, 'Quénia');
      expect(find.text('Vale o carimbo'), findsOneWidget);
      final container = containerDe(tester);
      await tester.tap(find.bySemanticsLabel('Sair'));
      await esperar(tester);
      expect(find.byType(EcraJogar), findsOneWidget);
      expect(container.read(controladorCulturaProvider), isNull);
      // Nem se chegou a pedir o carimbo.
      expect(
        container.read(voltaProvider).value?.temCarimbo('ke'),
        isNot(true),
      );
    });

    testWidgets('o Pódio volta ao Jogar', (tester) async {
      await abrir(tester, Rotas.bandeiras, extra: comSalas(salasTeste()));
      for (var i = 0; i < 8; i++) {
        await jogarRonda(tester);
      }
      await tocar(tester, 'Voltar a Jogar');
      expect(find.byType(EcraJogar), findsOneWidget);
      expect(find.text('Duelo de bandeiras'), findsOneWidget);
    });
  });

  testWidgets('Início: «Criar sala» abre uma sala nova', (tester) async {
    await abrir(tester, Rotas.inicio, extra: comSalas(salasTeste()));
    final cartao = find.bySemanticsLabel(RegExp('Desafia a tua turma'));
    await tester.ensureVisible(cartao);
    await tester.tap(cartao);
    await esperar(tester);
    expect(find.byType(EcraSala), findsOneWidget);
  });

  testWidgets('letra a 200 %: o Pódio', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await abrir(
      tester,
      Rotas.podio,
      extra: [...comSalas(salasTeste()), ...comJogoGrupo(podioPng())],
    );
    expect(find.text('Fim do jogo!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final (nome, cultura) in [
    ('a pergunta de cultura', const CulturaDuelo.pergunta(culturaPng)),
    (
      'o Carimbado',
      const CulturaDuelo.fim((curiosidade: curiosidadePng, ganhou: true)),
    ),
  ]) {
    testWidgets('letra a 200 %: $nome', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await abrir(
        tester,
        Rotas.jogoGrupo,
        extra: [
          ...comSalas(salasTeste()),
          ...comJogoGrupo(duelo4Cultura()),
          ...comCultura(cultura),
        ],
      );
      expect(find.byType(EcraJogoGrupo), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('letra a 200 %: a folha do código', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await abrir(tester, Rotas.jogar, extra: comSalas(salasTeste()));
    await tocar(tester, 'Sala da turma');
    await tocar(tester, 'Entrar com código');
    expect(find.text('Entrar numa sala'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
