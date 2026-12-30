import 'package:dondza/app/app.dart';
import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/conta/controlador_conta.dart';
import 'package:dondza/core/conta/repositorio_conta.dart';
import 'package:dondza/features/disciplinas/data/repositorio_quiz.dart';
import 'package:dondza/features/disciplinas/domain/fonte_ronda.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart'
    show EditableText, FlutterError, FocusManager;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/sessao.dart';

/// Os casos que falhavam na revisão: registo repetido, falhas de rede,
/// erros de leitura e zonas de toque dos campos.
void main() {
  setUpAll(loadAppFonts);

  Future<void> tocar(WidgetTester tester, String texto) async {
    final alvo = find.text(texto).last;
    await tester.ensureVisible(alvo);
    await tester.tap(alvo);
    await settleImages(tester);
  }

  ProviderContainer contentor(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(DondzaApp)));

  testWidgets('voltar do Nome não cria conta', (tester) async {
    await pumpDondza(tester, Rotas.email, overrides: sessao(perfil: null));
    await settleImages(tester);
    await tester.enterText(find.byType(EditableText).first, 'tomas@gmail.com');
    await tester.pump();
    await tocar(tester, 'Mandar código');
    await tester.enterText(find.byType(EditableText).first, '123456');
    await settleImages(tester);
    expect(find.text('Como te chamas?'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Voltar'));
    await settleImages(tester);
    expect(find.text('Como te chamas?'), findsNothing);
    expect(contentor(tester).read(contaProvider).entrou, isFalse);
  });

  testWidgets('sem rede, «Mandar código» avisa no painel e guarda o email', (
    tester,
  ) async {
    await pumpDondza(
      tester,
      Rotas.email,
      overrides: sessao(conta: _ContaSemRede()),
    );
    await settleImages(tester);
    await tester.enterText(find.byType(EditableText).first, 'ana@gmail.com');
    await tester.pump();
    await tocar(tester, 'Mandar código');
    expect(find.text('Sem internet. Tenta outra vez.'), findsOneWidget);
    expect(find.text('Qual é o teu email?'), findsOneWidget);
    expect(find.text('ana@gmail.com'), findsOneWidget);
  });

  testWidgets('o aviso de código errado sai ao escrever', (tester) async {
    await pumpDondza(tester, Rotas.email, overrides: sessao(perfil: null));
    await settleImages(tester);
    await tester.enterText(find.byType(EditableText).first, 'tomas@gmail.com');
    await tester.pump();
    await tocar(tester, 'Mandar código');
    await tester.enterText(
      find.byType(EditableText).first,
      RepositorioContaFalso.codigoErrado,
    );
    await settleImages(tester);
    expect(find.text('Código errado. Vê o email outra vez.'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).first, '1');
    await tester.pump();
    expect(find.text('Código errado. Vê o email outra vez.'), findsNothing);
  });

  testWidgets('tocar em qualquer parte da caixa abre o teclado', (
    tester,
  ) async {
    await pumpDondza(tester, Rotas.editarPerfil, overrides: sessao());
    await settleImages(tester);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();
    // A ponta direita da caixa da Cidade, longe do texto.
    final caixa = tester.getRect(find.byType(EditableText).at(2));
    await tester.tapAt(Offset(caixa.right - 4, caixa.top - 12));
    await tester.pump();
    final campo = tester.widget<EditableText>(find.byType(EditableText).at(2));
    expect(campo.focusNode.hasFocus, isTrue);
  });

  testWidgets('Início: se os dados falham, mostra o erro e tenta outra vez', (
    tester,
  ) async {
    final ficheiros = _BundleSemRede();
    await pumpDondza(
      tester,
      Rotas.inicio,
      overrides: [
        ...sessao(),
        repositorioQuizProvider.overrideWithValue(
          RepositorioQuizLocal(bundle: ficheiros),
        ),
      ],
    );
    await settleImages(tester);
    // O Riverpod tenta de novo sozinho algumas vezes antes de dar o erro.
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.text('Não foi possível carregar.'), findsOneWidget);

    ficheiros.falha = false;
    await tocar(tester, 'Tentar outra vez');
    expect(find.text('Não foi possível carregar.'), findsNothing);
    expect(find.text('Disciplinas'), findsOneWidget);
  });

  test('o banco do quiz volta a ler depois de uma falha', () async {
    final bundle = _BundleQueFalhaUmaVez();
    final repositorio = RepositorioQuizLocal(bundle: bundle);
    await expectLater(repositorio.disciplinas(), throwsA(isA<FlutterError>()));
    expect(await repositorio.disciplinas(), hasLength(13));
    expect(
      await repositorio.novaRonda(const FonteDisciplina('his')),
      hasLength(10),
    );
  });
}

class _ContaSemRede extends RepositorioContaFalso {
  _ContaSemRede() : super.emMemoria();

  @override
  Future<void> enviarCodigo(String email) async =>
      throw Exception('Sem ligação');
}

/// Falha enquanto [falha] for `true`; depois lê os ficheiros a sério.
class _BundleSemRede extends CachingAssetBundle {
  bool falha = true;

  @override
  Future<ByteData> load(String key) {
    if (falha) throw FlutterError('Sem ligação');
    return rootBundle.load(key);
  }
}

/// Falha a primeira leitura e depois lê os ficheiros a sério.
class _BundleQueFalhaUmaVez extends CachingAssetBundle {
  bool _falhou = false;

  @override
  Future<ByteData> load(String key) {
    if (!_falhou) {
      _falhou = true;
      throw FlutterError('Ficheiro indisponível');
    }
    return rootBundle.load(key);
  }
}
