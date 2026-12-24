import 'package:dondza/app/app.dart';
import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/account/controlador_conta.dart';
import 'package:dondza/core/account/repositorio_conta.dart';
import 'package:dondza/features/conta/plano_screen.dart';
import 'package:dondza/features/disciplinas/data/repositorio_quiz.dart';
import 'package:dondza/features/disciplinas/domain/fonte_ronda.dart';
import 'package:dondza/features/inicio/data/repositorio_inicio.dart';
import 'package:dondza/features/inicio/domain/resumo_inicio.dart';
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

  testWidgets('do Plano, voltar aos Dados e avançar não estraga a conta', (
    tester,
  ) async {
    await pumpDondza(
      tester,
      Rotas.criarPerfil,
      overrides: sessao(profile: null),
    );
    await settleImages(tester);
    await tester.enterText(find.byType(EditableText).at(0), 'Tomás Cossa');
    await tester.enterText(find.byType(EditableText).at(2), 'Beira');
    await tester.pump();
    await tocar(tester, 'Guardar e continuar');
    await tocar(tester, 'Seguinte');
    await tocar(tester, 'Seguinte');
    expect(find.byType(EcraPlano), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Voltar'));
    await settleImages(tester);
    expect(find.text('Um caminho à tua medida.'), findsOneWidget);
    await tocar(tester, 'Seguinte');
    expect(find.byType(EcraPlano), findsOneWidget);
    expect(contentor(tester).read(contaProvider).profile!.name, 'Tomás Cossa');
  });

  testWidgets('sem rede, «Enviar código» avisa e volta a ficar activo', (
    tester,
  ) async {
    await pumpDondza(
      tester,
      Rotas.numero,
      overrides: sessao(conta: _ContaSemRede()),
    );
    await settleImages(tester);
    await tester.enterText(find.byType(EditableText).first, '841234567');
    await tester.pump();
    await tocar(tester, 'Enviar código');
    expect(
      find.text('Não foi possível enviar o código. Tenta outra vez.'),
      findsOneWidget,
    );
    expect(find.text('Qual é o teu número?'), findsOneWidget);
  });

  testWidgets('o aviso de código errado sai ao escrever', (tester) async {
    await pumpDondza(tester, Rotas.numero, overrides: sessao(profile: null));
    await settleImages(tester);
    await tester.enterText(find.byType(EditableText).first, '821112233');
    await tester.pump();
    await tocar(tester, 'Enviar código');
    await tester.enterText(find.byType(EditableText).first, '12');
    await tocar(tester, 'Confirmar');
    expect(find.text('Código errado. Confirma os números.'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).first, '123');
    await tester.pump();
    expect(find.text('Código errado. Confirma os números.'), findsNothing);
  });

  testWidgets('tocar em qualquer parte da caixa abre o teclado', (
    tester,
  ) async {
    await pumpDondza(
      tester,
      Rotas.criarPerfil,
      overrides: sessao(profile: null),
    );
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
    final repositorio = _InicioQueFalha();
    await pumpDondza(
      tester,
      Rotas.inicio,
      overrides: [
        ...sessao(),
        repositorioInicioProvider.overrideWithValue(repositorio),
      ],
    );
    await settleImages(tester);
    // O Riverpod tenta de novo sozinho algumas vezes antes de dar o erro.
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.text('Não foi possível carregar.'), findsOneWidget);

    repositorio.falha = false;
    await tocar(tester, 'Tentar outra vez');
    expect(find.text('Não foi possível carregar.'), findsNothing);
    expect(find.text('Disciplinas'), findsOneWidget);
  });

  test('o banco do quiz volta a ler depois de uma falha', () async {
    final bundle = _BundleQueFalhaUmaVez();
    final repositorio = RepositorioQuizLocal(bundle: bundle);
    await expectLater(repositorio.disciplinas(), throwsA(isA<FlutterError>()));
    expect(await repositorio.disciplinas(), hasLength(12));
    expect(
      await repositorio.novaRonda(const FonteDisciplina('his')),
      hasLength(10),
    );
  });
}

class _ContaSemRede extends RepositorioContaFalso {
  _ContaSemRede() : super.inMemory();

  @override
  Future<void> sendCode(String phone) async => throw Exception('Sem ligação');
}

class _InicioQueFalha implements RepositorioInicio {
  bool falha = true;

  @override
  Future<ResumoInicio> load() {
    if (falha) return Future.error(Exception('Sem ligação'));
    return const RepositorioInicioFalso().load();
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
