import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/conta/controlador_conta.dart';
import 'package:dondza/core/conta/perfil.dart';
import 'package:dondza/core/conta/repositorio_conta.dart';
import 'package:dondza/core/conta/versao_termos.dart';
import 'package:dondza/core/relogio.dart';
import 'package:dondza/features/inicio/widgets/aviso_termos.dart';
import 'package:dondza/features/legal/documento_legal_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/sessao.dart';

/// A versão dos Termos aceites e o aviso «Ver o que mudou» (secção 8.2).
void main() {
  const exemplo = RepositorioContaFalso.exemplo;

  group('versão aceite', () {
    ProviderContainer conta() {
      final container = ProviderContainer(
        overrides: [
          relogioProvider.overrideWithValue(() => agoraTeste),
          repositorioContaProvider.overrideWithValue(
            RepositorioContaFalso.emMemoria(),
          ),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('criar a conta e entrar guardam a versão e a data', () {
      final container = conta();
      final controlador = container.read(contaProvider.notifier)
        ..criar(exemplo);
      var perfil = container.read(contaProvider).perfil!;
      expect(perfil.termosVersao, VersaoTermos.actual);
      expect(perfil.termosAceitesEm, agoraTeste);

      controlador
        ..sair()
        ..entrar(exemplo);
      perfil = container.read(contaProvider).perfil!;
      expect(perfil.termosVersao, VersaoTermos.actual);
      expect(perfil.termosMudaram, isFalse);
    });

    test('a versão e a data ficam guardadas no telemóvel', () {
      final perfil = exemplo.aceitouTermos(agoraTeste);
      final lido = Perfil.fromJson(perfil.toJson());
      expect(lido.termosVersao, VersaoTermos.actual);
      expect(lido.termosAceitesEm, agoraTeste);
      // Um perfil guardado antes de se contar não tem versão.
      expect(Perfil.fromJson(exemplo.toJson()).termosVersao, isNull);
    });

    test('só avisa quem aceitou uma versão mais antiga', () {
      expect(exemplo.termosMudaram, isFalse);
      expect(exemplo.aceitouTermos(agoraTeste).termosMudaram, isFalse);
      expect(
        exemplo.copyWith(termosVersao: VersaoTermos.actual - 1).termosMudaram,
        isTrue,
      );
    });
  });

  group('aviso no Início', () {
    final antigo = exemplo.copyWith(termosVersao: VersaoTermos.actual - 1);

    Future<ProviderContainer> abrir(WidgetTester tester, Perfil perfil) async {
      await pumpDondza(tester, Rotas.inicio, overrides: sessao(perfil: perfil));
      await settleImages(tester);
      return ProviderScope.containerOf(
        tester.element(find.byType(Navigator).first),
      );
    }

    testWidgets('sem versões novas não há aviso', (tester) async {
      await abrir(tester, exemplo.aceitouTermos(agoraTeste));
      expect(find.text(AvisoTermos.texto), findsNothing);
    });

    testWidgets('«Ver o que mudou» abre os Termos e o aviso não volta', (
      tester,
    ) async {
      final container = await abrir(tester, antigo);
      expect(find.text(AvisoTermos.texto), findsOneWidget);

      await tester.tap(find.text(AvisoTermos.ver));
      await settleImages(tester);
      expect(find.byType(EcraDocumentoLegal), findsOneWidget);
      final perfil = container.read(contaProvider).perfil!;
      expect(perfil.termosVersao, VersaoTermos.actual);
      expect(perfil.termosAceitesEm, agoraTeste);

      Navigator.of(tester.element(find.byType(EcraDocumentoLegal))).pop();
      await settleImages(tester);
      expect(find.text(AvisoTermos.texto), findsNothing);
    });

    testWidgets('fechar também conta como visto', (tester) async {
      final container = await abrir(tester, antigo);
      await tester.tap(find.bySemanticsLabel('Fechar o aviso'));
      await settleImages(tester);
      expect(find.text(AvisoTermos.texto), findsNothing);
      expect(container.read(contaProvider).perfil!.termosMudaram, isFalse);
    });
  });
}
