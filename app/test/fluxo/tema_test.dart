import 'package:dondza/app/app.dart';
import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/definicoes/definicoes.dart';
import 'package:dondza/core/definicoes/repositorio_definicoes.dart';
import 'package:dondza/design/design.dart';
import 'package:dondza/features/perfil/definicoes_screen.dart';
import 'package:flutter/widgets.dart' show Brightness;
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/sessao.dart';

/// O tema (Definições → Tema): Claro, Escuro ou Automático, que segue o
/// telemóvel. Escolher aplica logo e fica guardado no aparelho.
void main() {
  setUpAll(loadAppFonts);

  late RepositorioDefinicoesMemoria guardadas;

  setUp(() => guardadas = RepositorioDefinicoesMemoria());

  Future<void> abrir(WidgetTester tester) async {
    await pumpDondza(
      tester,
      Rotas.definicoes,
      overrides: [
        ...sessao(),
        repositorioDefinicoesProvider.overrideWithValue(guardadas),
      ],
    );
    await esperar(tester);
  }

  /// O tema que o ecrã está a usar.
  bool escuro(WidgetTester tester) =>
      tester.element(find.byType(EcraDefinicoes)).escuro;

  Future<void> escolher(WidgetTester tester, String nome) async {
    final alvo = find.text(nome);
    await tester.ensureVisible(alvo);
    await tester.tap(alvo);
    await esperar(tester);
  }

  test('o tema vai e volta no JSON; sem ele, Automático', () {
    const escolhido = Definicoes(tema: EscolhaTema.escuro);
    expect(Definicoes.fromJson(escolhido.toJson()).tema, EscolhaTema.escuro);
    expect(Definicoes.fromJson(const {}).tema, EscolhaTema.automatico);
    expect(
      Definicoes.fromJson(const {'theme': 'roxo'}).tema,
      EscolhaTema.automatico,
    );
  });

  testWidgets('escolher Escuro e Claro aplica logo e fica guardado', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await abrir(tester);
    expect(find.text('Tema'), findsOneWidget);
    expect(escuro(tester), isFalse);

    await escolher(tester, 'Escuro');
    expect(escuro(tester), isTrue);
    expect(guardadas.ler().tema, EscolhaTema.escuro);
    expect(find.bySemanticsLabel(RegExp('Tema escuro')), findsOneWidget);

    await escolher(tester, 'Claro');
    expect(escuro(tester), isFalse);
    expect(guardadas.ler().tema, EscolhaTema.claro);
  });

  testWidgets('Automático segue o telemóvel', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await abrir(tester);
    expect(guardadas.ler().tema, EscolhaTema.automatico);
    expect(escuro(tester), isTrue);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await esperar(tester);
    expect(escuro(tester), isFalse);
  });

  testWidgets('o tema guardado vale ao reabrir a app', (tester) async {
    guardadas = RepositorioDefinicoesMemoria(
      const Definicoes(tema: EscolhaTema.escuro),
    );
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await abrir(tester);
    expect(escuro(tester), isTrue);
    expect(find.byType(DondzaApp), findsOneWidget);
  });
}
