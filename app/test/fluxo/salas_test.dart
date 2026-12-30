import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/partilha.dart';
import 'package:dondza/design/design.dart';
import 'package:dondza/features/bandeiras/widgets/corpo_bandeira.dart';
import 'package:dondza/features/jogar/data/repositorio_duelos.dart';
import 'package:dondza/features/jogar/domain/duelo.dart';
import 'package:dondza/features/jogar/jogar_screen.dart';
import 'package:dondza/features/mundo/controlador_mundo.dart';
import 'package:dondza/features/salas/classificacao_screen.dart';
import 'package:dondza/features/salas/controlador_cultura.dart';
import 'package:dondza/features/salas/criar_sala_screen.dart';
import 'package:dondza/features/salas/data/repositorio_salas.dart';
import 'package:dondza/features/salas/domain/sala.dart';
import 'package:dondza/features/salas/entrar_sala_screen.dart';
import 'package:dondza/features/salas/jogo_grupo_screen.dart';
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

/// A sala (`6-sala-de-…`): Criar uma sala → sala → jogo → classificação;
/// Entrar numa sala; as opções de um colega; e o Duelo de bandeiras a
/// quatro (fase 2).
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

  /// Toca numa resposta (vai logo) e espera os 1,5 s da certa à vista.
  Future<void> responder(WidgetTester tester, String opcao) async {
    await tocar(tester, opcao);
    await tester.pump(RegrasDuelo.mostrarCerta);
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

  testWidgets(
    'Jogar → Criar uma sala → sala → 10 perguntas → classificação → de novo',
    (tester) async {
      await abrir(tester, Rotas.jogar, extra: comSalas(salasTeste()));
      await tocar(tester, 'Criar uma sala');
      await esperar(tester);
      // A sala abre logo, com o código e o jogo por omissão.
      expect(find.byType(EcraSala), findsOneWidget);
      expect(find.text('Sala de Ana'), findsOneWidget);
      expect(find.text('482 915'), findsOneWidget);
      expect(find.text('10 perguntas misturadas'), findsOneWidget);
      expect(find.text('Criou a sala'), findsOneWidget);
      expect(find.text('Nelson'), findsOneWidget);
      expect(find.text('Mércia'), findsOneWidget);
      expect(find.text('3 de 4'), findsOneWidget);
      expect(find.text('Falta 1 pessoa'), findsOneWidget);

      await tocar(tester, 'Começar');
      expect(find.byType(EcraJogoGrupo), findsOneWidget);
      expect(find.text('Pergunta 1 de 10'), findsOneWidget);
      expect(find.text('Tu, 1.º'), findsOneWidget);
      expect(find.text('Verificar'), findsNothing);

      for (var i = 0; i < 10; i++) {
        await responder(tester, 'x = 4');
      }
      expect(find.byType(EcraClassificacao), findsOneWidget);
      expect(find.text('Sala de Ana'), findsOneWidget);
      expect(find.text('Ganhaste!'), findsOneWidget);
      expect(find.bySemanticsLabel('1.º, Tu, 10 certas'), findsOneWidget);

      await tocar(tester, 'Jogar outra vez');
      expect(find.byType(EcraSala), findsOneWidget);
      expect(find.text('Começar'), findsOneWidget);

      // A criação não fica para trás: voltar leva ao Jogar.
      await tester.tap(find.bySemanticsLabel('Sair da sala').first);
      await esperar(tester);
      expect(find.byType(EcraCriarSala), findsNothing);
    },
  );

  testWidgets('«Mudar»: «O que vão jogar?» → Bandeiras', (tester) async {
    await criarSala(tester, salasTeste());
    await tocar(tester, 'Mudar');
    expect(find.text('O que vão jogar?'), findsOneWidget);
    await tocar(tester, 'Bandeiras');
    await tocar(tester, 'Guardar');
    expect(find.text('10 bandeiras'), findsOneWidget);
    await tocar(tester, 'Começar');
    await settleImages(tester);
    // As 10 do jogo das Bandeiras, com as perguntas dele.
    expect(find.text('Bandeira 1 de 10'), findsOneWidget);
    expect(find.byType(CorpoBandeira), findsOneWidget);
  });

  testWidgets('o tempo acaba: «O tempo acabou.» e conta como errada', (
    tester,
  ) async {
    await criarSala(tester, salasTeste());
    await tocar(tester, 'Começar');
    await tester.pump(const Duration(seconds: 15));
    await esperar(tester);
    expect(find.text('O tempo acabou.'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Tu, 1.º, 0 certas')), findsOneWidget);
  });

  testWidgets('voltar a meio do jogo pergunta; «Sair» volta a Jogar', (
    tester,
  ) async {
    await criarSala(tester, salasTeste());
    await tocar(tester, 'Começar');
    await tester.binding.handlePopRoute();
    await esperar(tester);
    expect(find.text('Queres sair do jogo?'), findsOneWidget);
    await tocar(tester, 'Continuar a jogar');
    expect(find.byType(EcraJogoGrupo), findsOneWidget);
    await tester.binding.handlePopRoute();
    await esperar(tester);
    await tocar(tester, 'Sair');
    expect(find.byType(EcraJogoGrupo), findsNothing);
  });

  group('Entrar numa sala', () {
    Future<void> abrirCodigo(
      WidgetTester tester,
      RepositorioSalas salas,
    ) async {
      await abrir(tester, Rotas.jogar, extra: comSalas(salas));
      await tocar(tester, 'Entrar numa sala');
      expect(find.byType(EcraEntrarSala), findsOneWidget);
    }

    testWidgets('um código sem sala diz o erro', (tester) async {
      await abrirCodigo(tester, salasTeste());
      await tester.enterText(find.byType(EditableText), '111111');
      await esperar(tester);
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
      await esperar(tester);
      expect(find.text('Esta sala já está cheia.'), findsOneWidget);
    });

    testWidgets('a sala da Adélia: entra ao 6.º algarismo e joga', (
      tester,
    ) async {
      await abrirCodigo(tester, salasTeste(abertas: true));
      // Sem os 6 algarismos, não entra.
      await tester.enterText(find.byType(EditableText), '4829');
      await esperar(tester);
      expect(find.byType(EcraEntrarSala), findsOneWidget);

      await tester.enterText(find.byType(EditableText), codigoPng);
      // Quem criou a sala começa: o jogo abre sozinho.
      await esperar(tester);
      await esperar(tester);
      expect(find.byType(EcraJogoGrupo), findsOneWidget);
      expect(find.text('Pergunta 1 de 10'), findsOneWidget);
    });
  });

  group('Sala', () {
    testWidgets('«Quantos jogam?»: 2, 4, 6, 8 e 10 lugares', (tester) async {
      await criarSala(tester, salasTeste());
      // Três na sala: 4 lugares deixam 1 por ocupar.
      expect(find.text('Falta 1 pessoa'), findsOneWidget);
      for (final n in [6, 8, 10, 4]) {
        await tocar(tester, '$n');
        expect(find.text('3 de $n'), findsOneWidget, reason: '$n');
      }
      expect(find.text('Falta 1 pessoa'), findsOneWidget);
      // Não se pode ter menos lugares do que os três na sala.
      await tocar(tester, '2');
      expect(find.text('3 de 4'), findsOneWidget);
    });

    testWidgets('denunciar e bloquear um colega', (tester) async {
      final salas = salasTeste();
      await criarSala(tester, salas);

      await tocar(tester, 'Nelson');
      // Ainda não são amigos: só «Bloquear» e «Denunciar».
      expect(find.text('Desafiar'), findsNothing);
      await tocar(tester, 'Denunciar nome ou fotografia');
      expect(salas.reportados, ['ne']);
      expect(find.text('Obrigado. Vamos ver.'), findsOneWidget);

      await tocar(tester, 'Mércia');
      await tocar(tester, 'Bloquear');
      expect(find.text('Mércia'), findsNothing);
      expect(find.text('Faltam 2 pessoas'), findsOneWidget);
    });

    testWidgets('«Convidar» partilha o código; tocar no código copia-o', (
      tester,
    ) async {
      final partilha = PartilhaFalsa();
      await abrir(
        tester,
        Rotas.criarSala,
        extra: comSalas(salasTeste(), partilha: partilha),
      );
      await esperar(tester);
      await tocar(tester, 'Convidar');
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
      expect(find.text('Código copiado'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Copiar o código'));
      await esperar(tester);
      expect(copiado, codigoPng);
    });

    testWidgets('cheia: «Convidar» e «Falta» desaparecem', (tester) async {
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
      expect(find.text('Convidar'), findsNothing);
      expect(find.textContaining('Falta'), findsNothing);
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
      expect(find.text('À espera que Adélia comece'), findsOneWidget);
      expect(find.text('Começar'), findsNothing);
      expect(find.text('Mudar'), findsNothing);
      expect(find.text('Quantos jogam?'), findsNothing);
      // Tu apareces com o teu nome e «Tu» à direita.
      expect(find.text('Ana'), findsOneWidget);
      expect(find.text('Tu'), findsOneWidget);
    });

    testWidgets('quem criou sai: a sala passa ao seguinte, com o nome certo', (
      tester,
    ) async {
      final salas = salasCom(salaDaAdelia());
      await abrir(tester, Rotas.sala(codigoPng), extra: comSalas(salas));
      salas.sairJogador(codigoPng, adelia.id);
      await esperar(tester);
      expect(find.text('Sala de Mário'), findsOneWidget);
      expect(find.text('À espera que Mário comece'), findsOneWidget);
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

  group('Classificação', () {
    testWidgets('por certas; tocar numa pessoa abre as opções dela', (
      tester,
    ) async {
      await abrir(
        tester,
        Rotas.classificacao,
        extra: [
          ...comSalas(salasCom(salaDeAyrton)),
          ...comJogoGrupo(classificacaoPng()),
        ],
      );
      expect(find.text('Sala de Ayrton'), findsOneWidget);
      expect(find.text('Mércia ganhou'), findsOneWidget);
      expect(find.bySemanticsLabel('1.º, Mércia, 9 certas'), findsOneWidget);
      expect(find.bySemanticsLabel('2.º, Tu, 8 certas'), findsOneWidget);
      await tocar(tester, 'Nelson');
      // Quem jogou na mesma sala fica amigo.
      expect(find.text('Desafiar'), findsOneWidget);
      expect(find.text('Tirar dos amigos'), findsOneWidget);
    });

    testWidgets('quem empata fica com o mesmo número', (tester) async {
      await abrir(
        tester,
        Rotas.classificacao,
        extra: [
          ...comSalas(salasCom(salaDeAyrton)),
          ...comJogoGrupo(classificacaoPng(empate: true)),
        ],
      );
      expect(find.text('Empate!'), findsOneWidget);
      expect(find.bySemanticsLabel('1.º, Mércia, 9 certas'), findsOneWidget);
      expect(find.bySemanticsLabel('1.º, Tu, 9 certas'), findsOneWidget);
    });

    testWidgets('«Sair da sala» pergunta primeiro', (tester) async {
      final salas = salasCom(salaDeAyrton);
      await abrir(
        tester,
        Rotas.classificacao,
        extra: [...comSalas(salas), ...comJogoGrupo(classificacaoPng())],
      );
      await tocar(tester, 'Sair da sala');
      expect(find.text('Queres sair da sala?'), findsOneWidget);
      await tocar(tester, 'Ficar na sala');
      expect(find.byType(EcraClassificacao), findsOneWidget);
      await tocar(tester, 'Sair da sala');
      await tocar(tester, 'Sair');
      expect(find.byType(EcraJogar), findsOneWidget);
    });

    testWidgets('letra a 200 %: a classificação', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await abrir(
        tester,
        Rotas.classificacao,
        extra: [
          ...comSalas(salasCom(salaDeAyrton)),
          ...comJogoGrupo(classificacaoPng()),
        ],
      );
      expect(find.text('Mércia ganhou'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Duelo de bandeiras', () {
    Future<void> escolher(WidgetTester tester, String opcao) async {
      final alvo = find.widgetWithText(OpcaoResposta, opcao);
      await tester.ensureVisible(alvo);
      await tester.tap(alvo);
      await esperar(tester);
    }

    /// Uma bandeira: tocar responde logo, e segue ao fim de 1,5 s.
    Future<void> bandeira(WidgetTester tester, String opcao) async {
      await escolher(tester, opcao);
      await tester.pump(RegrasDuelo.mostrarCerta);
      await esperar(tester);
    }

    /// A pergunta de cultura: escolher → Verificar → Continuar.
    Future<void> cultura(WidgetTester tester, String opcao) async {
      await escolher(tester, opcao);
      await tocar(tester, 'Verificar');
      await tocar(tester, 'Continuar');
    }

    Future<void> sair(WidgetTester tester) async {
      await tester.binding.handlePopRoute();
      await esperar(tester);
      await tocar(tester, 'Sair');
    }

    /// Uma ronda qualquer: a primeira opção (e, se vier, a primeira da
    /// pergunta de cultura), até à bandeira seguinte.
    Future<void> jogarRonda(WidgetTester tester) async {
      Future<void> primeira() async {
        final alvo = find.byType(OpcaoResposta).first;
        await tester.ensureVisible(alvo);
        await tester.tap(alvo);
        await esperar(tester);
      }

      await primeira();
      await tester.pump(RegrasDuelo.mostrarCerta);
      await esperar(tester);
      if (find.text('Vale o carimbo').evaluate().isNotEmpty) {
        await primeira();
        await tocar(tester, 'Verificar');
        await tocar(tester, 'Continuar');
      }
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
      await abrir(tester, Rotas.dueloBandeiras, extra: comSalas(salasTeste()));
      expect(find.text('De que país é?'), findsOneWidget);
      expect(
        find.text('Acerta e ganhas a pergunta do carimbo.'),
        findsOneWidget,
      );

      await bandeira(tester, 'Quénia');
      expect(find.text('Vale o carimbo'), findsOneWidget);
      expect(
        find.text('Em Nairobi dizem-te «Jambo!». O que quer dizer?'),
        findsOneWidget,
      );
      // A cultura não é uma ronda nova.
      expect(find.text('Bandeira 1 de 8'), findsOneWidget);

      await cultura(tester, 'Olá');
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
      expect(find.text('Bandeira 2 de 8'), findsOneWidget);
      expect(find.text('De que país é?'), findsNothing);
      expect(
        find.text('O que representa o verde da bandeira?'),
        findsOneWidget,
      );
      await bandeira(tester, 'A paz');
      expect(find.text('Quase!'), findsOneWidget);
      expect(find.textContaining('O preto representa'), findsOneWidget);
      expect(container.read(voltaProvider).value!.temCarimbo('mz'), isFalse);
      await tocar(tester, 'Próxima bandeira');

      // Brasil: a bandeira certa, a cultura errada. Vê a curiosidade, sem
      // carimbo.
      await bandeira(tester, 'Brasil');
      await cultura(tester, 'Inglês');
      expect(find.text('Quase!'), findsOneWidget);
      expect(
        find.text('Moçambique e o Brasil falam a mesma língua oficial.'),
        findsOneWidget,
      );
      expect(container.read(voltaProvider).value!.temCarimbo('br'), isFalse);
      await tocar(tester, 'Próxima bandeira');

      // Angola não tem pergunta de cultura: segue logo para a bandeira
      // seguinte.
      await bandeira(tester, 'Angola');
      expect(find.text('Bandeira 5 de 8'), findsOneWidget);
      expect(find.text('De que país é?'), findsOneWidget);

      // Uma bandeira errada não dá a pergunta de cultura.
      final errada = find.byWidgetPredicate(
        (w) => w is OpcaoResposta && w.texto != 'Zâmbia',
      );
      await tester.tap(errada.first);
      await tester.pump(RegrasDuelo.mostrarCerta);
      await esperar(tester);
      expect(find.text('Bandeira 6 de 8'), findsOneWidget);

      for (var i = 0; i < 3; i++) {
        await jogarRonda(tester);
      }
      expect(find.byType(EcraClassificacao), findsOneWidget);
      expect(find.text('Duelo de bandeiras'), findsOneWidget);
    });

    testWidgets('8 rondas → classificação → de novo', (tester) async {
      await abrir(
        tester,
        Rotas.dueloBandeiras,
        extra: [
          ...comSalas(salasTeste()),
          repositorioDuelosProvider.overrideWithValue(duelosTeste()),
        ],
      );
      expect(find.byType(EcraJogoGrupo), findsOneWidget);
      expect(find.text('Bandeira 1 de 8'), findsOneWidget);
      // Sem relógio.
      expect(find.bySemanticsLabel(RegExp('segundos')), findsNothing);

      for (var i = 0; i < 8; i++) {
        await jogarRonda(tester);
      }
      expect(find.byType(EcraClassificacao), findsOneWidget);

      await tocar(tester, 'Jogar outra vez');
      await settleImages(tester);
      expect(find.byType(EcraJogoGrupo), findsOneWidget);
      expect(find.text('Bandeira 1 de 8'), findsOneWidget);
      expect(find.text('De que país é?'), findsOneWidget);
      await sair(tester);
      expect(find.byType(EcraJogoGrupo), findsNothing);
    });

    testWidgets('sair a meio da cultura esquece-a', (tester) async {
      await abrir(tester, Rotas.dueloBandeiras, extra: comSalas(salasTeste()));
      await bandeira(tester, 'Quénia');
      expect(find.text('Vale o carimbo'), findsOneWidget);
      final container = containerDe(tester);
      await sair(tester);
      expect(find.byType(EcraJogoGrupo), findsNothing);
      expect(container.read(controladorCulturaProvider), isNull);
      // Nem se chegou a pedir o carimbo.
      expect(
        container.read(voltaProvider).value?.temCarimbo('ke'),
        isNot(true),
      );
    });

    testWidgets('a classificação volta ao Jogar', (tester) async {
      await abrir(tester, Rotas.dueloBandeiras, extra: comSalas(salasTeste()));
      for (var i = 0; i < 8; i++) {
        await jogarRonda(tester);
      }
      await tocar(tester, 'Voltar a Jogar');
      expect(find.byType(EcraJogar), findsOneWidget);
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
}
