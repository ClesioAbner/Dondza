import 'package:dondza/app/app.dart';
import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/partilha.dart';
import 'package:dondza/core/versao_app.dart';
import 'package:dondza/features/estudo/antes_de_enviar_screen.dart';
import 'package:dondza/features/estudo/data/repositorio_estudo.dart';
import 'package:dondza/features/jogar/data/repositorio_amigos.dart';
import 'package:dondza/features/jogar/domain/bloqueada.dart';
import 'package:dondza/features/jogar/domain/jogador.dart';
import 'package:dondza/features/legal/documento_legal_screen.dart';
import 'package:dondza/features/perfil/apagar_conta_screen.dart';
import 'package:dondza/features/perfil/bloqueadas_screen.dart';
import 'package:flutter/widgets.dart' show Scrollable;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/dados_perfil.dart';
import '../support/sessao.dart';

/// Privacidade e termos (`1-privacidade-e-termos`): os quatro textos, a
/// IA dos documentos, as pessoas bloqueadas, a cópia dos dados, apagar a
/// conta e os créditos, com a versão da app em baixo.
void main() {
  setUpAll(loadAppFonts);

  late PartilhaFalsa partilha;
  late RepositorioAmigosFalso amigos;

  const celia = Jogador(id: 'ce', nome: 'Célia', iniciais: 'CE');

  setUp(() {
    partilha = PartilhaFalsa();
    amigos = RepositorioAmigosFalso(
      bloqueadas: [Bloqueada(celia, desde: DateTime(2026, 12, 10))],
    );
  });

  Future<void> abrir(
    WidgetTester tester, [
    String rota = Rotas.privacidade,
    String? versao = '1.0.0',
  ]) async {
    await pumpDondza(
      tester,
      rota,
      overrides: [
        ...sessao(perfil: ayrton),
        partilhaProvider.overrideWithValue(partilha),
        repositorioAmigosProvider.overrideWithValue(amigos),
        versaoAppProvider.overrideWith((_) async => versao),
      ],
    );
    await settleImages(tester);
  }

  ProviderContainer contentor(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(DondzaApp)));

  Future<void> tocar(WidgetTester tester, Finder alvo) async {
    await tester.ensureVisible(alvo.last);
    await tester.pump();
    await tester.tap(alvo.last);
    await esperar(tester);
  }

  Future<void> tocarTexto(WidgetTester tester, String texto) =>
      tocar(tester, find.text(texto));

  testWidgets('quatro cartões, os teus dados e a versão verdadeira', (
    tester,
  ) async {
    await abrir(tester);
    for (final texto in [
      'Privacidade e termos',
      'Política de privacidade',
      'Termos de uso',
      'Jogar com os outros',
      'Para o encarregado',
      'Os teus dados',
      'Ler documentos com IA',
      'Podes desligar quando quiseres',
      'Pessoas bloqueadas',
      'Pedir uma cópia dos meus dados',
      'Apagar a conta',
      'Khanimambo',
      'A quem ajudou',
      'Créditos',
      'Fotografias e licenças',
      'Versão 1.0.0',
    ]) {
      expect(find.text(texto), findsOneWidget, reason: texto);
    }
    // As escolhas antigas (quem desafia, aparecer na liga) saíram.
    expect(find.text('Quem te pode desafiar'), findsNothing);
  });

  testWidgets('sem saber a versão, não inventa uma', (tester) async {
    await abrir(tester, Rotas.privacidade, null);
    expect(find.textContaining('Versão'), findsNothing);
  });

  testWidgets('cada cartão abre o seu texto', (tester) async {
    await abrir(tester);
    await tocarTexto(tester, 'Jogar com os outros');
    await settleImages(tester);
    expect(find.byType(EcraDocumentoLegal), findsOneWidget);
  });

  testWidgets('«Ler documentos com IA»: ligar pede primeiro, desligar apaga', (
    tester,
  ) async {
    // O interruptor toca-se pelo nome que o leitor de ecrã diz.
    final semantica = tester.ensureSemantics();
    await abrir(tester);
    RepositorioEstudo estudo() =>
        contentor(tester).read(repositorioEstudoProvider);
    final interruptor = find.bySemanticsLabel(
      RegExp(r'^Ler documentos com IA, (Ligado|Desligado)$'),
    );
    expect(estudo().consentiu, isFalse);

    await tocar(tester, interruptor);
    await settleImages(tester);
    expect(find.byType(EcraAntesDeEnviar), findsOneWidget);
    await tocarTexto(tester, 'Concordo, continuar');
    await settleImages(tester);
    expect(estudo().consentiu, isTrue);
    expect(find.bySemanticsLabel('Ler documentos com IA, Ligado'), findsOne);

    await tocar(tester, interruptor);
    expect(estudo().consentiu, isFalse);
    expect(find.bySemanticsLabel('Ler documentos com IA, Desligado'), findsOne);
    semantica.dispose();
  });

  testWidgets('«Pessoas bloqueadas»: «Desbloquear» e a lista vazia', (
    tester,
  ) async {
    final semantica = tester.ensureSemantics();
    await abrir(tester);
    await tocarTexto(tester, 'Pessoas bloqueadas');
    await settleImages(tester);
    expect(find.byType(EcraBloqueadas), findsOneWidget);
    expect(find.text('Célia'), findsOneWidget);

    expect(find.bySemanticsLabel('Desbloquear Célia'), findsOneWidget);
    await tocar(tester, find.text('Desbloquear'));
    expect(find.text('Desbloqueaste Célia.'), findsOneWidget);
    await settleImages(tester);
    expect(find.text(EcraBloqueadas.vazio), findsOneWidget);
    expect(amigos.bloqueados, isEmpty);
    semantica.dispose();
  });

  testWidgets('bloquear alguém põe-no na lista, o último primeiro', (
    tester,
  ) async {
    await amigos.bloquear(
      const Jogador(id: 'ne', nome: 'Nelson', iniciais: 'NE'),
    );
    expect(
      [for (final b in await amigos.bloqueadas()) b.pessoa.id],
      ['ne', 'ce'],
    );
  });

  testWidgets('«Pedir uma cópia dos meus dados» → «Os teus dados» → pedir', (
    tester,
  ) async {
    await abrir(tester);
    await tocarTexto(tester, 'Pedir uma cópia dos meus dados');
    await settleImages(tester);
    expect(find.text('Leva tudo contigo'), findsOneWidget);
    await tocarTexto(tester, 'Pedir a cópia');
    expect(find.text('Já pediste a cópia'), findsOneWidget);
  });

  testWidgets('«Apagar a conta» e «Créditos»', (tester) async {
    await abrir(tester);
    await tocarTexto(tester, 'Apagar a conta');
    await settleImages(tester);
    expect(find.byType(EcraApagarConta), findsOneWidget);
    await tocarTexto(tester, 'Ficar com a conta');
    await settleImages(tester);

    await tocarTexto(tester, 'Créditos');
    await settleImages(tester);
    expect(find.byType(EcraDocumentoLegal), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Créditos das fotografias'),
      400,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Créditos das fotografias'), findsOneWidget);
  });

  group('letra a 200 %', () {
    for (final rota in [
      Rotas.privacidade,
      Rotas.bloqueadas,
      Rotas.apagarConta,
    ]) {
      testWidgets(rota, (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await abrir(tester, rota);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
