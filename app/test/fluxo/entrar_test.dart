import 'package:dondza/app/app.dart';
import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/conta/controlador_conta.dart';
import 'package:dondza/core/conta/forma_entrada.dart';
import 'package:dondza/core/conta/regras_conta.dart';
import 'package:dondza/core/conta/repositorio_conta.dart';
import 'package:dondza/core/conta/servico_autenticacao.dart';
import 'package:dondza/core/conta/ultima_conta.dart';
import 'package:dondza/features/conta/criar_conta_screen.dart';
import 'package:dondza/features/conta/de_novo_screen.dart';
import 'package:dondza/features/conta/entrar_screen.dart';
import 'package:dondza/features/conta/esqueci_password_screen.dart';
import 'package:dondza/features/conta/nome_screen.dart';
import 'package:dondza/features/conta/ver_email_screen.dart';
import 'package:dondza/features/entrada/capa_screen.dart';
import 'package:dondza/features/entrada/entrada_dondza.dart';
import 'package:dondza/features/inicio/home_screen.dart';
import 'package:dondza/features/inicio/widgets/cartao_confirmar_email.dart';
import 'package:flutter/widgets.dart' show EditableText;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/sessao.dart';

/// Entrar e criar conta, pela ordem do fluxo: Capa → Criar conta (ou
/// Entrar, ou «Edjo, …!») → (sem nome) Nome → Início.
void main() {
  setUpAll(loadAppFonts);

  Future<void> tocar(WidgetTester tester, Finder alvo) async {
    await tester.ensureVisible(alvo.last);
    await tester.tap(alvo.last);
    await settleImages(tester);
  }

  Future<void> tocarTexto(WidgetTester tester, String texto) =>
      tocar(tester, find.text(texto));

  /// Escreve no [indice]-ésimo campo da página.
  Future<void> escrever(WidgetTester tester, int indice, String texto) async {
    await tester.enterText(find.byType(EditableText).at(indice), texto);
    await tester.pump();
  }

  ProviderContainer contentor(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(DondzaApp)));

  /// O botão principal da página (o último com este texto: o título pode
  /// ter o mesmo, como «Criar conta»).
  Finder botao(String texto) => find.text(texto).last;

  group('Capa', () {
    testWidgets('sem sessão: entrada → capa → Criar conta', (tester) async {
      await pumpDondza(tester, Rotas.raiz, overrides: sessao(perfil: null));
      // A entrada espera pela fotografia da Capa, no máximo o limite.
      await tester.pump(EntradaDondza.limite);
      await settleImages(tester);
      expect(find.byType(EcraCapa), findsOneWidget);

      await tocarTexto(tester, 'Criar conta');
      expect(find.byType(EcraCriarConta), findsOneWidget);
      expect(find.text('Cria a\ntua conta'), findsOneWidget);
    });

    testWidgets('«Já tenho conta» abre Entrar quando ninguém entrou antes', (
      tester,
    ) async {
      await pumpDondza(tester, Rotas.capa, overrides: sessao(perfil: null));
      await settleImages(tester);
      await tocarTexto(tester, 'Já tenho conta');
      expect(find.byType(EcraEntrar), findsOneWidget);
    });

    testWidgets('«Já tenho conta» abre «Edjo, …!» com a última conta', (
      tester,
    ) async {
      await pumpDondza(
        tester,
        Rotas.capa,
        overrides: sessao(
          perfil: null,
          ultima: const UltimaConta(nome: 'Ayrton', forma: FormaEntrada.google),
        ),
      );
      await settleImages(tester);
      await tocarTexto(tester, 'Já tenho conta');
      expect(find.byType(EcraDeNovo), findsOneWidget);
      expect(find.text('Edjo,\nAyrton!'), findsOneWidget);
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
  });

  group('Criar conta', () {
    testWidgets('com e-mail: cria a conta e o Início pede a confirmação', (
      tester,
    ) async {
      final servico = ServicoAutenticacaoFalso.emMemoria();
      await pumpDondza(
        tester,
        Rotas.criarConta,
        overrides: sessao(perfil: null, servico: servico),
      );
      await settleImages(tester);
      await escrever(tester, 0, '  Tomás Cossa ');
      await escrever(tester, 1, ' Tomas.Cossa@gmail.com');
      await escrever(tester, 2, 'marrar-e-nice');
      await tocar(tester, botao('Criar conta'));

      expect(find.byType(EcraInicio), findsOneWidget);
      final perfil = contentor(tester).read(contaProvider).perfil!;
      expect(perfil.nome, 'Tomás Cossa');
      expect(perfil.email, 'tomas.cossa@gmail.com');
      expect(perfil.entrada, FormaEntrada.email);
      expect(perfil.emailPorConfirmar, isTrue);
      expect(perfil.metaDiaria, RegrasConta.perguntasPorDia);
      expect(perfil.lembretes.hora, RegrasConta.horaLembrete);
      expect(servico.confirmacoes, 1);
      // O cartão fica no Início até confirmar, sem impedir nada.
      expect(find.text(CartaoConfirmarEmail.titulo), findsOneWidget);
    });

    testWidgets('os erros só aparecem depois de tocar no botão', (
      tester,
    ) async {
      await pumpDondza(
        tester,
        Rotas.criarConta,
        overrides: sessao(perfil: null),
      );
      await settleImages(tester);
      expect(find.text(EcraCriarConta.erroNome), findsNothing);

      await tocar(tester, botao('Criar conta'));
      expect(find.text(EcraCriarConta.erroNome), findsOneWidget);
      expect(find.text(EcraCriarConta.erroEmail), findsOneWidget);
      expect(contentor(tester).read(contaProvider).entrou, isFalse);
    });

    testWidgets('uma password fácil não serve', (tester) async {
      await pumpDondza(
        tester,
        Rotas.criarConta,
        overrides: sessao(perfil: null),
      );
      await settleImages(tester);
      await escrever(tester, 0, 'Tomás');
      await escrever(tester, 1, 'tomas@gmail.com');
      await escrever(tester, 2, '12345678');
      await tocar(tester, botao('Criar conta'));
      expect(find.text(EcraCriarConta.passwordFacil), findsOneWidget);
      expect(contentor(tester).read(contaProvider).entrou, isFalse);
    });

    testWidgets('e-mail já usado: «Entrar nela» leva o e-mail para Entrar', (
      tester,
    ) async {
      await pumpDondza(
        tester,
        Rotas.criarConta,
        overrides: sessao(perfil: null),
      );
      await settleImages(tester);
      await escrever(tester, 0, 'Ana');
      await escrever(tester, 1, RepositorioContaFalso.emailExemplo);
      await escrever(tester, 2, 'marrar-e-nice');
      await tocar(tester, botao('Criar conta'));
      expect(
        find.text(const ErroConta(FalhaConta.emailJaUsado).texto),
        findsOneWidget,
      );

      await tocarTexto(tester, 'Entrar nela');
      expect(find.byType(EcraEntrar), findsOneWidget);
      expect(find.text(RepositorioContaFalso.emailExemplo), findsOneWidget);
    });

    testWidgets('«gmial.com» sugere a correcção', (tester) async {
      await pumpDondza(
        tester,
        Rotas.criarConta,
        overrides: sessao(perfil: null),
      );
      await settleImages(tester);
      await escrever(tester, 1, 'tomas@gmial.com');
      await tocar(tester, find.textContaining('Querias dizer'));
      final campo = tester.widget<EditableText>(
        find.byType(EditableText).at(1),
      );
      expect(campo.controller.text, 'tomas@gmail.com');
    });

    testWidgets('Google com conta entra logo no Início', (tester) async {
      await pumpDondza(
        tester,
        Rotas.criarConta,
        overrides: sessao(perfil: null),
      );
      await settleImages(tester);
      await tocar(tester, find.bySemanticsLabel('Continuar com Google'));
      expect(find.byType(EcraInicio), findsOneWidget);
      expect(
        contentor(tester).read(contaProvider).perfil!.entrada,
        FormaEntrada.google,
      );
    });

    testWidgets('desistir na janela do Google volta ao formulário', (
      tester,
    ) async {
      final servico = ServicoAutenticacaoFalso.emMemoria()..desistir = true;
      await pumpDondza(
        tester,
        Rotas.criarConta,
        overrides: sessao(perfil: null, servico: servico),
      );
      await settleImages(tester);
      await tocar(tester, find.bySemanticsLabel('Continuar com Google'));
      expect(find.byType(EcraCriarConta), findsOneWidget);
      expect(contentor(tester).read(contaProvider).entrou, isFalse);
    });
  });

  group('Nome', () {
    testWidgets('Facebook sem nome: pede o nome e cria a conta', (
      tester,
    ) async {
      await pumpDondza(
        tester,
        Rotas.criarConta,
        overrides: sessao(perfil: null, servico: _RedeSemNome()),
      );
      await settleImages(tester);
      await tocar(tester, find.bySemanticsLabel('Continuar com Facebook'));
      expect(find.byType(EcraNome), findsOneWidget);

      // Sem nome, ou com uma letra só, não se continua.
      await tocarTexto(tester, 'Começar a marrar');
      expect(find.byType(EcraNome), findsOneWidget);
      await escrever(tester, 0, ' T ');
      await tocarTexto(tester, 'Começar a marrar');
      expect(find.byType(EcraNome), findsOneWidget);
      expect(contentor(tester).read(contaProvider).entrou, isFalse);

      await escrever(tester, 0, '  Tomás Cossa ');
      await tocarTexto(tester, 'Começar a marrar');
      expect(find.byType(EcraInicio), findsOneWidget);
      final perfil = contentor(tester).read(contaProvider).perfil!;
      expect(perfil.nome, 'Tomás Cossa');
      expect(perfil.entrada, FormaEntrada.facebook);
      // A classe, a escola e a cidade escolhem-se depois, no Perfil.
      expect(perfil.classe, isNull);
      expect(perfil.escola, isNull);
    });

    testWidgets('voltar do Nome não cria conta', (tester) async {
      await pumpDondza(
        tester,
        Rotas.criarConta,
        overrides: sessao(perfil: null, servico: _RedeSemNome()),
      );
      await settleImages(tester);
      await tocar(tester, find.bySemanticsLabel('Continuar com Facebook'));
      expect(find.byType(EcraNome), findsOneWidget);

      await tocar(tester, find.bySemanticsLabel('Voltar'));
      expect(find.byType(EcraNome), findsNothing);
      expect(find.byType(EcraCapa), findsOneWidget);
      expect(contentor(tester).read(contaProvider).entrou, isFalse);
    });

    testWidgets('o nome não passa de ${RegrasConta.maxNome} letras', (
      tester,
    ) async {
      await pumpDondza(tester, Rotas.nome, overrides: sessao(perfil: null));
      await settleImages(tester);
      await escrever(tester, 0, 'A' * (RegrasConta.maxNome + 10));
      final campo = tester.widget<EditableText>(find.byType(EditableText));
      expect(campo.controller.text.length, RegrasConta.maxNome);
    });

    testWidgets('o nome aceita acentos e apóstrofo, mas não números', (
      tester,
    ) async {
      await pumpDondza(tester, Rotas.nome, overrides: sessao(perfil: null));
      await settleImages(tester);
      await escrever(tester, 0, "N'Kosi Zé-Maria 2");
      final campo = tester.widget<EditableText>(find.byType(EditableText));
      expect(campo.controller.text, "N'Kosi Zé-Maria ");
    });
  });

  group('Entrar', () {
    testWidgets('e-mail e password certos entram no Início', (tester) async {
      await pumpDondza(tester, Rotas.entrar, overrides: sessao(perfil: null));
      await settleImages(tester);
      await escrever(tester, 0, ' Ana.Macuacua@gmail.com');
      await escrever(tester, 1, 'marrar-e-nice');
      await tocar(tester, botao('Entrar'));
      expect(find.byType(EcraInicio), findsOneWidget);
      expect(
        contentor(tester).read(contaProvider).perfil!.entrada,
        FormaEntrada.email,
      );
    });

    testWidgets('password errada: avisa e deixa a password escolhida', (
      tester,
    ) async {
      await pumpDondza(tester, Rotas.entrar, overrides: sessao(perfil: null));
      await settleImages(tester);
      await escrever(tester, 0, RepositorioContaFalso.emailExemplo);
      await escrever(tester, 1, ServicoAutenticacaoFalso.passwordErrada);
      await tocar(tester, botao('Entrar'));
      expect(
        find.text(const ErroConta(FalhaConta.credenciais).texto),
        findsOneWidget,
      );
      expect(find.byType(EcraEntrar), findsOneWidget);
      // O texto fica escolhido: escrever substitui-o.
      final campo = tester.widget<EditableText>(
        find.byType(EditableText).at(1),
      );
      expect(campo.controller.selection.start, 0);
      expect(
        campo.controller.selection.end,
        ServicoAutenticacaoFalso.passwordErrada.length,
      );
    });

    testWidgets('sem internet: avisa e o botão diz «Tentar outra vez»', (
      tester,
    ) async {
      final servico = ServicoAutenticacaoFalso.emMemoria()
        ..falhaSeguinte = FalhaConta.semInternet;
      await pumpDondza(
        tester,
        Rotas.entrar,
        overrides: sessao(perfil: null, servico: servico),
      );
      await settleImages(tester);
      await escrever(tester, 0, RepositorioContaFalso.emailExemplo);
      await escrever(tester, 1, 'marrar-e-nice');
      await tocar(tester, botao('Entrar'));
      expect(
        find.text(const ErroConta(FalhaConta.semInternet).texto),
        findsOneWidget,
      );
      expect(find.text(RepositorioContaFalso.emailExemplo), findsOneWidget);

      await tocarTexto(tester, 'Tentar outra vez');
      expect(find.byType(EcraInicio), findsOneWidget);
    });

    testWidgets('esqueci a password: manda o link e mostra os passos', (
      tester,
    ) async {
      final servico = ServicoAutenticacaoFalso.emMemoria();
      await pumpDondza(
        tester,
        Rotas.entrar,
        overrides: sessao(perfil: null, servico: servico),
      );
      await settleImages(tester);
      await escrever(tester, 0, 'tomas@gmail.com');
      await tocarTexto(tester, 'Esqueci a password');
      expect(find.byType(EcraEsqueciPassword), findsOneWidget);
      // O e-mail já vem escrito.
      expect(find.text('tomas@gmail.com'), findsOneWidget);

      await tocar(tester, botao('Mandar o link'));
      expect(find.byType(EcraVerEmail), findsOneWidget);
      expect(servico.linksPassword, ['tomas@gmail.com']);
      expect(find.text('Toca no link e cria a nova password.'), findsOneWidget);
    });
  });

  group('«Edjo, …!»', () {
    testWidgets('com e-mail: só falta a password', (tester) async {
      await pumpDondza(
        tester,
        Rotas.deNovo,
        overrides: sessao(
          perfil: null,
          ultima: const UltimaConta(
            nome: 'Ana',
            forma: FormaEntrada.email,
            email: RepositorioContaFalso.emailExemplo,
          ),
        ),
      );
      await settleImages(tester);
      expect(find.text('Edjo,\nAna!'), findsOneWidget);
      await escrever(tester, 0, 'marrar-e-nice');
      await tocar(tester, botao('Entrar'));
      expect(find.byType(EcraInicio), findsOneWidget);
    });

    testWidgets('«Usar outra conta» esquece a pessoa e abre Entrar', (
      tester,
    ) async {
      final conta = RepositorioContaFalso.emMemoria(
        null,
        const UltimaConta(nome: 'Ayrton', forma: FormaEntrada.facebook),
      );
      await pumpDondza(tester, Rotas.deNovo, overrides: sessao(conta: conta));
      await settleImages(tester);
      expect(find.text('Continuar com Facebook'), findsOneWidget);

      await tocar(tester, find.bySemanticsLabel('Não és tu? Usar outra conta'));
      expect(find.byType(EcraEntrar), findsOneWidget);
      expect(conta.ultima(), isNull);
    });

    testWidgets('terminar a sessão guarda só o primeiro nome', (tester) async {
      final conta = RepositorioContaFalso.emMemoria(
        RepositorioContaFalso.exemplo,
      );
      await pumpDondza(tester, Rotas.inicio, overrides: sessao(conta: conta));
      await settleImages(tester);
      contentor(tester).read(contaProvider.notifier).sair();
      await settleImages(tester);
      final ultima = conta.ultima()!;
      expect(ultima.nome, 'Ana');
      expect(ultima.forma, RepositorioContaFalso.exemplo.entrada);
    });
  });
}

/// O Facebook sem conta nem nome: a app tem de pedir o nome.
class _RedeSemNome extends ServicoAutenticacaoFalso {
  _RedeSemNome() : super.emMemoria();

  @override
  Future<Sessao?> entrarComRede(RedeSocial rede) async =>
      Sessao(forma: rede.forma);
}
