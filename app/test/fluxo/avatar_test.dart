import 'package:dondza/app/app.dart';
import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/conta/controlador_conta.dart';
import 'package:dondza/core/conta/perfil.dart';
import 'package:dondza/design/design.dart';
import 'package:dondza/features/jogar/jogar_screen.dart';
import 'package:dondza/features/perfil/avatar_screen.dart';
import 'package:dondza/features/perfil/data/seletor_fotografia.dart';
import 'package:flutter/widgets.dart' show Size;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/dados_jogar.dart';
import '../support/dados_perfil.dart';
import '../support/sessao.dart';

/// «O teu avatar» (`1-o-teu-avatar`): escolher o desenho e a pele,
/// guardar, usar uma fotografia, e o pedido único em Jogar.
void main() {
  setUpAll(loadAppFonts);

  const semCara = Perfil(nome: 'Tomás Cossa', email: 'tomas@gmail.com');

  late SeletorFotografiaFalso fotografia;

  setUp(() => fotografia = SeletorFotografiaFalso());

  Future<void> abrir(
    WidgetTester tester,
    String rota, {
    Perfil perfil = ayrton,
  }) async {
    await pumpDondza(
      tester,
      rota,
      overrides: [
        ...sessao(perfil: perfil),
        ...comJogar(),
        seletorFotografiaProvider.overrideWithValue(fotografia),
      ],
    );
    await settleImages(tester);
  }

  Perfil perfilAtual(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(DondzaApp)))
          .read(contaProvider)
          .perfil!;

  Future<void> tocar(WidgetTester tester, Finder alvo) async {
    await tester.ensureVisible(alvo.last);
    await tester.pump();
    await tester.tap(alvo.last);
    await esperar(tester);
  }

  testWidgets('escolhe o desenho e a pele, e guarda', (tester) async {
    final semantica = tester.ensureSemantics();
    await abrir(tester, Rotas.avatar, perfil: semCara);
    expect(find.text('O teu avatar'), findsOneWidget);
    expect(find.text('Fundo'), findsNothing);
    await tocar(tester, find.bySemanticsLabel('Tranças'));
    await tocar(tester, find.bySemanticsLabel('Pele castanho-claro'));
    // Antes de «Guardar» nada fica gravado.
    expect(perfilAtual(tester).avatar, isNull);
    await tocar(tester, find.widgetWithText(Botao, 'Guardar'));

    final perfil = perfilAtual(tester);
    expect(perfil.avatar, const EscolhaAvatar(avatar: 'trancas', pele: 3));
    // Um avatar tira a foto de exemplo e a fotografia.
    expect(perfil.foto, isNull);
    expect(perfil.fotografia, isNull);
    expect(find.byType(EcraAvatar), findsNothing);
    semantica.dispose();
  });

  testWidgets('antes de tocar numa pele, cada avatar traz a sua', (
    tester,
  ) async {
    final semantica = tester.ensureSemantics();
    await abrir(tester, Rotas.avatar, perfil: semCara);
    await tocar(tester, find.bySemanticsLabel('Tranças'));
    await tocar(tester, find.bySemanticsLabel('Cabelo curto'));
    await tocar(tester, find.widgetWithText(Botao, 'Guardar'));
    // «Cabelo curto» traz a pele 1.
    expect(
      perfilAtual(tester).avatar,
      const EscolhaAvatar(avatar: 'curto', pele: 1),
    );
    semantica.dispose();
  });

  testWidgets('depois de tocar numa pele, ela fica nos outros avatares', (
    tester,
  ) async {
    final semantica = tester.ensureSemantics();
    await abrir(tester, Rotas.avatar, perfil: semCara);
    await tocar(tester, find.bySemanticsLabel('Pele dourada'));
    await tocar(tester, find.bySemanticsLabel('Tranças'));
    await tocar(tester, find.widgetWithText(Botao, 'Guardar'));
    expect(
      perfilAtual(tester).avatar,
      const EscolhaAvatar(avatar: 'trancas', pele: 6),
    );
    semantica.dispose();
  });

  testWidgets('conta antiga: o fundo guardado fica até mudar de avatar', (
    tester,
  ) async {
    final semantica = tester.ensureSemantics();
    const antiga = Perfil(
      nome: 'Tomás Cossa',
      email: 'tomas@gmail.com',
      avatar: EscolhaAvatar(avatar: 'curto', pele: 1, fundo: 4),
    );
    await abrir(tester, Rotas.avatar, perfil: antiga);
    await tocar(tester, find.bySemanticsLabel('Pele clara'));
    await tocar(tester, find.widgetWithText(Botao, 'Guardar'));
    expect(
      perfilAtual(tester).avatar,
      const EscolhaAvatar(avatar: 'curto', pele: 4, fundo: 4),
    );
    semantica.dispose();
  });

  testWidgets('«Usar uma fotografia» guarda a fotografia escolhida', (
    tester,
  ) async {
    fotografia.caminho = '/dados/perfil-1.jpg';
    await abrir(tester, Rotas.avatar);
    await tester.tap(find.text('Usar uma fotografia'));
    await esperar(tester);
    expect(fotografia.aberturas, 1);
    expect(perfilAtual(tester).fotografia, '/dados/perfil-1.jpg');
  });

  group('em Jogar, a primeira vez', () {
    testWidgets('sem avatar nem fotografia, pede-o uma vez, com «Agora não»', (
      tester,
    ) async {
      await abrir(tester, Rotas.jogar, perfil: semCara);
      expect(find.byType(EcraAvatar), findsOneWidget);
      await tocar(tester, find.text('Agora não'));
      await settleImages(tester);
      expect(find.byType(EcraAvatar), findsNothing);
      expect(find.byType(EcraJogar), findsOneWidget);
      expect(perfilAtual(tester).avatar, isNull);
    });

    testWidgets('quem já tem cara não é interrompido', (tester) async {
      await abrir(tester, Rotas.jogar);
      expect(find.byType(EcraAvatar), findsNothing);
      expect(find.byType(EcraJogar), findsOneWidget);
    });
  });

  testWidgets('letra a 200 % num telemóvel estreito', (tester) async {
    tester.view.physicalSize = const Size(360, 640) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await abrir(tester, Rotas.avatar);
    expect(tester.takeException(), isNull);
  });
}
