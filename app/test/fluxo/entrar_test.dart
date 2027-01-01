import 'package:dondza/app/app.dart';
import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/conta/controlador_conta.dart';
import 'package:dondza/core/conta/forma_entrada.dart';
import 'package:dondza/core/conta/perfil.dart';
import 'package:dondza/core/conta/repositorio_conta.dart';
import 'package:dondza/features/conta/codigo_screen.dart';
import 'package:dondza/features/conta/email_screen.dart';
import 'package:dondza/features/conta/nome_screen.dart';
import 'package:dondza/features/conta/rascunho_conta.dart';
import 'package:dondza/features/entrada/capa_screen.dart';
import 'package:dondza/features/entrada/entrada_dondza.dart';
import 'package:dondza/features/inicio/home_screen.dart';
import 'package:flutter/widgets.dart' show AnimatedSize, EditableText;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/sessao.dart';

/// Entrar e criar conta, pela ordem do fluxo: Splash → Capa → folha «Cria a
/// tua conta» → Email → Código → (conta nova) Nome → Início.
void main() {
  setUpAll(loadAppFonts);

  Future<void> tocar(WidgetTester tester, String texto) async {
    final alvo = find.text(texto).last;
    await tester.ensureVisible(alvo);
    await tester.tap(alvo);
    await settleImages(tester);
  }

  Future<void> escrever(WidgetTester tester, String texto) {
    return tester.enterText(find.byType(EditableText).first, texto);
  }

  ProviderContainer contentor(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(DondzaApp)));

  /// Do Email até ao fim do Código, com o código certo: ao sexto número
  /// confirma sozinho.
  Future<void> confirmarEmail(WidgetTester tester, String email) async {
    await escrever(tester, email);
    await tester.pump();
    await tocar(tester, 'Mandar código');
    await escrever(tester, '123456');
    await settleImages(tester);
  }

  testWidgets('sem sessão: entrada → capa → folha «Cria a tua conta»', (
    tester,
  ) async {
    await pumpDondza(tester, Rotas.raiz, overrides: sessao(perfil: null));
    // A entrada espera pela fotografia da Capa, no máximo o limite.
    await tester.pump(EntradaDondza.limite);
    await settleImages(tester);
    expect(find.byType(EcraCapa), findsOneWidget);

    await tocar(tester, 'Começar');
    expect(find.text('Cria a tua conta'), findsOneWidget);
    expect(find.text('Continuar com Google'), findsOneWidget);
    expect(find.text('Continuar com Facebook'), findsOneWidget);
    expect(find.text('Continuar com email'), findsOneWidget);

    await tocar(tester, 'Continuar com email');
    expect(find.byType(EcraEmail), findsOneWidget);
  });

  testWidgets('«Já tenho conta» abre a folha de entrar', (tester) async {
    await pumpDondza(tester, Rotas.capa, overrides: sessao(perfil: null));
    await settleImages(tester);
    await tocar(tester, 'Já tenho conta');
    expect(find.text('Entra na tua conta'), findsOneWidget);

    expect(find.text('Usa a mesma forma da última vez.'), findsOneWidget);

    // «Ainda não tens conta? Criar conta» muda só o título.
    await tocar(tester, 'Ainda não tens conta? Criar conta');
    expect(find.text('Cria a tua conta'), findsOneWidget);
    expect(find.text('Continuar com email'), findsOneWidget);
  });

  testWidgets('fechar a folha deixa a pessoa na Capa', (tester) async {
    await pumpDondza(tester, Rotas.capa, overrides: sessao(perfil: null));
    await settleImages(tester);
    await tocar(tester, 'Começar');
    // Tocar na fotografia, por cima da folha.
    await tester.tapAt(const Offset(200, 100));
    await settleImages(tester);
    expect(find.text('Cria a tua conta'), findsNothing);
    expect(find.byType(EcraCapa), findsOneWidget);
    expect(contentor(tester).read(contaProvider).entrou, isFalse);
  });

  testWidgets('com sessão: a entrada salta a capa e abre o Início', (
    tester,
  ) async {
    await pumpDondza(tester, Rotas.raiz, overrides: sessao());
    await tester.pump(EntradaDondza.limite);
    await settleImages(tester);
    expect(find.byType(EcraCapa), findsNothing);
    expect(find.byType(EcraInicio), findsOneWidget);
  });

  testWidgets('email com conta: o código entra logo no Início', (tester) async {
    await pumpDondza(tester, Rotas.email, overrides: sessao(perfil: null));
    await settleImages(tester);
    await confirmarEmail(tester, ' Ana.Macuacua@gmail.com');
    expect(contentor(tester).read(contaProvider).entrou, isTrue);
    // As Definições mostram «Entras com Email».
    expect(
      contentor(tester).read(contaProvider).perfil!.entrada,
      FormaEntrada.email,
    );
    expect(find.byType(EcraInicio), findsOneWidget);
  });

  testWidgets('Google com conta entra logo no Início', (tester) async {
    await pumpDondza(tester, Rotas.capa, overrides: sessao(perfil: null));
    await settleImages(tester);
    await tocar(tester, 'Começar');
    await tocar(tester, 'Continuar com Google');
    expect(contentor(tester).read(contaProvider).entrou, isTrue);
    // As Definições mostram «Entras com Google».
    expect(
      contentor(tester).read(contaProvider).perfil!.entrada,
      FormaEntrada.google,
    );
    expect(find.byType(EcraInicio), findsOneWidget);
  });

  testWidgets('Facebook sem conta: o nome vem escrito e cria a conta', (
    tester,
  ) async {
    await pumpDondza(
      tester,
      Rotas.capa,
      overrides: sessao(conta: _ContaSemRedes()),
    );
    await settleImages(tester);
    await tocar(tester, 'Começar');
    await tocar(tester, 'Continuar com Facebook');
    expect(find.byType(EcraNome), findsOneWidget);
    expect(find.text(RepositorioContaFalso.nomeExemplo), findsOneWidget);

    await tocar(tester, 'Começar a marrar');
    expect(find.byType(EcraInicio), findsOneWidget);
    expect(
      contentor(tester).read(contaProvider).perfil!.nome,
      RepositorioContaFalso.nomeExemplo,
    );
    // As Definições mostram «Entras com Facebook».
    expect(
      contentor(tester).read(contaProvider).perfil!.entrada,
      FormaEntrada.facebook,
    );
  });

  testWidgets('email novo: o nome cria a conta e abre o Início', (
    tester,
  ) async {
    await pumpDondza(tester, Rotas.email, overrides: sessao(perfil: null));
    await settleImages(tester);
    await confirmarEmail(tester, 'tomas.cossa@gmail.com');
    expect(find.byType(EcraNome), findsOneWidget);
    expect(find.text('Como te chamas?'), findsOneWidget);

    // Sem nome, ou com uma letra só, não se continua.
    await tocar(tester, 'Começar a marrar');
    expect(find.byType(EcraNome), findsOneWidget);
    await escrever(tester, ' T ');
    await tester.pump();
    await tocar(tester, 'Começar a marrar');
    expect(find.byType(EcraNome), findsOneWidget);
    expect(contentor(tester).read(contaProvider).entrou, isFalse);

    await escrever(tester, '  Tomás Cossa ');
    await tester.pump();
    await tocar(tester, 'Começar a marrar');
    expect(find.byType(EcraInicio), findsOneWidget);

    final perfil = contentor(tester).read(contaProvider).perfil!;
    expect(perfil.nome, 'Tomás Cossa');
    expect(perfil.email, 'tomas.cossa@gmail.com');
    expect(perfil.entrada, FormaEntrada.email);
    // A classe, a escola e a cidade escolhem-se depois, no Perfil.
    expect(perfil.classe, isNull);
    expect(perfil.escola, isNull);
    expect(perfil.metaDiaria, RascunhoConta.perguntasPorDia);
    expect(perfil.lembretes.hora, RascunhoConta.horaLembrete);
    // O rascunho já não é preciso.
    expect(contentor(tester).read(rascunhoContaProvider).email, isNull);
  });

  testWidgets('o nome não passa de ${RascunhoConta.maxNome} letras', (
    tester,
  ) async {
    await pumpDondza(tester, Rotas.nome, overrides: sessao(perfil: null));
    await settleImages(tester);
    await escrever(tester, 'A' * (RascunhoConta.maxNome + 10));
    await tester.pump();
    final campo = tester.widget<EditableText>(find.byType(EditableText));
    expect(campo.controller.text.length, RascunhoConta.maxNome);
  });

  testWidgets('com movimento, o painel do Código nasce na altura do Email', (
    tester,
  ) async {
    await pumpDondza(tester, Rotas.email, overrides: sessao(perfil: null));
    // Aqui o movimento fica ligado, como num telemóvel normal.
    tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    await tester.pump(const Duration(seconds: 1));
    await escrever(tester, 'tomas.cossa@gmail.com');
    await tester.pump();
    await tester.tap(find.text('Mandar código'));
    // Até o Código abrir (o envio é assíncrono).
    for (var i = 0; i < 5 && find.byType(EcraCodigo).evaluate().isEmpty; i++) {
      await tester.pump();
    }
    expect(find.byType(EcraCodigo), findsOneWidget);
    // O painel do Código começa com a altura do Email (mais alto, por ter
    // o botão) e encolhe até à sua em 280 ms.
    double altura() => tester
        .getSize(
          find.descendant(
            of: find.byType(EcraCodigo),
            matching: find.byType(AnimatedSize),
          ),
        )
        .height;
    await tester.pump(const Duration(milliseconds: 40));
    final inicio = altura();
    await tester.pump(const Duration(seconds: 1));
    expect(inicio, greaterThan(altura() + 10));
    expect(find.text('Escreve o código'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('o nome aceita acentos e apóstrofo, mas não números', (
    tester,
  ) async {
    await pumpDondza(tester, Rotas.nome, overrides: sessao(perfil: null));
    await settleImages(tester);
    await escrever(tester, "N'Kosi Zé-Maria 2");
    await tester.pump();
    final campo = tester.widget<EditableText>(find.byType(EditableText));
    expect(campo.controller.text, "N'Kosi Zé-Maria ");
  });

  testWidgets('com menos de 6 números o Código espera; errado, avisa', (
    tester,
  ) async {
    await pumpDondza(tester, Rotas.email, overrides: sessao(perfil: null));
    await settleImages(tester);
    await escrever(tester, 'tomas.cossa@gmail.com');
    await tester.pump();
    await tocar(tester, 'Mandar código');
    // Não há botão: com 5 números fica à espera.
    expect(find.text('Confirmar'), findsNothing);
    await escrever(tester, '12345');
    await settleImages(tester);
    expect(find.byType(EcraCodigo), findsOneWidget);
    expect(find.text(EcraCodigo.avisoErrado), findsNothing);

    // O sexto número confirma; este código é o errado dos exemplos.
    await escrever(tester, RepositorioContaFalso.codigoErrado);
    await settleImages(tester);
    expect(find.byType(EcraNome), findsNothing);
    expect(find.text(EcraCodigo.avisoErrado), findsOneWidget);
    // Os 6 ficam escolhidos: o próximo número apaga-os.
    final campo = tester.widget<EditableText>(find.byType(EditableText));
    expect(campo.controller.selection.start, 0);
    expect(campo.controller.selection.end, 6);
  });
}

/// Uma conta falsa onde ninguém entrou ainda com Google nem Facebook.
class _ContaSemRedes extends RepositorioContaFalso {
  _ContaSemRedes() : super.emMemoria();

  @override
  Future<Perfil?> procurarPorRede(RedeSocial rede) async => null;
}
