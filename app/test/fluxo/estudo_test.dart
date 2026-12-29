import 'dart:async';

import 'package:dondza/app/rotas.dart';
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
/// → A criar → QuizDoc/Aberta → Reportar → FimEstudo, e os erros.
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
        expect(find.text('Antes de enviares'), findsOneWidget);
        await tocar(tester, 'Aceito e continuo');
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
      expect(find.text('Antes de enviares'), findsNothing);
      expect(find.text('Escolher no telemóvel'), findsOneWidget);
    });

    testWidgets('«Agora não» fecha sem abrir o seletor', (tester) async {
      await abrir(tester, Rotas.estudar);
      await tocar(tester, 'Enviar PDF ou Word');
      await tocar(tester, 'Agora não');
      expect(find.text('Antes de enviares'), findsNothing);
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

    testWidgets('um PDF só de imagem leva ao ErroScan', (tester) async {
      leitor = LeitorFixo(erro: const PdfSemTexto());
      await abrir(tester, Rotas.estudar, consentiu: true);
      await tocar(tester, 'Enviar PDF ou Word');
      await tocar(tester, 'Escolher no telemóvel');
      await settleImages(tester);
      expect(find.text('Não conseguimos ler'), findsOneWidget);
      expect(find.textContaining('Este PDF é só imagem'), findsOneWidget);

      // «Escolher outro ficheiro» volta a abrir o Enviar.
      await tocar(tester, 'Escolher outro ficheiro');
      expect(find.text('PDF ou Word, até 10 MB'), findsOneWidget);
    });

    testWidgets('um ficheiro inválido leva ao ErroFicheiro; «Cancelar» sai', (
      tester,
    ) async {
      leitor = LeitorFixo(erro: const FicheiroInvalido());
      await abrir(tester, Rotas.estudar, consentiu: true);
      await tocar(tester, 'Enviar PDF ou Word');
      await tocar(tester, 'Escolher no telemóvel');
      await settleImages(tester);
      expect(find.text('Aceitamos PDF ou DOCX até 10 MB.'), findsOneWidget);

      await tocar(tester, 'Cancelar');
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
    testWidgets('certa → Verificar → Continuar → FimEstudo sem erros', (
      tester,
    ) async {
      await abrir(
        tester,
        Rotas.estudoDoc('doc'),
        iniciais: [
          documento([fotossintese]),
        ],
      );
      expect(find.text('Gerada por IA, página 3'), findsOneWidget);
      await tocar(tester, 'Cloroplasto');
      await tocar(tester, 'Verificar');
      await tocar(tester, 'Continuar');
      await settleImages(tester);
      expect(find.text('Estudo concluído!'), findsOneWidget);
      expect(find.text('Acertaste todas as perguntas.'), findsOneWidget);
      expect(find.text('Estudar outra vez'), findsOneWidget);
      expect((await repositorio.documento('doc'))!.certas, 1);
    });

    testWidgets('errada → «Rever erros» refaz só essa sem mudar a nota', (
      tester,
    ) async {
      await abrir(
        tester,
        Rotas.estudoDoc('doc'),
        iniciais: [
          documento([fotossintese, escolha(2)]),
        ],
      );
      await tocar(tester, 'Mitocôndria');
      await tocar(tester, 'Verificar');
      await tocar(tester, 'Continuar');
      await tocar(tester, 'Certa 2');
      await tocar(tester, 'Verificar');
      await tocar(tester, 'Continuar');
      await settleImages(tester);
      expect(find.text('Revê as perguntas que falhaste.'), findsOneWidget);

      await tocar(tester, 'Rever erros');
      await settleImages(tester);
      expect(find.text(fotossintese.enunciado), findsOneWidget);
      await tocar(tester, 'Cloroplasto');
      await tocar(tester, 'Verificar');
      await tocar(tester, 'Continuar');
      await settleImages(tester);
      expect(find.text('Estudo concluído!'), findsOneWidget);

      final doc = (await repositorio.documento('doc'))!;
      expect(doc.certas, 1);
      expect(doc.erradas, hasLength(1));
    });

    testWidgets('aberta: escrever → comparar → resposta do documento', (
      tester,
    ) async {
      await abrir(
        tester,
        Rotas.estudoDoc('doc'),
        iniciais: [
          documento([membrana]),
        ],
      );
      await tester.enterText(find.byType(TextField), 'Controla o que entra.');
      await esperar(tester);
      await tocar(tester, 'Comparar resposta');
      expect(find.text('Certo!'), findsOneWidget);
      expect(find.text('Resposta do documento'), findsOneWidget);
      expect(find.text(membrana.resposta!), findsOneWidget);

      await tocar(tester, 'Continuar');
      await settleImages(tester);
      expect(find.text('Estudo concluído!'), findsOneWidget);
    });

    testWidgets('aberta longe do documento: «Compara com a resposta…»', (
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
      await tocar(tester, 'Comparar resposta');
      expect(find.text('Compara com a resposta do documento.'), findsOneWidget);
      expect(find.text('Certo!'), findsNothing);
    });

    testWidgets('reportar → «Obrigado. Vamos rever.» → próxima pergunta', (
      tester,
    ) async {
      await abrir(
        tester,
        Rotas.estudoDoc('bio'),
        iniciais: [documentoQuizDoc()],
      );
      await tocar(tester, 'Reportar');
      expect(find.text('Qual é o problema?'), findsOneWidget);
      await tocar(tester, 'A resposta está errada');
      expect(find.text('Obrigado. Vamos rever.'), findsOneWidget);

      await tocar(tester, 'Próxima pergunta');
      await settleImages(tester);
      expect(find.text('Pergunta 4?'), findsOneWidget);
      final doc = (await repositorio.documento('bio'))!;
      expect(doc.reportadas, {'bio-3'});
    });

    testWidgets('fechar a folha de reportar volta à pergunta', (tester) async {
      await abrir(
        tester,
        Rotas.estudoDoc('bio'),
        iniciais: [documentoQuizDoc()],
      );
      await tocar(tester, 'Reportar');
      await tester.tapAt(const Offset(200, 120));
      await esperar(tester);
      await settleImages(tester);
      expect(find.text('Qual é o problema?'), findsNothing);
      expect(find.text(fotossintese.enunciado), findsOneWidget);
      expect((await repositorio.documento('bio'))!.reportadas, isEmpty);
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
      Rotas.estudoErro(scan: true): () => const [],
      Rotas.estudoErro(scan: false): () => const [],
    };
    for (final MapEntry(key: nome, value: iniciais) in ecras.entries) {
      testWidgets(nome, (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await abrir(tester, nome.split(' ').first, iniciais: iniciais());
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('folhas, Nova sessão, A criar e FimEstudo', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await abrir(
        tester,
        Rotas.estudoDoc('doc'),
        iniciais: [
          documento([fotossintese]),
        ],
      );
      await tocar(tester, 'Reportar');
      expect(tester.takeException(), isNull);
      await tocar(tester, 'Outro problema');
      expect(tester.takeException(), isNull);
      await tocar(tester, 'Próxima pergunta');
      await settleImages(tester);
      expect(find.text('Estudo concluído!'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tocar(tester, 'Voltar a Estudar');
      await tocar(tester, 'Enviar PDF ou Word');
      expect(tester.takeException(), isNull);
      await tocar(tester, 'Aceito e continuo');
      expect(tester.takeException(), isNull);
      await tocar(tester, 'Escolher no telemóvel');
      expect(find.text('Nova sessão'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tocar(tester, 'Criar 10 perguntas');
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
}
