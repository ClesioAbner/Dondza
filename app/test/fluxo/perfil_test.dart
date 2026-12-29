import 'dart:io';

import 'package:dondza/app/app.dart';
import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/conta/controlador_conta.dart';
import 'package:dondza/core/conta/forma_entrada.dart';
import 'package:dondza/core/conta/perfil.dart';
import 'package:dondza/core/partilha.dart';
import 'package:dondza/features/conta/apagar_conta.dart';
import 'package:dondza/features/entrada/capa_screen.dart';
import 'package:dondza/features/lembretes/sem_permissao_screen.dart';
import 'package:dondza/features/lembretes/servico_lembretes.dart';
import 'package:dondza/features/liga/liga_screen.dart';
import 'package:dondza/features/perfil/data/repositorio_mensagens.dart';
import 'package:dondza/features/perfil/data/repositorio_numeros.dart';
import 'package:dondza/features/perfil/data/seletor_fotografia.dart';
import 'package:dondza/features/perfil/medalhas_screen.dart';
import 'package:dondza/features/perfil/widgets/pedir_classe.dart';
import 'package:dondza/features/progresso/controlador_registo.dart';
import 'package:dondza/features/progresso/data/repositorio_registo.dart';
import 'package:flutter/widgets.dart' show EditableText, Text;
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
  late PartilhaFalsa partilha;
  late RepositorioMensagens mensagens;
  var dadosApagados = false;

  setUp(() {
    servico = ServicoLembretesFalso();
    fotografia = SeletorFotografiaFalso();
    registo = RepositorioRegistoMemoria(diaRelatorio());
    numeros = null;
    partilha = PartilhaFalsa();
    mensagens = RepositorioMensagensFalso(espera: Duration.zero);
    dadosApagados = false;
  });

  Future<void> abrir(
    WidgetTester tester,
    String rota, {
    Perfil perfil = ayrton,

    /// Com uma fotografia do disco no ecrã, não se espera pelas imagens.
    bool esperarImagens = true,
  }) async {
    await pumpDondza(
      tester,
      rota,
      overrides: [
        ...sessao(perfil: perfil),
        repositorioRegistoProvider.overrideWithValue(registo),
        seletorFotografiaProvider.overrideWithValue(fotografia),
        partilhaProvider.overrideWithValue(partilha),
        repositorioMensagensProvider.overrideWithValue(mensagens),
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
    if (esperarImagens) await settleImages(tester);
  }

  ProviderContainer contentor(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(DondzaApp)));

  Perfil perfilAtual(WidgetTester tester) =>
      contentor(tester).read(contaProvider).perfil!;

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
      expect(find.text('10.ª classe, Maputo\nE. S. Josina Machel'), findsOne);
      expect(find.text('520'), findsOneWidget);
      expect(find.text('12.º'), findsOneWidget);
      expect(find.text('na liga'), findsOneWidget);
      expect(find.text('Duelista'), findsOneWidget);
      expect(find.text('Vê quem está à tua frente'), findsOneWidget);
    });

    testWidgets('com classe, o Perfil não a pede', (tester) async {
      await abrir(tester, Rotas.perfil);
      expect(find.byType(PedirClasse), findsNothing);
    });

    testWidgets('sem classe, o cartão pede-a e guarda a escolha', (
      tester,
    ) async {
      await abrir(
        tester,
        Rotas.perfil,
        perfil: const Perfil(nome: 'Tomás Cossa'),
      );
      expect(find.text('Qual é a tua classe?'), findsOneWidget);

      await tocarTexto(tester, 'Qual é a tua classe?');
      expect(find.text('Em que classe estás?'), findsOneWidget);
      await tocarTexto(tester, '11.ª');
      await tocarTexto(tester, 'Guardar');

      expect(perfilAtual(tester).classe, '11.ª classe');
      expect(find.byType(PedirClasse), findsNothing);
    });

    testWidgets('as ligações: Definições, medalhas, Liga e Relatório', (
      tester,
    ) async {
      await abrir(tester, Rotas.perfil);
      await tocar(tester, find.bySemanticsLabel(RegExp('^Definições, ')));
      expect(find.text('Meta diária'), findsOneWidget);
      await tocar(tester, find.bySemanticsLabel('Voltar'));

      await tocar(tester, find.bySemanticsLabel('Ver todas as medalhas'));
      expect(find.byType(EcraMedalhas), findsOneWidget);
      GoRouter.of(tester.element(find.byType(EcraMedalhas))).pop();
      await esperar(tester);

      // A Liga tem a seta para voltar ao Perfil.
      await tocarTexto(tester, 'Liga');
      expect(find.byType(EcraLiga), findsOneWidget);
      await tocar(tester, find.bySemanticsLabel('Voltar'));
      expect(find.byType(EcraLiga), findsNothing);
      expect(find.text('Vê quem está à tua frente'), findsOneWidget);

      await tocarTexto(tester, 'Relatório do dia');
      expect(find.text('110%'), findsOneWidget);
      expect(find.text('Muito bem'), findsOneWidget);
      expect(find.text('Praticar mais'), findsOneWidget);
      await tocarTexto(tester, 'Ver a semana');
      expect(find.textContaining('esta semana'), findsOneWidget);
    });

    testWidgets('conta nova: nome comprido, sem escola, foto nem medalhas', (
      tester,
    ) async {
      numeros = NumerosContaNova();
      await abrir(tester, Rotas.perfil, perfil: contaNova);
      expect(tester.takeException(), isNull);
      // O nome fica em duas linhas, no máximo.
      final nome = tester.widget<Text>(find.text(contaNova.nome));
      expect(nome.maxLines, 2);
      // Sem classe, cidade nem escola, a linha por baixo do nome desaparece.
      expect(find.textContaining('classe,'), findsNothing);
      expect(find.textContaining('E. S.'), findsNothing);
      // Sem medalhas: as quatro primeiras, a cinzento e ditas «por ganhar».
      expect(find.bySemanticsLabel('Campeão, por ganhar'), findsOne);
      expect(find.bySemanticsLabel('Contas, por ganhar'), findsOne);
      expect(find.text('Sala cheia'), findsNothing);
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
      await tocarTexto(tester, 'Editar');

      await tester.enterText(find.bySemanticsLabel('Nome'), 'Ayrton Sitoe');
      await tester.enterText(find.bySemanticsLabel('Escola (opcional)'), ' ');
      await tester.pump();
      await tocarTexto(tester, 'Classe');
      expect(find.text('Em que classe estás?'), findsOneWidget);
      await tocarTexto(tester, '12.ª');
      await tocarTexto(tester, 'Guardar');
      expect(find.text('12.ª'), findsOneWidget);
      await tocarSemImagens(tester, 'Mudar fotografia');
      expect(fotografia.aberturas, 1);

      await tocarSemImagens(tester, 'Guardar alterações');
      expect(find.text('Ayrton Sitoe'), findsOneWidget);
      expect(find.text('12.ª classe, Maputo'), findsOneWidget);
      final perfil = perfilAtual(tester);
      expect(perfil.escola, isNull);
      expect(perfil.classe, '12.ª classe');
      expect(perfil.fotografia, foto);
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
      expect(perfilAtual(tester).nome, 'Ayrton Macamo');
      expect(perfilAtual(tester).fotografia, isNull);
    });

    testWidgets('a fotografia antiga só se apaga depois de guardar', (
      tester,
    ) async {
      // Só interessa que ficheiros se apagam: não precisam de existir.
      const antiga = '/dados/perfil-1.jpg';
      const nova = '/dados/perfil-2.jpg';
      fotografia.caminho = nova;
      await abrir(
        tester,
        Rotas.editarPerfil,
        perfil: ayrton.copyWith(fotografia: antiga),
        esperarImagens: false,
      );

      // Escolher e sair sem guardar: a nova apaga-se, a antiga fica.
      await tocarSemImagens(tester, 'Mudar fotografia');
      await tester.tap(find.bySemanticsLabel('Voltar'));
      await esperar(tester);
      expect(fotografia.apagadas, [nova]);
      expect(perfilAtual(tester).fotografia, antiga);
    });

    testWidgets('guardar com outra fotografia apaga a antiga', (tester) async {
      // Só interessa que ficheiros se apagam: não precisam de existir.
      const antiga = '/dados/perfil-1.jpg';
      const nova = '/dados/perfil-2.jpg';
      fotografia.caminho = nova;
      await abrir(
        tester,
        Rotas.editarPerfil,
        perfil: ayrton.copyWith(fotografia: antiga),
        esperarImagens: false,
      );
      await tocarSemImagens(tester, 'Mudar fotografia');
      await tocarSemImagens(tester, 'Guardar alterações');
      expect(perfilAtual(tester).fotografia, nova);
      expect(fotografia.apagadas, [antiga]);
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
      expect(perfilAtual(tester).metaDiaria, 20);

      // Tocar na linha do Lembrete muda a hora.
      await tocarTexto(tester, 'Lembrete');
      await tocarTexto(tester, '20:00');
      await tocarTexto(tester, 'Guardar');
      expect(find.text('Todos os dias às 20:00'), findsOneWidget);
      expect(perfilAtual(tester).horaLembrete, 20);
      // O lembrete estava ligado: passa a avisar às 20:00.
      expect(servico.horaAgendada, 20);
    });

    Finder interruptor(String nome) =>
        find.bySemanticsLabel(RegExp('^$nome, (Ligado|Desligado)\$'));

    testWidgets('lembrete: desligar, ligar e recusar a licença', (
      tester,
    ) async {
      servico.horaAgendada = 18;
      await abrir(tester, Rotas.definicoes);
      final lembrete = interruptor('Lembrete');

      await tocar(tester, lembrete);
      expect(perfilAtual(tester).lembrete, isFalse);
      expect(servico.horaAgendada, isNull);
      expect(find.bySemanticsLabel('Lembrete, Desligado'), findsOne);

      await tocar(tester, lembrete);
      expect(perfilAtual(tester).lembrete, isTrue);
      expect(servico.horaAgendada, 18);

      // A licença foi tirada nas definições do Android e o aluno recusa-a.
      await tocar(tester, lembrete);
      servico
        ..permitido = false
        ..deixa = false;
      await tocar(tester, lembrete);
      expect(find.byType(EcraSemPermissao), findsOneWidget);
      expect(perfilAtual(tester).lembrete, isFalse);
    });

    testWidgets('sem licença, os dois aparecem desligados; ligar pede-a', (
      tester,
    ) async {
      servico = ServicoLembretesFalso(permitido: false);
      await abrir(tester, Rotas.definicoes);
      expect(find.bySemanticsLabel('Lembrete, Desligado'), findsOne);
      expect(find.bySemanticsLabel('Desafios dos amigos, Desligado'), findsOne);

      await tocar(tester, interruptor('Desafios dos amigos'));
      expect(servico.permitido, isTrue);
      expect(perfilAtual(tester).avisosDesafios, isTrue);
      expect(find.bySemanticsLabel('Desafios dos amigos, Ligado'), findsOne);
      // O lembrete já estava ligado no perfil: com a licença, passa a avisar.
      expect(find.bySemanticsLabel('Lembrete, Ligado'), findsOne);
      expect(servico.horaAgendada, 18);
    });

    testWidgets('desafios dos amigos: desligar e voltar a ligar', (
      tester,
    ) async {
      await abrir(tester, Rotas.definicoes);
      await tocar(tester, interruptor('Desafios dos amigos'));
      expect(perfilAtual(tester).avisosDesafios, isFalse);
      expect(find.bySemanticsLabel('Desafios dos amigos, Desligado'), findsOne);
      await tocar(tester, interruptor('Desafios dos amigos'));
      expect(perfilAtual(tester).avisosDesafios, isTrue);
    });

    testWidgets('terminar sessão pergunta antes e leva à Capa', (tester) async {
      await abrir(tester, Rotas.definicoes);
      await tocarTexto(tester, 'Terminar sessão');
      expect(find.text('Terminar sessão?'), findsOneWidget);
      expect(find.textContaining('entra outra vez com Google'), findsOneWidget);
      await tocarTexto(tester, 'Cancelar');
      expect(find.text('Terminar sessão?'), findsNothing);
      expect(contentor(tester).read(contaProvider).entrou, isTrue);

      await tocarTexto(tester, 'Terminar sessão');
      await tocarTexto(tester, 'Terminar sessão');
      expect(find.byType(EcraCapa), findsOneWidget);
      expect(contentor(tester).read(contaProvider).entrou, isFalse);
    });

    testWidgets('«Entras com» mostra como entrou', (tester) async {
      await abrir(
        tester,
        Rotas.definicoes,
        perfil: ayrton.copyWith(entrada: FormaEntrada.facebook),
      );
      expect(find.text('Facebook'), findsOneWidget);
      expect(find.text('Google'), findsNothing);
    });

    testWidgets('os grupos Marrar, Conta, Ajuda e Sobre, sem o Tema', (
      tester,
    ) async {
      await abrir(tester, Rotas.definicoes);
      for (final texto in [
        'Marrar',
        'Meta diária',
        'Lembrete',
        'Todos os dias às 18:00',
        'Desafios dos amigos',
        'Avisar quando te desafiarem',
        'Conta',
        'Entras com',
        'Google',
        'Privacidade e dados',
        'Ajuda',
        'Reportar um problema',
        'Dar uma sugestão',
        'Sobre',
        'Partilhar a app',
        'Avaliar a app',
        'Termos',
        'Política de privacidade',
      ]) {
        expect(find.text(texto), findsOneWidget, reason: texto);
      }
      // Sem modo escuro ainda, o grupo «Tema» fica escondido.
      expect(find.text('Tema'), findsNothing);
      for (final grupo in ['Marrar', 'Conta', 'Ajuda', 'Sobre']) {
        expect(
          tester.getSemantics(find.text(grupo)),
          isSemantics(label: grupo, isHeader: true),
          reason: grupo,
        );
      }
      expect(find.bySemanticsLabel('Meta diária, 10 perguntas'), findsOne);
    });

    testWidgets('reportar um problema: escrever, enviar e o obrigado', (
      tester,
    ) async {
      await abrir(tester, Rotas.definicoes);
      await tocarTexto(tester, 'Reportar um problema');
      expect(find.text('O que correu mal?'), findsOneWidget);
      // Sem nada escrito, não se envia.
      await tocarTexto(tester, 'Enviar');
      expect(find.text('O que correu mal?'), findsOneWidget);

      await tester.enterText(find.byType(EditableText), '  A foto não abre  ');
      await tester.pump();
      // Sem esperar pelas imagens: o obrigado só fica 4 s no ecrã.
      await tocarSemImagens(tester, 'Enviar');
      expect(
        find.text('Diz-nos o que aconteceu e em que ecrã estavas.'),
        findsNothing,
      );
      expect(find.text('Obrigado! Recebemos a tua mensagem.'), findsOneWidget);
      expect((mensagens as RepositorioMensagensFalso).enviadas, [
        (tipo: TipoMensagem.problema, texto: 'A foto não abre'),
      ]);
    });

    testWidgets('dar uma sugestão sem rede: a folha fica e diz porquê', (
      tester,
    ) async {
      mensagens = _MensagensSemRede();
      await abrir(tester, Rotas.definicoes);
      await tocarTexto(tester, 'Dar uma sugestão');
      await tester.enterText(find.byType(EditableText), 'Mais mapas');
      await tester.pump();
      await tocarTexto(tester, 'Enviar');
      expect(find.text('Sem ligação. Tenta outra vez.'), findsOneWidget);
      expect(find.text('Dar uma sugestão'), findsWidgets);
      expect(find.text('Obrigado! Recebemos a tua mensagem.'), findsNothing);
    });

    testWidgets('partilhar a app e avaliar a app', (tester) async {
      await abrir(tester, Rotas.definicoes);
      await tocarTexto(tester, 'Partilhar a app');
      expect(partilha.partilhados.single.texto, contains(Partilha.linkLoja));
      expect(partilha.partilhados.single.noWhatsApp, isFalse);

      await tocarTexto(tester, 'Avaliar a app');
      expect(partilha.lojaAberta, 1);
    });
  });

  group('apagar a conta', () {
    testWidgets('«Cancelar» volta às Definições sem apagar', (tester) async {
      await abrir(tester, Rotas.definicoes);
      await tocarTexto(tester, 'Apagar conta');
      expect(find.text('Apagar a tua conta?'), findsOneWidget);
      await tocarTexto(tester, 'Cancelar');
      expect(find.text('Meta diária'), findsOneWidget);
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
      expect(contentor(tester).read(contaProvider).entrou, isFalse);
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
      await tocarTexto(tester, 'Lembrete');
      expect(tester.takeException(), isNull);
      await tocarTexto(tester, 'Guardar');
      await tocarTexto(tester, 'Apagar conta');
      await tocarTexto(tester, 'Apagar definitivamente');
      expect(find.text('Conta apagada'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a folha de reportar um problema', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await abrir(tester, Rotas.definicoes);
      await tocarTexto(tester, 'Reportar um problema');
      expect(find.text('O que correu mal?'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

/// Sem rede: enviar falha sempre.
class _MensagensSemRede implements RepositorioMensagens {
  @override
  Future<void> enviar(TipoMensagem tipo, String texto) async =>
      throw Exception('Sem rede');
}
