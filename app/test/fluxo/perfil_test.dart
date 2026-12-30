import 'dart:io';

import 'package:dondza/app/app.dart';
import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/apoio.dart';
import 'package:dondza/core/conta/controlador_conta.dart';
import 'package:dondza/core/conta/forma_entrada.dart';
import 'package:dondza/core/conta/perfil.dart';
import 'package:dondza/core/conta/repositorio_conta.dart';
import 'package:dondza/core/partilha.dart';
import 'package:dondza/design/design.dart';
import 'package:dondza/features/conta/apagar_conta.dart';
import 'package:dondza/features/conta/codigo_screen.dart';
import 'package:dondza/features/entrada/capa_screen.dart';
import 'package:dondza/features/lembretes/sem_permissao_screen.dart';
import 'package:dondza/features/lembretes/servico_lembretes.dart';
import 'package:dondza/features/perfil/apagar_conta_screen.dart';
import 'package:dondza/features/perfil/avatar_screen.dart';
import 'package:dondza/features/perfil/data/repositorio_mensagens.dart';
import 'package:dondza/features/perfil/data/repositorio_numeros.dart';
import 'package:dondza/features/perfil/data/seletor_fotografia.dart';
import 'package:dondza/features/progresso/controlador_registo.dart';
import 'package:dondza/features/progresso/data/repositorio_registo.dart';
import 'package:flutter/widgets.dart' show EditableText, Text;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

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
    List<Override> mais = const [],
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
        ...mais,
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
    testWidgets('mostra o aluno, os três números e as ligações', (
      tester,
    ) async {
      await abrir(tester, Rotas.perfil, mais: comPassos(10));
      expect(find.text('Ayrton Macamo'), findsOneWidget);
      expect(find.text('10.ª classe, Maputo\nE. S. Josina Machel'), findsOne);
      expect(find.text('7'), findsOneWidget);
      expect(find.text('dias seguidos'), findsOneWidget);
      expect(find.text('10'), findsOneWidget);
      expect(find.text('passos feitos'), findsOneWidget);
      expect(find.text('9'), findsOneWidget);
      expect(find.text('batalhas ganhas'), findsOneWidget);
      // A Liga e as medalhas saíram do Perfil (o fluxo novo não as tem).
      expect(find.text('Vê quem está à tua frente'), findsNothing);
      expect(find.text('Relatório do dia'), findsOneWidget);
      expect(find.text('Fala connosco'), findsOneWidget);
    });

    testWidgets('«Notas do mês» só com duas disciplinas com nota', (
      tester,
    ) async {
      await abrir(tester, Rotas.perfil);
      expect(find.text('Notas do mês'), findsNothing);

      registo = RepositorioRegistoMemoria(registoBoletim());
      await abrir(tester, Rotas.perfil);
      expect(find.text('Notas do mês'), findsOneWidget);
      expect(find.text('A melhor'), findsOneWidget);
      expect(find.text('A precisar de ti'), findsOneWidget);
    });

    testWidgets('as ligações: Definições, Relatório e Ajuda', (tester) async {
      // Com passos, «Ver a semana» abre o Progresso com os números.
      await abrir(tester, Rotas.perfil, mais: comPassos(10));
      await tocar(tester, find.bySemanticsLabel(RegExp('^Definições, ')));
      expect(find.text('Meta diária'), findsOneWidget);
      await tocar(tester, find.bySemanticsLabel('Voltar'));

      await tocarTexto(tester, 'Relatório do dia');
      expect(find.text('110%'), findsOneWidget);
      expect(find.text('Muito bem'), findsOneWidget);
      expect(find.text('Praticar mais'), findsOneWidget);
      await tocarTexto(tester, 'Ver a semana');
      expect(find.textContaining('esta semana'), findsOneWidget);
    });

    testWidgets('«Ajuda» abre um e-mail para o apoio', (tester) async {
      await abrir(tester, Rotas.perfil);
      await tocarTexto(tester, 'Ajuda');
      expect(partilha.emails.single.para, Apoio.email);
      expect(partilha.emails.single.assunto, Apoio.assuntoAjuda);
    });

    testWidgets('tocar no avatar abre «O teu avatar»', (tester) async {
      await abrir(tester, Rotas.perfil);
      await tocar(tester, find.bySemanticsLabel('Mudar o avatar'));
      expect(find.byType(EcraAvatar), findsOneWidget);
    });

    testWidgets('conta nova: nome comprido, sem escola nem foto', (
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
      expect(find.text('dias seguidos'), findsOneWidget);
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
    Finder guardar() => find.widgetWithText(Botao, 'Guardar');
    bool guardarActivo(WidgetTester tester) =>
        tester.widget<Botao>(guardar()).onTap != null;

    testWidgets('nome, escola apagada, classe e fotografia → Guardar', (
      tester,
    ) async {
      // Uma imagem que existe: a cópia que o Android guardaria.
      final foto = File('assets/img/s_estudo.jpg').absolute.path;
      fotografia.caminho = foto;
      await abrir(tester, Rotas.perfil);
      await tocarTexto(tester, 'Editar');
      expect(guardarActivo(tester), isFalse);

      await tester.enterText(find.bySemanticsLabel('Nome'), 'Ayrton Sitoe');
      await tester.enterText(find.bySemanticsLabel('Escola'), ' ');
      await tester.pump();
      expect(guardarActivo(tester), isTrue);
      await tocar(tester, find.bySemanticsLabel(RegExp('^Classe: ')));
      expect(find.text('Em que classe estás?'), findsOneWidget);
      await tocarTexto(tester, '12.ª classe');
      await tocar(tester, guardar());
      expect(find.text('12.ª classe'), findsOneWidget);
      await tocarSemImagens(tester, 'Usar uma fotografia');
      expect(fotografia.aberturas, 1);

      await tester.tap(guardar());
      await esperar(tester);
      expect(find.text('Ayrton Sitoe'), findsOneWidget);
      final perfil = perfilAtual(tester);
      expect(perfil.escola, isNull);
      expect(perfil.classe, '12.ª classe');
      expect(perfil.fotografia, foto);
    });

    testWidgets('«Guardar» só acende quando algo muda e o nome serve', (
      tester,
    ) async {
      await abrir(tester, Rotas.editarPerfil);
      expect(guardarActivo(tester), isFalse);
      await tester.enterText(find.bySemanticsLabel('Nome'), '  ');
      await tester.pump();
      expect(guardarActivo(tester), isFalse);
      await tester.enterText(find.bySemanticsLabel('Nome'), 'Ayrton Macamo');
      await tester.pump();
      expect(guardarActivo(tester), isFalse);
    });

    testWidgets('sair com alterações pergunta primeiro', (tester) async {
      await abrir(tester, Rotas.perfil);
      await tocarTexto(tester, 'Editar');
      await tester.enterText(find.bySemanticsLabel('Nome'), 'Ayrton Sitoe');
      await tester.pump();
      await tocar(tester, find.bySemanticsLabel('Voltar'));
      expect(find.text('Sair sem guardar?'), findsOneWidget);
      await tocarTexto(tester, 'Continuar a editar');
      expect(find.text('Editar perfil'), findsOneWidget);

      await tocar(tester, find.bySemanticsLabel('Voltar'));
      await tocarTexto(tester, 'Sair sem guardar');
      expect(find.text('Editar perfil'), findsNothing);
      expect(perfilAtual(tester).nome, 'Ayrton Macamo');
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
      await tocarSemImagens(tester, 'Usar uma fotografia');
      await tester.tap(find.bySemanticsLabel('Voltar'));
      await esperar(tester);
      await tocarSemImagens(tester, 'Sair sem guardar');
      expect(fotografia.apagadas, [nova]);
      expect(perfilAtual(tester).fotografia, antiga);
    });

    testWidgets('guardar com outra fotografia apaga a antiga', (tester) async {
      const antiga = '/dados/perfil-1.jpg';
      const nova = '/dados/perfil-2.jpg';
      fotografia.caminho = nova;
      await abrir(
        tester,
        Rotas.editarPerfil,
        perfil: ayrton.copyWith(fotografia: antiga),
        esperarImagens: false,
      );
      await tocarSemImagens(tester, 'Usar uma fotografia');
      await tester.tap(guardar());
      await esperar(tester);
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
        'Privacidade e termos',
        'Ajuda',
        'Reportar um problema',
        'Dar uma sugestão',
        'Sobre',
        'Partilhar a app',
        'Avaliar a app',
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
    testWidgets('«Ficar com a conta» volta sem apagar', (tester) async {
      await abrir(tester, Rotas.definicoes);
      await tocarTexto(tester, 'Apagar conta');
      expect(find.text('Apagar a conta'), findsOneWidget);
      await tocarTexto(tester, 'Ficar com a conta');
      expect(find.text('Meta diária'), findsOneWidget);
      expect(dadosApagados, isFalse);
    });

    testWidgets('a tabela tem os números da pessoa, sem os zeros', (
      tester,
    ) async {
      await abrir(tester, Rotas.apagarConta, mais: comPassos(10));
      expect(find.text('Passos feitos'), findsOneWidget);
      expect(find.text('Batalhas ganhas'), findsOneWidget);
      expect(find.text('Amigos'), findsOneWidget);
      // Sem documentos enviados: a linha não aparece.
      expect(find.text('Documentos'), findsNothing);
    });

    testWidgets('entra outra vez, apaga tudo e volta à Capa', (tester) async {
      servico.horaAgendada = 18;
      // A conta de exemplo entrou com o Google: o Google dá a mesma conta.
      await abrir(
        tester,
        Rotas.definicoes,
        perfil: RepositorioContaFalso.exemplo,
      );
      expect(contentor(tester).read(registoProvider), isNotEmpty);

      await tocarTexto(tester, 'Apagar conta');
      // Pede a conta Google outra vez, sem folha.
      await tocarSemImagens(tester, 'Apagar a minha conta');
      expect(find.byType(EcraCapa), findsOneWidget);
      expect(find.text(EcraApagarConta.apagada), findsOneWidget);
      expect(dadosApagados, isTrue);
      expect(servico.horaAgendada, isNull);
      expect(contentor(tester).read(contaProvider).entrou, isFalse);
      // O registo voltou a ler o que ficou guardado: nada.
      expect(contentor(tester).read(registoProvider), isEmpty);
    });

    testWidgets('outra conta Google não apaga', (tester) async {
      // O Ayrton entrou com o Google, mas o Google dá a conta da Ana.
      await abrir(tester, Rotas.apagarConta);
      await tocarSemImagens(tester, 'Apagar a minha conta');
      expect(find.text('Essa não é a conta com que entraste.'), findsOneWidget);
      expect(dadosApagados, isFalse);
    });

    testWidgets('com e-mail, pede o código antes de apagar', (tester) async {
      await abrir(
        tester,
        Rotas.apagarConta,
        perfil: ayrton.copyWith(entrada: FormaEntrada.email),
      );
      await tocarSemImagens(tester, 'Apagar a minha conta');
      expect(find.text('Confirma que és tu'), findsOneWidget);
      await tester.enterText(
        find.byType(EditableText),
        RepositorioContaFalso.codigoErrado,
      );
      await esperar(tester);
      expect(find.text(EcraCodigo.avisoErrado), findsOneWidget);
      expect(dadosApagados, isFalse);

      await tester.enterText(find.byType(EditableText), '123456');
      await esperar(tester);
      await settleImages(tester);
      expect(find.byType(EcraCapa), findsOneWidget);
      expect(dadosApagados, isTrue);
    });

    testWidgets('sem rede não apaga nem finge que apagou', (tester) async {
      await pumpDondza(
        tester,
        Rotas.apagarConta,
        overrides: [
          ...sessao(conta: _ContaQueNaoApaga(RepositorioContaFalso.exemplo)),
          apagarDadosProvider.overrideWithValue(() async {
            dadosApagados = true;
          }),
        ],
      );
      await settleImages(tester);
      await tocarSemImagens(tester, 'Apagar a minha conta');
      expect(find.text(EcraApagarConta.semRede), findsOneWidget);
      expect(find.text('Apagar a conta'), findsOneWidget);
      expect(dadosApagados, isFalse);
      expect(contentor(tester).read(contaProvider).entrou, isTrue);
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
      await tocar(tester, find.bySemanticsLabel(RegExp('^Classe: ')));
      expect(tester.takeException(), isNull);
      await tocarTexto(tester, 'Guardar');
      expect(tester.takeException(), isNull);
    });

    testWidgets('a folha da hora', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await abrir(tester, Rotas.definicoes);
      await tocarTexto(tester, 'Lembrete');
      expect(tester.takeException(), isNull);
      await tocarTexto(tester, 'Guardar');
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

/// Uma conta cujo servidor não responde ao apagar (sem rede).
class _ContaQueNaoApaga extends RepositorioContaFalso {
  _ContaQueNaoApaga(Perfil super.perfil) : super.emMemoria();

  @override
  Future<void> apagar() async => throw const SocketException('Sem rede');
}
