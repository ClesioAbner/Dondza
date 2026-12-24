import 'package:dondza/app/rotas.dart';
import 'package:dondza/design/componentes/opcao_resposta.dart';
import 'package:dondza/features/jogo/controlador_pergunta.dart';
import 'package:dondza/features/jogo/domain/pergunta_jogo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/sessao.dart';

/// A Pergunta do fluxo novo: escolher → Verificar → certa/errada →
/// Continuar.
void main() {
  group('EstadoPergunta', () {
    const correta = 1;

    test('antes de verificar só a escolhida se marca', () {
      const estado = EstadoPergunta(escolhida: 2);
      expect(estado.estadoDe(2, correta: correta), EstadoOpcao.escolhida);
      expect(estado.estadoDe(1, correta: correta), EstadoOpcao.normal);
    });

    test('depois de verificar mostra a certa e a errada', () {
      const estado = EstadoPergunta(escolhida: 2, verificada: true);
      expect(estado.estadoDe(1, correta: correta), EstadoOpcao.certa);
      expect(estado.estadoDe(2, correta: correta), EstadoOpcao.errada);
      expect(estado.estadoDe(0, correta: correta), EstadoOpcao.normal);
    });

    test('acertar marca só a certa', () {
      const estado = EstadoPergunta(escolhida: 1, verificada: true);
      expect(estado.estadoDe(1, correta: correta), EstadoOpcao.certa);
      expect(estado.estadoDe(2, correta: correta), EstadoOpcao.normal);
    });
  });

  group('ControladorPergunta', () {
    test('não verifica sem escolha e não muda depois de verificar', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controlador = container.read(controladorPerguntaProvider.notifier);
      EstadoPergunta estado() => container.read(controladorPerguntaProvider);

      controlador.verificar();
      expect(estado().verificada, isFalse);

      controlador
        ..escolher(0)
        ..escolher(3)
        ..verificar()
        ..escolher(1);
      expect(estado().escolhida, 3);
      expect(estado().verificada, isTrue);
    });
  });

  group('ecrã', () {
    Future<void> abrir(WidgetTester tester) async {
      await pumpDondza(tester, Rotas.jogoPergunta, overrides: sessao());
      await esperar(tester);
    }

    testWidgets('mostra a pergunta, as 4 opções e o contador', (tester) async {
      await abrir(tester);
      expect(find.text('3/5'), findsOneWidget);
      expect(find.byType(OpcaoResposta), findsNWidgets(4));
      expect(find.textContaining('Quanto vale x em'), findsOneWidget);
    });

    testWidgets('Verificar só acende depois de escolher', (tester) async {
      await abrir(tester);
      await tester.tap(find.text('Verificar'));
      await esperar(tester);
      expect(find.text('Certa'), findsNothing);

      await tester.tap(find.text('x = 6'));
      await esperar(tester);
      await tester.tap(find.text('Verificar'));
      await esperar(tester);

      // Errou: a escolhida diz «Errada», a certa (x = 4) diz «Certa».
      expect(find.text('Errada'), findsOneWidget);
      expect(find.text('Certa'), findsOneWidget);
      expect(find.text('Continuar'), findsOneWidget);
      expect(find.bySemanticsLabel('x = 4, resposta certa'), findsOneWidget);
      expect(find.bySemanticsLabel('x = 6, resposta errada'), findsOneWidget);
    });

    testWidgets('depois de verificar as opções já não mudam', (tester) async {
      await abrir(tester);
      await tester.tap(find.text('x = 4'));
      await esperar(tester);
      await tester.tap(find.text('Verificar'));
      await esperar(tester);
      await tester.tap(find.text('x = 8'));
      await esperar(tester);

      expect(find.text('Certa'), findsOneWidget);
      expect(find.text('Errada'), findsNothing);
    });

    testWidgets('Sair volta à Home', (tester) async {
      await abrir(tester);
      await tester.tap(find.bySemanticsLabel('Sair'));
      await esperar(tester);
      expect(find.text('Olá!'), findsOneWidget);
    });
  });
}
