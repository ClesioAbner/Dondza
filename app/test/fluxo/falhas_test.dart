import 'package:dondza/app/app.dart';
import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/conta/controlador_conta.dart';
import 'package:dondza/core/conta/repositorio_conta.dart';
import 'package:dondza/core/conta/servico_autenticacao.dart';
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

  testWidgets('sem rede, «Criar conta» avisa e guarda o que escreveu', (
    tester,
  ) async {
    final servico = ServicoAutenticacaoFalso.emMemoria()
      ..falhaSeguinte = FalhaConta.semInternet;
    await pumpDondza(
      tester,
      Rotas.criarConta,
      overrides: sessao(perfil: null, servico: servico),
    );
    await settleImages(tester);
    final campos = find.byType(EditableText);
    await tester.enterText(campos.at(0), 'Ana');
    await tester.enterText(campos.at(1), 'ana@gmail.com');
    await tester.enterText(campos.at(2), 'marrar-e-nice');
    await tester.pump();
    await tocar(tester, 'Criar conta');
    expect(
      find.text(const ErroConta(FalhaConta.semInternet).texto),
      findsOneWidget,
    );
    expect(find.text('ana@gmail.com'), findsOneWidget);
    expect(contentor(tester).read(contaProvider).entrou, isFalse);
  });

  testWidgets('o aviso de password errada sai ao escrever', (tester) async {
    await pumpDondza(tester, Rotas.entrar, overrides: sessao(perfil: null));
    await settleImages(tester);
    final campos = find.byType(EditableText);
    await tester.enterText(campos.at(0), RepositorioContaFalso.emailExemplo);
    await tester.enterText(
      campos.at(1),
      ServicoAutenticacaoFalso.passwordErrada,
    );
    await tester.pump();
    await tocar(tester, 'Entrar');
    final aviso = const ErroConta(FalhaConta.credenciais).texto;
    expect(find.text(aviso), findsOneWidget);
    await tester.enterText(campos.at(1), '1');
    await tester.pump();
    expect(find.text(aviso), findsNothing);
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
