import 'dart:async';

import 'package:dondza/app/rotas.dart';
import 'package:dondza/design/design.dart';
import 'package:dondza/features/estudo/data/gerador_perguntas.dart';
import 'package:dondza/features/estudo/data/leitor_documentos.dart';
import 'package:dondza/features/estudo/data/repositorio_estudo.dart';
import 'package:dondza/features/estudo/data/seletor_ficheiros.dart';
import 'package:dondza/features/estudo/domain/documento.dart';
import 'package:dondza/features/estudo/domain/estudo.dart';
import 'package:dondza/features/estudo/widgets/regua.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/abrir_app.dart';
import '../support/captura.dart';
import '../support/dados_estudo.dart';
import '../support/sessao.dart';

/// Estudar com documentos: Estudar → Consentimento → Enviar → Nova sessão
/// → A criar → a sessão (escolher, escrever, «Há um erro») → o resultado,
/// e os ficheiros que não se lêem.
void main() {
  setUpAll(loadAppFonts);

  late GeradorPerguntas gerador;
  late RepositorioEstudoLocal repositorio;
  late SeletorFicheirosFalso seletor;
  late LeitorDocumentos leitor;

  setUp(() {
    gerador = GeradorFixo([fotossintese, membrana]);
    seletor = SeletorFicheirosFalso(ficheiroCelula);
    leitor = LeitorFixo(documento: celulaLida);
  });

  Future<void> abrir(
    WidgetTester tester,
    String rota, {
    List<DocumentoGuardado> iniciais = const [],
    bool consentiu = false,
    PedidoPerguntas? ultimoPedido,
  }) async {
    repositorio = RepositorioEstudoLocal(gerador: gerador, iniciais: iniciais);
    if (consentiu) await repositorio.consentir();
    if (ultimoPedido != null) await repositorio.lembrar(ultimoPedido);
    await pumpDondza(
      tester,
      rota,
      overrides: [
        ...sessao(),
        repositorioEstudoProvider.overrideWithValue(repositorio),
        seletorFicheirosProvider.overrideWithValue(seletor),
        leitorDocumentosProvider.overrideWithValue(leitor),
        ...comFiguras,
      ],
    );
    await settleImages(tester);
  }

  Future<void> tocar(WidgetTester tester, String texto) async {
    final alvo = find.text(texto).last;
    // Com a letra a 200 % as folhas deslizam: o botão pode estar escondido.
    await tester.ensureVisible(alvo);
    await tester.pump();
    await tester.tap(alvo);
    await esperar(tester);
  }

  /// Um documento só com [perguntas], nenhuma respondida.
  DocumentoGuardado documento(List<PerguntaGerada> perguntas) =>
      DocumentoGuardado(
        id: 'doc',
        nome: 'Célula.pdf',
        disciplina: 'Biologia',
        perguntas: perguntas,
      );

  group('enviar um documento', () {
    testWidgets(
      'vazio → consentimento → ficheiro → Nova sessão → perguntas criadas',
      (tester) async {
        await abrir(tester, Rotas.estudar);
        // Sem documentos, a lista desaparece: fica só o cartão.
        expect(find.text('Enviar PDF ou Word'), findsOneWidget);
        expect(find.text('Os teus documentos'), findsNothing);

        await tocar(tester, 'Enviar PDF ou Word');
        expect(find.text('Quem lê o teu documento'), findsOneWidget);
        await tocar(tester, 'Concordo, continuar');
        expect(repositorio.consentiu, isTrue);
        expect(find.text('Escolhe os teus apontamentos'), findsOneWidget);
        expect(find.text('PDF ou Word, até 10 MB'), findsOneWidget);

        await tocar(tester, 'Escolher no telemóvel');
        expect(seletor.aberturas, 1);
        expect(find.text('Nova sessão'), findsOneWidget);
        expect(find.text('A célula'), findsOneWidget);
        expect(find.text('12 páginas'), findsOneWidget);
        // Começa em 10: o número, a régua e o botão dizem o mesmo.
        expect(find.text('10'), findsOneWidget);
        expect(find.text('cerca de 6 minutos'), findsOneWidget);
        expect(find.text('Criar 10 perguntas'), findsOneWidget);

        await tocar(tester, 'As duas');
        await tester.tap(find.bySemanticsLabel('Mais uma pergunta'));
        await esperar(tester);
        expect(find.text('11'), findsOneWidget);
        await tocar(tester, 'Criar 11 perguntas');
        await settleImages(tester);

        final pedido = (gerador as GeradorFixo).pedidos.single;
        expect(pedido.tipo, TipoPergunta.misturadas);
        expect(pedido.quantidade, 11);
        expect(repositorio.ultimoPedido?.quantidade, 11);
        expect(find.text(fotossintese.enunciado), findsOneWidget);
        expect(await repositorio.documentos(), hasLength(1));
      },
    );

    testWidgets('a régua: arrastar até ao fim e tocar no início', (
      tester,
    ) async {
      await abrir(tester, Rotas.estudar, consentiu: true);
      await tocar(tester, 'Enviar PDF ou Word');
      await tocar(tester, 'Escolher no telemóvel');

      await tester.ensureVisible(find.byType(Regua));
      await tester.drag(find.byType(Regua), const Offset(400, 0));
      await esperar(tester);
      expect(find.text('Criar 30 perguntas'), findsOneWidget);
      expect(find.text('cerca de 18 minutos'), findsOneWidget);

      final inicio = tester.getTopLeft(find.byType(Regua));
      await tester.tapAt(inicio + const Offset(18, 40));
      await esperar(tester);
      expect(find.text('Criar 1 pergunta'), findsOneWidget);
      expect(find.text('cerca de 1 minuto'), findsOneWidget);

      // No 1, o − não desce mais.
      await tester.tap(find.bySemanticsLabel('Menos uma pergunta'));
      await esperar(tester);
      expect(find.text('Criar 1 pergunta'), findsOneWidget);
    });

    testWidgets('um documento de 1 página aguenta 3 perguntas', (tester) async {
      leitor = LeitorFixo(
        documento: const DocumentoLido(
          nome: 'curto.pdf',
          tipo: TipoFicheiro.pdf,
          tamanho: 100,
          paginas: ['A célula é a unidade básica da vida.'],
        ),
      );
      await abrir(tester, Rotas.estudar, consentiu: true);
      await tocar(tester, 'Enviar PDF ou Word');
      await tocar(tester, 'Escolher no telemóvel');
      expect(find.text('1 página'), findsOneWidget);
      expect(find.text('Criar 3 perguntas'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Mais uma pergunta'));
      await esperar(tester);
      expect(find.text('Criar 3 perguntas'), findsOneWidget);
    });

    testWidgets('a Nova sessão começa na última escolha', (tester) async {
      await abrir(
        tester,
        Rotas.estudar,
        consentiu: true,
        ultimoPedido: const PedidoPerguntas(
          tipo: TipoPergunta.abertas,
          quantidade: 16,
        ),
      );
      await tocar(tester, 'Enviar PDF ou Word');
      await tocar(tester, 'Escolher no telemóvel');
      expect(find.text('Criar 16 perguntas'), findsOneWidget);
      await tocar(tester, 'Criar 16 perguntas');
      expect(
        (gerador as GeradorFixo).pedidos.single.tipo,
        TipoPergunta.abertas,
      );
    });

    testWidgets('«Trocar» escolhe outro ficheiro sem sair', (tester) async {
      await abrir(tester, Rotas.estudar, consentiu: true);
      await tocar(tester, 'Enviar PDF ou Word');
      await tocar(tester, 'Escolher no telemóvel');
      await tocar(tester, 'Trocar');
      await tocar(tester, 'Escolher no telemóvel');
      expect(seletor.aberturas, 2);
      expect(find.text('Nova sessão'), findsOneWidget);
    });

    testWidgets('o consentimento só se pede uma vez', (tester) async {
      await abrir(tester, Rotas.estudar, consentiu: true);
      await tocar(tester, 'Enviar PDF ou Word');
      expect(find.text('Quem lê o teu documento'), findsNothing);
      expect(find.text('Escolher no telemóvel'), findsOneWidget);
    });

    testWidgets('«Agora não» fecha sem abrir o seletor', (tester) async {
      await abrir(tester, Rotas.estudar);
      await tocar(tester, 'Enviar PDF ou Word');
      await tocar(tester, 'Agora não');
      expect(find.text('Quem lê o teu documento'), findsNothing);
      expect(seletor.aberturas, 0);
      expect(repositorio.consentiu, isFalse);
    });

    testWidgets('fechar o seletor sem ficheiro fica em Estudar', (
      tester,
    ) async {
      seletor = SeletorFicheirosFalso();
      await abrir(tester, Rotas.estudar, consentiu: true);
      await tocar(tester, 'Enviar PDF ou Word');
      await tocar(tester, 'Escolher no telemóvel');
      expect(seletor.aberturas, 1);
      expect(find.text('Nova sessão'), findsNothing);
      expect(find.text('Enviar PDF ou Word'), findsOneWidget);
    });

    testWidgets('um PDF de fotografias: «Não consegui ler» → «Enviar outro»', (
      tester,
    ) async {
      leitor = LeitorFixo(erro: const PdfSemTexto(paginas: 6));
      await abrir(tester, Rotas.estudar, consentiu: true);
      await tocar(tester, 'Enviar PDF ou Word');
      await tocar(tester, 'Escolher no telemóvel');
      await settleImages(tester);
      expect(find.text('Não consegui ler este ficheiro'), findsOneWidget);
      expect(find.text('6 páginas, escuras e tremidas'), findsOneWidget);
      // Tira outra vez: com luz, direito, de perto.
      expect(find.text('Tira outra vez, assim'), findsOneWidget);
      for (final dica in ['Com luz', 'Direito', 'De perto']) {
        expect(find.text(dica), findsOneWidget);
      }
      expect(find.text('Tenho o PDF original'), findsOneWidget);

      // «Enviar outro» volta a abrir a escolha do ficheiro.
      await tocar(tester, 'Enviar outro');
      expect(find.text('PDF ou Word, até 10 MB'), findsOneWidget);
    });

    testWidgets('um ficheiro inválido: o porquê e «Voltar» a Estudar', (
      tester,
    ) async {
      leitor = LeitorFixo(erro: const FicheiroInvalido());
      await abrir(tester, Rotas.estudar, consentiu: true);
      await tocar(tester, 'Enviar PDF ou Word');
      await tocar(tester, 'Escolher no telemóvel');
      await settleImages(tester);
      expect(find.text(ProblemaFicheiro.outro.texto), findsOneWidget);

      await tocar(tester, 'Voltar');
      await settleImages(tester);
      expect(find.text('Enviar PDF ou Word'), findsOneWidget);
    });

    testWidgets('a IA falha → «Tentar outra vez» → perguntas', (tester) async {
      (gerador as GeradorFixo).falha = Exception('sem rede');
      await abrir(tester, Rotas.estudar, consentiu: true);
      await tocar(tester, 'Enviar PDF ou Word');
      await tocar(tester, 'Escolher no telemóvel');
      await tocar(tester, 'Criar 10 perguntas');
      expect(find.text('Tentar outra vez'), findsOneWidget);

      await tocar(tester, 'Tentar outra vez');
      await settleImages(tester);
      expect(find.text(fotossintese.enunciado), findsOneWidget);
      expect(await repositorio.documentos(), hasLength(1));
    });

    testWidgets('sair durante a criação não cancela: aparece em Estudar', (
      tester,
    ) async {
      final lento = _GeradorLento();
      gerador = lento;
      await abrir(tester, Rotas.estudar, consentiu: true);
      await tocar(tester, 'Enviar PDF ou Word');
      await tocar(tester, 'Escolher no telemóvel');
      await tocar(tester, 'Criar 10 perguntas');
      expect(find.text('A ler os teus apontamentos'), findsOneWidget);
      // Sem progresso do servidor, nenhum número inventado.
      expect(find.textContaining('páginas lidas'), findsNothing);

      await tester.tap(find.bySemanticsLabel('Voltar'));
      await esperar(tester);
      expect(find.text('A criar as perguntas…'), findsOneWidget);

      lento.responder([fotossintese]);
      await esperar(tester);
      expect(find.text('A criar as perguntas…'), findsNothing);
      expect(find.text('A célula'), findsOneWidget);
      expect(find.text('Começar'), findsOneWidget);
      expect(await repositorio.documentos(), hasLength(1));
    });

    testWidgets('«Cancelar» apaga o documento que chega tarde', (tester) async {
      final lento = _GeradorLento();
      gerador = lento;
      await abrir(tester, Rotas.estudar, consentiu: true);
      await tocar(tester, 'Enviar PDF ou Word');
      await tocar(tester, 'Escolher no telemóvel');
      await tocar(tester, 'Criar 10 perguntas');
      expect(find.text('A ler os teus apontamentos'), findsOneWidget);

      await tocar(tester, 'Cancelar');
      await settleImages(tester);
      expect(find.text('Enviar PDF ou Word'), findsOneWidget);
      expect(find.text('A criar as perguntas…'), findsNothing);

      lento.responder([fotossintese]);
      await esperar(tester);
      expect(await repositorio.documentos(), isEmpty);
      expect(find.text(fotossintese.enunciado), findsNothing);
    });
  });

  group('estudar', () {
    Future<void> responder(WidgetTester tester, String opcao) async {
      await tocar(tester, opcao);
      await tocar(tester, 'Confirmar');
    }

    testWidgets('certa → «Certa.» com o documento → o resultado sem falhas', (
      tester,
    ) async {
      await abrir(
        tester,
        Rotas.estudoDoc('doc'),
        iniciais: [
          documento([fotossintese]),
        ],
      );
      expect(find.text('Do teu documento, página 3'), findsOneWidget);
      await responder(tester, 'Cloroplasto');
      expect(find.text('Certa.'), findsOneWidget);
      expect(find.text(fotossintese.explicacao!), findsOneWidget);
      expect(find.text('No teu documento, página 3'), findsOneWidget);

      await tocar(tester, 'Próxima');
      await settleImages(tester);
      expect(find.text('certa em 1'), findsOneWidget);
      expect(find.text('Falta-te perceber estas'), findsNothing);
      expect(find.text('Nova sessão'), findsOneWidget);
      expect((await repositorio.documento('doc'))!.certas, 1);
    });

    testWidgets('errada volta no fim uma vez; «Marrar a que falhei» não '
        'muda a nota', (tester) async {
      await abrir(
        tester,
        Rotas.estudoDoc('doc'),
        iniciais: [
          documento([fotossintese, escolha(2)]),
        ],
      );
      await responder(tester, 'Mitocôndria');
      expect(find.text('Era Cloroplasto.'), findsOneWidget);
      expect(
        find.text('Esta volta a aparecer no fim da sessão.'),
        findsOneWidget,
      );
      await tocar(tester, 'Percebi, próxima');
      await responder(tester, 'Certa 2');
      await tocar(tester, 'Próxima');

      // A errada volta, mas só conta a primeira vez.
      expect(find.text(fotossintese.enunciado), findsOneWidget);
      await responder(tester, 'Mitocôndria');
      expect(
        find.text('Esta volta a aparecer no fim da sessão.'),
        findsNothing,
      );
      await tocar(tester, 'Percebi, próxima');
      await settleImages(tester);
      expect(find.text('certa em 2'), findsOneWidget);
      expect(find.text('Falta-te perceber estas'), findsOneWidget);
      expect(find.text('Pergunta 1, página 3'), findsOneWidget);

      await tocar(tester, 'Marrar a que falhei');
      await settleImages(tester);
      expect(find.text(fotossintese.enunciado), findsOneWidget);
      await responder(tester, 'Cloroplasto');
      await tocar(tester, 'Próxima');
      await settleImages(tester);
      expect(find.text('Nova sessão'), findsOneWidget);

      final doc = (await repositorio.documento('doc'))!;
      expect(doc.certas, 1);
      expect(doc.erradas, hasLength(1));
    });

    testWidgets('escrever → «Comparar com o documento» → as duas ideias', (
      tester,
    ) async {
      await abrir(
        tester,
        Rotas.estudoDoc('doc'),
        iniciais: [
          documento([membrana]),
        ],
      );
      expect(find.text('Escreve com as tuas palavras.'), findsOneWidget);
      await tester.enterText(find.byType(TextField), respostaMembrana);
      await esperar(tester);
      await tocar(tester, 'Comparar com o documento');
      expect(find.text('Disseste as duas ideias.'), findsOneWidget);
      expect(find.text('Faltou'), findsNothing);

      await tocar(tester, 'Próxima');
      await settleImages(tester);
      expect(find.text('certa em 1'), findsOneWidget);
    });

    testWidgets('escrever longe do documento: «Faltou» e «Não concordo»', (
      tester,
    ) async {
      gerador = GeradorFixo([membrana], abertasCertas: false);
      await abrir(
        tester,
        Rotas.estudoDoc('doc'),
        iniciais: [
          documento([membrana]),
        ],
      );
      await tester.enterText(find.byType(TextField), 'Não sei.');
      await esperar(tester);
      await tocar(tester, 'Comparar com o documento');
      expect(find.text('Ainda não é isto.'), findsOneWidget);
      expect(find.text('Faltou'), findsNWidgets(2));

      expect((await repositorio.documento('doc'))!.certas, 0);
      // O servidor regista a discordância; até lá, passa a contar como certa.
      await tocar(tester, 'Não concordo com a correcção');
      expect((await repositorio.documento('doc'))!.certas, 1);
    });

    testWidgets('3 dicas por dia; depois «Amanhã há mais»', (tester) async {
      await abrir(
        tester,
        Rotas.estudoDoc('doc'),
        iniciais: [
          documento([aberta(1), aberta(2), aberta(3), aberta(4)]),
        ],
      );
      for (var n = 1; n <= 3; n++) {
        await tocar(tester, 'Pedir dica');
        expect(find.text('Começa por: «A resposta $n.…»'), findsOneWidget);
        await tester.enterText(find.byType(TextField), 'A resposta $n.');
        await esperar(tester);
        await tocar(tester, 'Comparar com o documento');
        await tocar(tester, 'Próxima');
      }
      expect(find.text('Explica a ideia 4.'), findsOneWidget);
      expect(find.text('Amanhã há mais'), findsOneWidget);
      expect(find.text('Pedir dica'), findsNothing);
      expect(repositorio.dicasHoje, 0);
    });

    testWidgets('tocar na figura abre-a em grande', (tester) async {
      await abrir(
        tester,
        Rotas.estudoDoc('doc'),
        iniciais: [
          documento([fotossintese]),
        ],
      );
      await tester.tap(
        find.bySemanticsLabel(
          'A figura do teu documento. Toca para ver em grande.',
        ),
      );
      await esperar(tester);
      expect(find.byType(InteractiveViewer), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Fechar'));
      await esperar(tester);
      expect(find.byType(InteractiveViewer), findsNothing);
      expect(find.text(fotossintese.enunciado), findsOneWidget);
    });

    testWidgets('até 15 perguntas, um traço por pergunta', (tester) async {
      await abrir(
        tester,
        Rotas.estudoDoc('doc'),
        iniciais: [
          documento([for (var i = 1; i <= 15; i++) escolha(i)]),
        ],
      );
      expect(find.byType(TopoMarra), findsOneWidget);
      expect(find.byType(TopoJogo), findsNothing);
    });

    testWidgets('com 16 perguntas, a barra é contínua', (tester) async {
      await abrir(
        tester,
        Rotas.estudoDoc('doc'),
        iniciais: [
          documento([for (var i = 1; i <= 16; i++) escolha(i)]),
        ],
      );
      expect(find.byType(TopoJogo), findsOneWidget);
      expect(find.byType(TopoMarra), findsNothing);
    });

    testWidgets('«Há um erro» → «É ofensiva» esconde-a → próxima', (
      tester,
    ) async {
      await abrir(
        tester,
        Rotas.estudoDoc('bio'),
        iniciais: [documentoQuizDoc()],
      );
      await responder(tester, 'Cloroplasto');
      await tester.tap(find.bySemanticsLabel('Há um erro nesta pergunta'));
      await esperar(tester);
      expect(find.text('O que se passa com esta pergunta?'), findsOneWidget);
      await tocar(tester, 'É ofensiva');
      await tocar(tester, 'Enviar');
      expect(find.text('Obrigado. Vamos ver.'), findsOneWidget);
      expect(find.text('Pergunta 4?'), findsOneWidget);
      final doc = (await repositorio.documento('bio'))!;
      expect(doc.reportadas, {'bio-3'});
    });

    testWidgets('«Cancelar» na folha de «Há um erro» fica na pergunta', (
      tester,
    ) async {
      await abrir(
        tester,
        Rotas.estudoDoc('bio'),
        iniciais: [documentoQuizDoc()],
      );
      await responder(tester, 'Cloroplasto');
      await tester.tap(find.bySemanticsLabel('Há um erro nesta pergunta'));
      await esperar(tester);
      await tocar(tester, 'Cancelar');
      expect(find.text('O que se passa com esta pergunta?'), findsNothing);
      expect(find.text('Certa.'), findsOneWidget);
      expect((await repositorio.documento('bio'))!.reportadas, isEmpty);
    });

    testWidgets('a 360 × 640, a correcção cabe e o botão vê-se', (
      tester,
    ) async {
      await abrir(
        tester,
        Rotas.estudoDoc('bio'),
        iniciais: [documentoQuizDoc()],
      );
      tester.view.physicalSize = const Size(360, 640) * 3;
      tester.view.devicePixelRatio = 3;
      await tester.pump();
      expect(tester.takeException(), isNull);
      await responder(tester, 'Mitocôndria');
      expect(tester.takeException(), isNull);
      final botao = tester.getRect(find.text('Percebi, próxima'));
      expect(botao.bottom, lessThanOrEqualTo(640));
    });
  });

  group('lista', () {
    testWidgets('arrastar e confirmar apaga o documento', (tester) async {
      await abrir(tester, Rotas.estudar, iniciais: documentosEstudar());
      await tester.drag(find.text('Biologia, a célula'), const Offset(-500, 0));
      await esperar(tester);
      expect(find.text('Apagar documento?'), findsOneWidget);
      await tocar(tester, 'Apagar');
      expect(find.text('Biologia, a célula'), findsNothing);
      expect(find.text('História, apontamentos'), findsOneWidget);
      expect(await repositorio.documentos(), hasLength(2));
    });

    testWidgets('arrastar e «Cancelar» guarda o documento', (tester) async {
      await abrir(tester, Rotas.estudar, iniciais: documentosEstudar());
      await tester.drag(find.text('Biologia, a célula'), const Offset(-500, 0));
      await esperar(tester);
      await tocar(tester, 'Cancelar');
      expect(find.text('Biologia, a célula'), findsOneWidget);
      expect(await repositorio.documentos(), hasLength(3));
    });
  });

  group('letra a 200 %', () {
    final ecras = <String, List<DocumentoGuardado> Function()>{
      Rotas.estudar: documentosEstudar,
      '${Rotas.estudar} (vazio)': () => const [],
      Rotas.estudoDoc('bio'): () => [documentoQuizDoc()],
      '${Rotas.estudoDoc('bio')} (aberta)': () => [documentoAberta()],
      Rotas.estudoErro(ProblemaFicheiro.fotografias): () => const [],
      Rotas.estudoErro(ProblemaFicheiro.grande): () => const [],
    };
    for (final MapEntry(key: nome, value: iniciais) in ecras.entries) {
      testWidgets(nome, (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await abrir(tester, nome.split(' ').first, iniciais: iniciais());
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('o consentimento, o Enviar, a Nova sessão e A criar', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      gerador = _GeradorLento();
      await abrir(tester, Rotas.estudar);
      await tocar(tester, 'Enviar PDF ou Word');
      expect(tester.takeException(), isNull);
      await tocar(tester, 'Concordo, continuar');
      expect(tester.takeException(), isNull);
      await tocar(tester, 'Escolher no telemóvel');
      expect(find.text('Nova sessão'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tocar(tester, 'Criar 10 perguntas');
      expect(find.text('A ler os teus apontamentos'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a correcção, «Há um erro», o resultado e a Nova sessão', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await abrir(
        tester,
        Rotas.estudoDoc('doc'),
        iniciais: [
          documento([fotossintese]),
        ],
      );
      await tocar(tester, 'Cloroplasto');
      await tocar(tester, 'Confirmar');
      expect(tester.takeException(), isNull);
      await tester.tap(find.bySemanticsLabel('Há um erro nesta pergunta'));
      await esperar(tester);
      expect(tester.takeException(), isNull);
      await tocar(tester, 'Cancelar');
      await tocar(tester, 'Próxima');
      await settleImages(tester);
      expect(find.text('certa em 1'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tocar(tester, 'Nova sessão');
      await settleImages(tester);
      expect(tester.takeException(), isNull);
    });
  });
}

/// Uma IA que só responde quando o teste manda.
class _GeradorLento implements GeradorPerguntas {
  final _resposta = Completer<PerguntasGeradas>();

  void responder(List<PerguntaGerada> perguntas) =>
      _resposta.complete(PerguntasGeradas(perguntas: perguntas));

  @override
  Future<PerguntasGeradas> gerar(
    DocumentoLido documento,
    PedidoPerguntas pedido,
  ) => _resposta.future;

  @override
  Future<bool> corrigirAberta({
    required String pergunta,
    required String modelo,
    required String resposta,
  }) async => true;

  @override
  Future<List<bool>> ideiasDitas({
    required String pergunta,
    required List<String> ideias,
    required String resposta,
  }) async => [for (final _ in ideias) true];
}
