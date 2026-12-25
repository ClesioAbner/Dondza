import 'dart:io';

import 'package:dondza/app/app.dart';
import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/account/controlador_conta.dart';
import 'package:dondza/core/account/perfil.dart';
import 'package:dondza/features/conta/apagar_conta.dart';
import 'package:dondza/features/conta/login_screen.dart';
import 'package:dondza/features/entrada/capa_screen.dart';
import 'package:dondza/features/league/r01_ranking_screen.dart';
import 'package:dondza/features/lembretes/sem_permissao_screen.dart';
import 'package:dondza/features/lembretes/servico_lembretes.dart';
import 'package:dondza/features/perfil/data/repositorio_numeros.dart';
import 'package:dondza/features/perfil/data/seletor_fotografia.dart';
import 'package:dondza/features/profile/e22_medalhas_screen.dart';
import 'package:dondza/features/progresso/controlador_registo.dart';
import 'package:dondza/features/progresso/data/repositorio_registo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/dados_caminho.dart';
import '../support/dados_perfil.dart';
import '../support/sessao.dart';

/// Perfil e conta (fluxo 6): Perfil → EditarPerfil / Definições /
/// Relatório, terminar sessão e apagar a conta.
void main() {
  setUpAll(loadAppFonts);

  late ServicoLembretesFalso servico;
  late SeletorFotografiaFalso fotografia;
  late RepositorioRegistoMemoria registo;
  late RepositorioNumeros? numeros;
  var dadosApagados = false;

  setUp(() {
    servico = ServicoLembretesFalso();
    fotografia = SeletorFotografiaFalso();
    registo = RepositorioRegistoMemoria(diaRelatorio());
    numeros = null;
    dadosApagados = false;
  });

  Future<void> abrir(
    WidgetTester tester,
    String rota, {
    Perfil perfil = ayrton,
  }) async {
    await pumpDondza(
      tester,
      rota,
      overrides: [
        ...sessao(profile: perfil),
        repositorioRegistoProvider.overrideWithValue(registo),
        seletorFotografiaProvider.overrideWithValue(fotografia),
        ?switch (numeros) {
          final numeros? => repositorioNumerosProvider.overrideWithValue(
            numeros,
          ),
          null => null,
        },
        ...lembretes(servico),
        // Como as preferências da app: apagar deixa o registo vazio.
        apagarDadosProvider.overrideWithValue(() async {
          dadosApagados = true;
          await registo.guardar(const []);
        }),
      ],
    );
    await settleImages(tester);
  }

  ProviderContainer contentor(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(DondzaApp)));

  Perfil perfilAtual(WidgetTester tester) =>
      contentor(tester).read(contaProvider).profile!;

  Future<void> tocar(WidgetTester tester, Finder alvo) async {
    await tester.ensureVisible(alvo.last);
    await tester.pump();
    await tester.tap(alvo.last);
    await esperar(tester);
    await settleImages(tester);
  }

  Future<void> tocarTexto(WidgetTester tester, String texto) =>
      tocar(tester, find.text(texto));

  /// Sem esperar pelas imagens: uma fotografia lida do disco não fica pronta
  /// dentro do relógio falso dos testes.
  Future<void> tocarSemImagens(WidgetTester tester, String texto) async {
    await tester.tap(find.text(texto).last);
    await esperar(tester);
  }

  group('Perfil', () {
    testWidgets('mostra o aluno, os números e as medalhas', (tester) async {
      await abrir(tester, Rotas.perfil);
      expect(find.text('Ayrton Macamo'), findsOneWidget);
      expect(find.text('10ª classe · Maputo\nE. S. Josina Machel'), findsOne);
      expect(find.text('520'), findsOneWidget);
      expect(find.text('12.º lugar esta semana'), findsOneWidget);
      expect(find.text('Duelista'), findsOneWidget);
    });

    testWidgets('as ligações: Definições, medalhas, Liga e Relatório', (
      tester,
    ) async {
      await abrir(tester, Rotas.perfil);
      await tocar(tester, find.bySemanticsLabel('Definições'));
      expect(find.text('Hora do lembrete'), findsOneWidget);
      await tocar(tester, find.bySemanticsLabel('Voltar'));

      await tocar(tester, find.bySemanticsLabel('Ver todas as medalhas'));
      expect(find.byType(EcraMedalhas), findsOneWidget);
      GoRouter.of(tester.element(find.byType(EcraMedalhas))).pop();
      await esperar(tester);

      await tocarTexto(tester, 'Liga');
      expect(find.byType(EcraRanking), findsOneWidget);
      GoRouter.of(tester.element(find.byType(EcraRanking))).pop();
      await esperar(tester);

      await tocarTexto(tester, 'Relatório do dia');
      expect(find.text('110%'), findsOneWidget);
      expect(find.text('Muito bem'), findsOneWidget);
      expect(find.text('Praticar mais'), findsOneWidget);
      await tocarTexto(tester, 'Ver a semana');
      expect(find.text('Perguntas por dia'), findsOneWidget);
    });

    testWidgets('os números falham → «Tentar outra vez»', (tester) async {
      final falham = NumerosFalham();
      numeros = falham;
      await abrir(tester, Rotas.perfil);
      expect(find.text('Tentar outra vez'), findsOneWidget);
      await tocarTexto(tester, 'Tentar outra vez');
      expect(falham.pedidos, 2);
    });
  });

  group('EditarPerfil', () {
    testWidgets('nome, escola apagada, classe e fotografia → Guardar', (
      tester,
    ) async {
      // Uma imagem que existe: a cópia que o Android guardaria.
      final foto = File('assets/img/s_estudo.jpg').absolute.path;
      fotografia.caminho = foto;
      await abrir(tester, Rotas.perfil);
      await tocarTexto(tester, 'Editar perfil');

      await tester.enterText(find.bySemanticsLabel('Nome'), 'Ayrton Sitoe');
      await tester.enterText(find.bySemanticsLabel('Escola (opcional)'), ' ');
      await tester.pump();
      await tocarTexto(tester, 'Classe');
      expect(find.text('Em que classe estás?'), findsOneWidget);
      await tocarTexto(tester, '12ª');
      await tocarTexto(tester, 'Guardar');
      expect(find.text('12ª'), findsOneWidget);
      await tocarSemImagens(tester, 'Mudar fotografia');
      expect(fotografia.aberturas, 1);

      await tocarSemImagens(tester, 'Guardar alterações');
      expect(find.text('Ayrton Sitoe'), findsOneWidget);
      expect(find.text('12ª classe · Maputo'), findsOneWidget);
      final perfil = perfilAtual(tester);
      expect(perfil.school, isNull);
      expect(perfil.grade, '12ª classe');
      expect(perfil.photoPath, foto);
    });

    testWidgets('sem nome não se pode guardar; voltar não muda nada', (
      tester,
    ) async {
      await abrir(tester, Rotas.editarPerfil);
      await tester.enterText(find.bySemanticsLabel('Nome'), '  ');
      await tester.pump();
      await tocarTexto(tester, 'Guardar alterações');
      expect(find.text('Mudar fotografia'), findsOneWidget);

      // Fechar a fotografia sem escolher não muda nada.
      await tocarTexto(tester, 'Mudar fotografia');
      await tocar(tester, find.bySemanticsLabel('Voltar'));
      expect(perfilAtual(tester).name, 'Ayrton Macamo');
      expect(perfilAtual(tester).photoPath, isNull);
    });
  });

  group('Definições', () {
    testWidgets('meta diária e hora do lembrete', (tester) async {
      await abrir(tester, Rotas.definicoes);
      expect(find.text('10 perguntas'), findsOneWidget);
      await tocarTexto(tester, 'Meta diária');
      await tocarTexto(tester, '20');
      await tocarTexto(tester, 'Guardar');
      expect(find.text('20 perguntas'), findsOneWidget);
      expect(perfilAtual(tester).dailyQuestions, 20);

      await tocarTexto(tester, 'Hora do lembrete');
      await tocarTexto(tester, '20:00');
      await tocarTexto(tester, 'Guardar');
      expect(find.text('20:00'), findsOneWidget);
      expect(perfilAtual(tester).reminderHour, 20);
      // O lembrete estava ligado: passa a avisar às 20:00.
      expect(servico.horaAgendada, 20);
    });

    testWidgets('notificações: desligar, ligar e recusar a licença', (
      tester,
    ) async {
      servico.horaAgendada = 18;
      await abrir(tester, Rotas.definicoes);
      final interruptor = find.bySemanticsLabel(RegExp('^Notificações'));

      await tocar(tester, interruptor);
      expect(perfilAtual(tester).reminder, isFalse);
      expect(servico.horaAgendada, isNull);
      expect(find.bySemanticsLabel('Notificações, Desligado'), findsOne);

      await tocar(tester, interruptor);
      expect(perfilAtual(tester).reminder, isTrue);
      expect(servico.horaAgendada, 18);

      await tocar(tester, interruptor);
      servico.deixa = false;
      await tocar(tester, interruptor);
      expect(find.byType(EcraSemPermissao), findsOneWidget);
      expect(perfilAtual(tester).reminder, isFalse);
    });

    testWidgets('terminar sessão leva ao Login', (tester) async {
      await abrir(tester, Rotas.definicoes);
      await tocarTexto(tester, 'Terminar sessão');
      expect(find.byType(EcraLogin), findsOneWidget);
      expect(contentor(tester).read(contaProvider).signedIn, isFalse);
    });
  });

  group('apagar a conta', () {
    testWidgets('«Cancelar» volta às Definições sem apagar', (tester) async {
      await abrir(tester, Rotas.definicoes);
      await tocarTexto(tester, 'Apagar conta');
      expect(find.text('Apagar a tua conta?'), findsOneWidget);
      await tocarTexto(tester, 'Cancelar');
      expect(find.text('Hora do lembrete'), findsOneWidget);
      expect(dadosApagados, isFalse);
    });

    testWidgets('apaga tudo, mostra ContaApagada e «Fechar» vai à Capa', (
      tester,
    ) async {
      servico.horaAgendada = 18;
      await abrir(tester, Rotas.definicoes);
      expect(contentor(tester).read(registoProvider), isNotEmpty);

      await tocarTexto(tester, 'Apagar conta');
      await tocarTexto(tester, 'Apagar definitivamente');
      expect(find.text('Conta apagada'), findsOneWidget);
      expect(dadosApagados, isTrue);
      expect(servico.horaAgendada, isNull);
      expect(contentor(tester).read(contaProvider).signedIn, isFalse);
      // O registo voltou a ler o que ficou guardado: nada.
      expect(contentor(tester).read(registoProvider), isEmpty);

      await tocarTexto(tester, 'Fechar');
      expect(find.byType(EcraCapa), findsOneWidget);
    });
  });

  group('letra a 200 %', () {
    for (final rota in [
      Rotas.perfil,
      Rotas.editarPerfil,
      Rotas.definicoes,
      Rotas.relatorio,
      Rotas.apagarConta,
    ]) {
      testWidgets(rota, (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await abrir(tester, rota);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a folha da classe', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await abrir(tester, Rotas.editarPerfil);
      await tocarTexto(tester, 'Classe');
      expect(tester.takeException(), isNull);
      await tocarTexto(tester, 'Guardar');
      expect(tester.takeException(), isNull);
    });

    testWidgets('a folha da hora e ContaApagada', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await abrir(tester, Rotas.definicoes);
      await tocarTexto(tester, 'Hora do lembrete');
      expect(tester.takeException(), isNull);
      await tocarTexto(tester, 'Guardar');
      await tocarTexto(tester, 'Apagar conta');
      await tocarTexto(tester, 'Apagar definitivamente');
      expect(find.text('Conta apagada'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
