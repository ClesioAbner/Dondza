import 'package:dondza/app/rotas.dart';
import 'package:dondza/features/jogar/batalhas_screen.dart';
import 'package:dondza/features/jogar/data/repositorio_duelos.dart';
import 'package:dondza/features/jogar/jogar_screen.dart';
import 'package:dondza/features/salas/criar_sala_screen.dart';
import 'package:dondza/features/salas/data/partilha.dart';
import 'package:dondza/features/salas/domain/sala.dart';
import 'package:dondza/features/salas/jogo_grupo_screen.dart';
import 'package:dondza/features/salas/podio_screen.dart';
import 'package:dondza/features/salas/sala_screen.dart';
import 'package:flutter/widgets.dart' show EditableText;
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/dados_jogar.dart';
import '../support/dados_salas.dart';
import '../support/sessao.dart';

/// As salas com amigos (fluxo 4): CriarSala → Sala → jogo → Podio;
/// Codigo_Sala; Jogador; e o Duelo de bandeiras (Duelo4).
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

  testWidgets('Jogar → Criar sala → Sala → 5 perguntas → Pódio → de novo', (
    tester,
  ) async {
    await abrir(tester, Rotas.jogar, extra: comSalas(salasTeste()));
    await tocar(tester, 'Criar sala');
    expect(find.byType(EcraCriarSala), findsOneWidget);

    await tocar(tester, 'Matemática');
    await tocar(tester, '5');
    await tocar(tester, '10 s');
    await tocar(tester, 'Criar sala');
    expect(find.byType(EcraSala), findsOneWidget);
    expect(find.text('482 915'), findsOneWidget);
    expect(find.text('3 de 4 jogadores'), findsOneWidget);

    await tocar(tester, 'Começar jogo');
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
    expect(find.text('Matemática · 5 perguntas'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('1.º Tu, 5 certas')), findsOneWidget);

    await tocar(tester, 'Jogar de novo');
    expect(find.byType(EcraSala), findsOneWidget);
    expect(find.text('Começar jogo'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Voltar').first);
    await esperar(tester);
    expect(find.byType(EcraCriarSala), findsOneWidget);
  });

  testWidgets('o tempo acaba: «O tempo acabou» e conta como errada', (
    tester,
  ) async {
    final salas = salasTeste();
    await abrir(tester, Rotas.criarSala, extra: comSalas(salas));
    await tocar(tester, '10 s');
    await tocar(tester, 'Criar sala');
    await tocar(tester, 'Começar jogo');
    await tester.pump(const Duration(seconds: 10));
    await esperar(tester);
    expect(find.textContaining('O tempo acabou.'), findsOneWidget);
    expect(find.bySemanticsLabel('Tu: 0 pontos'), findsOneWidget);
  });

  testWidgets('× a meio do jogo volta a Jogar e não conta', (tester) async {
    await abrir(tester, Rotas.criarSala, extra: comSalas(salasTeste()));
    await tocar(tester, 'Criar sala');
    await tocar(tester, 'Começar jogo');
    await tester.tap(find.bySemanticsLabel('Sair'));
    await esperar(tester);
    expect(find.byType(EcraJogoGrupo), findsNothing);
  });

  group('Codigo_Sala', () {
    testWidgets('um código sem sala diz o erro', (tester) async {
      await abrir(tester, Rotas.criarSala, extra: comSalas(salasTeste()));
      await tocar(tester, 'Entrar com código');
      await tester.enterText(find.byType(EditableText), '111111');
      await esperar(tester);
      expect(find.text('111 111'), findsOneWidget);
      await tocar(tester, 'Entrar');
      expect(find.text('Não há nenhuma sala com este código.'), findsOneWidget);
    });

    testWidgets('a sala da Adélia: esperar e jogar', (tester) async {
      await abrir(
        tester,
        Rotas.criarSala,
        extra: comSalas(salasTeste(abertas: true)),
      );
      await tocar(tester, 'Entrar com código');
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
    testWidgets('reportar e bloquear um colega', (tester) async {
      final salas = salasTeste();
      await salas.criar(const ConfigSala());
      await abrir(tester, Rotas.sala(codigoPng), extra: comSalas(salas));

      await tocar(tester, 'Adélia');
      await tocar(tester, 'Reportar nome ou comportamento');
      expect(salas.reportados, ['ad']);
      expect(find.text('Obrigado. Vamos rever.'), findsOneWidget);

      await tocar(tester, 'Mário');
      expect(find.text('Jogador desta sala'), findsOneWidget);
      await tocar(tester, 'Bloquear jogador');
      expect(find.text('2 de 4 jogadores'), findsOneWidget);
      expect(find.text('Mário'), findsNothing);
    });

    testWidgets('partilhar o código e convidar', (tester) async {
      final salas = salasTeste();
      final partilha = PartilhaFalsa();
      await salas.criar(const ConfigSala());
      await abrir(
        tester,
        Rotas.sala(codigoPng),
        extra: comSalas(salas, partilha: partilha),
      );
      await tocar(tester, 'Partilhar no WhatsApp');
      await tocar(tester, 'Convidar');
      expect(partilha.partilhados.map((p) => p.noWhatsApp), [true, false]);
      expect(partilha.partilhados.first.texto, contains('482 915'));
    });

    testWidgets('uma sala que já fechou', (tester) async {
      await abrir(tester, Rotas.sala('999999'), extra: comSalas(salasTeste()));
      expect(find.text('Esta sala já fechou'), findsOneWidget);
    });
  });

  group('Duelo de bandeiras', () {
    testWidgets('Batalhas → 8 rondas → Pódio → de novo', (tester) async {
      await abrir(
        tester,
        Rotas.batalhas,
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
        await tester.tap(find.bySemanticsLabel('Argentina'));
        await esperar(tester);
        await tocar(tester, 'Verificar');
        await tocar(tester, 'Continuar');
      }
      expect(find.byType(EcraPodio), findsOneWidget);
      expect(find.text('Duelo de bandeiras · 8 rondas'), findsOneWidget);

      await tocar(tester, 'Jogar de novo');
      await settleImages(tester);
      expect(find.byType(EcraJogoGrupo), findsOneWidget);
      expect(find.text('1/8'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Sair'));
      await esperar(tester);
      expect(find.byType(EcraBatalhas), findsOneWidget);
    });

    testWidgets('o Pódio leva a vitória à lista «Hoje»', (tester) async {
      await abrir(tester, Rotas.bandeiras, extra: comSalas(salasTeste()));
      for (var i = 0; i < 8; i++) {
        await tester.tap(find.bySemanticsLabel('Argentina'));
        await esperar(tester);
        await tocar(tester, 'Verificar');
        await tocar(tester, 'Continuar');
      }
      await tocar(tester, 'Voltar a Jogar');
      expect(find.byType(EcraJogar), findsOneWidget);
      expect(find.text('Duelo de bandeiras'), findsOneWidget);
      expect(find.text('1.º lugar'), findsOneWidget);
    });
  });

  testWidgets('Início: «Criar sala» abre o CriarSala', (tester) async {
    await abrir(tester, Rotas.inicio, extra: comSalas(salasTeste()));
    final cartao = find.bySemanticsLabel(RegExp('Desafia a tua turma'));
    await tester.ensureVisible(cartao);
    await tester.tap(cartao);
    await esperar(tester);
    expect(find.byType(EcraCriarSala), findsOneWidget);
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

  testWidgets('letra a 200 %: a folha do código', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await abrir(tester, Rotas.criarSala, extra: comSalas(salasTeste()));
    await tocar(tester, 'Entrar com código');
    expect(find.text('Entrar numa sala'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
