import 'dart:convert';
import 'dart:io' show ZLibEncoder;
import 'dart:typed_data';

import 'package:dondza/features/disciplinas/domain/pergunta_quiz.dart';
import 'package:dondza/features/estudo/data/gerador_perguntas.dart';
import 'package:dondza/features/estudo/data/gerador_servidor.dart';
import 'package:dondza/features/estudo/data/leitor_documentos.dart';
import 'package:dondza/features/estudo/data/leitor_docx.dart';
import 'package:dondza/features/estudo/data/repositorio_estudo.dart';
import 'package:dondza/features/estudo/domain/documento.dart';
import 'package:dondza/features/estudo/domain/estudo.dart';
import 'package:dondza/features/estudo/domain/sessao_estudo.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/dados_estudo.dart';

void main() {
  group('DOCX', () {
    const documento =
        '<w:document><w:body>'
        '<w:p><w:r><w:t>Olá &amp; adeus</w:t></w:r>'
        '<w:r><w:tab/><w:t xml:space="preserve">mundo </w:t></w:r></w:p>'
        '<w:p><w:r><w:br w:type="page"/><w:t>P&#225;gina dois</w:t></w:r>'
        '</w:p></w:body></w:document>';
    const propriedades = '<Properties><Pages>3</Pages></Properties>';

    for (final comprimir in [false, true]) {
      test('lê o texto e as páginas (comprimido: $comprimir)', () {
        final docx = lerDocx(
          _zip({
            'word/document.xml': documento,
            'docProps/app.xml': propriedades,
          }, comprimir: comprimir),
        );
        expect(docx.paginas, ['Olá & adeus mundo', 'Página dois']);
        expect(docx.totalPaginas, 3);
      });
    }

    test('sem docProps não sabe o número de páginas', () {
      final docx = lerDocx(_zip({'word/document.xml': documento}));
      expect(docx.totalPaginas, isNull);
      expect(docx.paginas, hasLength(2));
    });

    test('um ficheiro que não é DOCX lança FormatException', () {
      expect(
        () => lerDocx(Uint8List.fromList(utf8.encode('não sou um zip'))),
        throwsFormatException,
      );
      expect(() => lerDocx(_zip({'outro.xml': '<a/>'})), throwsFormatException);
    });
  });

  group('leitor de documentos', () {
    final bytes = Uint8List(4);
    FicheiroEscolhido ficheiro(String nome, {int tamanho = 4}) =>
        FicheiroEscolhido(nome: nome, tamanho: tamanho, bytes: bytes);
    const texto = 'A célula é a unidade básica de todos os seres vivos.';

    LeitorDocumentosLocal leitor({List<String> pdf = const [texto]}) =>
        LeitorDocumentosLocal(
          lerPdf: (_) async => pdf,
          lerDocx: (_) async => (paginas: const [texto], totalPaginas: 4),
        );

    test('lê PDF e DOCX', () async {
      final pdf = await leitor().ler(ficheiro('Célula.PDF'));
      expect(pdf.tipo, TipoFicheiro.pdf);
      expect(pdf.paginas, [texto]);
      final docx = await leitor().ler(ficheiro('Notas.docx'));
      expect(docx.tipo, TipoFicheiro.docx);
      expect(docx.totalPaginas, 4);
    });

    test('outro tipo, grande demais ou sem bytes: FicheiroInvalido', () {
      expect(
        leitor().ler(ficheiro('foto.jpg')),
        throwsA(isA<FicheiroInvalido>()),
      );
      expect(
        leitor().ler(
          ficheiro('grande.pdf', tamanho: LimitesDocumento.bytes + 1),
        ),
        throwsA(isA<FicheiroInvalido>()),
      );
      expect(
        leitor().ler(
          const FicheiroEscolhido(nome: 'grande.pdf', tamanho: 99999999),
        ),
        throwsA(isA<FicheiroInvalido>()),
      );
    });

    test('um PDF só com imagens: PdfSemTexto', () {
      expect(
        leitor(pdf: const ['', '  ']).ler(ficheiro('scan.pdf')),
        throwsA(isA<PdfSemTexto>()),
      );
    });

    test('um ficheiro estragado: FicheiroInvalido', () {
      final estragado = LeitorDocumentosLocal(
        lerPdf: (_) async => throw const FormatException('estragado'),
      );
      expect(
        estragado.ler(ficheiro('x.pdf')),
        throwsA(isA<FicheiroInvalido>()),
      );
    });
  });

  group('gerador local', () {
    const documento = DocumentoLido(
      nome: 'Célula.pdf',
      tipo: TipoFicheiro.pdf,
      tamanho: 1000,
      paginas: [
        'A fotossíntese acontece nos cloroplastos das células vegetais. '
            'As mitocôndrias produzem energia para todas as células do corpo.',
        'O núcleo guarda o material genético da célula eucariótica. '
            'Os ribossomas fabricam proteínas a partir das instruções '
            'genéticas.',
        'A membrana celular controla a entrada e a saída de substâncias. '
            'O citoplasma é o líquido onde flutuam os organelos celulares.',
      ],
    );

    test('escolha múltipla: a palavra que falta é a opção certa', () async {
      final geradas = await GeradorLocal().gerar(
        documento,
        const PedidoPerguntas(
          tipo: TipoPergunta.escolhaMultipla,
          quantidade: 5,
        ),
      );
      expect(geradas.perguntas, hasLength(5));
      for (final p in geradas.perguntas) {
        expect(p.opcoes, hasLength(4));
        expect(p.opcoes.toSet(), hasLength(4));
        expect(p.enunciado, contains('____'));
        final frase = p.enunciado.replaceFirst('____', p.opcoes[p.certa!]);
        expect(
          documento.paginas.join(' '),
          contains(frase.split('«')[1].replaceAll('»', '')),
        );
        expect(p.pagina, inInclusiveRange(1, 3));
      }
    });

    test('abertas e misturadas', () async {
      final abertas = await GeradorLocal().gerar(
        documento,
        const PedidoPerguntas(tipo: TipoPergunta.abertas, quantidade: 5),
      );
      expect(abertas.perguntas.every((p) => p.aberta), isTrue);
      expect(abertas.perguntas.first.resposta, isNotEmpty);

      final misturadas = await GeradorLocal().gerar(
        documento,
        const PedidoPerguntas(tipo: TipoPergunta.misturadas, quantidade: 5),
      );
      expect(misturadas.perguntas.map((p) => p.aberta), [
        false,
        true,
        false,
        true,
        false,
      ]);
    });

    test('corrige as abertas pelas palavras do documento', () async {
      const modelo =
          'A membrana celular controla a entrada e a saída de substâncias.';
      final gerador = GeradorLocal();
      expect(
        await gerador.corrigirAberta(
          pergunta: 'O que diz o documento sobre «membrana»?',
          modelo: modelo,
          resposta: 'Controla as substancias que entram na celula',
        ),
        isTrue,
      );
      expect(
        await gerador.corrigirAberta(
          pergunta: 'O que diz o documento sobre «membrana»?',
          modelo: modelo,
          resposta: 'Não sei',
        ),
        isFalse,
      );
    });

    test('normalizar tira acentos e maiúsculas', () {
      expect(normalizar('Fotossíntese'), 'fotossintese');
      expect(normalizar('AÇÃO'), 'acao');
    });
  });

  group('gerador do servidor', () {
    test('manda o texto e lê só as perguntas completas', () async {
      Uri? endereco;
      Map<String, Object?>? corpo;
      final gerador = GeradorServidor(
        Uri.parse('https://ia.exemplo/'),
        enviar: (uri, json) async {
          endereco = uri;
          corpo = json;
          return {
            'disciplina': 'Biologia',
            'perguntas': [
              fotossintese.toJson(),
              membrana.toJson(),
              {'enunciado': 'Sem opções nem resposta'},
              {
                'enunciado': 'Certa fora',
                'opcoes': ['a', 'b', 'c', 'd'],
                'certa': 7,
              },
            ],
          };
        },
      );
      final geradas = await gerador.gerar(
        celulaLida,
        const PedidoPerguntas(tipo: TipoPergunta.misturadas, quantidade: 5),
      );
      expect(endereco.toString(), 'https://ia.exemplo/perguntas');
      expect(corpo?['tipo'], 'misturadas');
      expect(corpo?['quantidade'], 5);
      expect(corpo?['texto'], startsWith('[página 1]'));
      expect(geradas.disciplina, 'Biologia');
      expect(geradas.perguntas.map((p) => p.enunciado), [
        fotossintese.enunciado,
        membrana.enunciado,
      ]);
    });

    test('corrige uma aberta', () async {
      final gerador = GeradorServidor(
        Uri.parse('https://ia.exemplo/'),
        enviar: (uri, json) async => {'certa': uri.path == '/corrigir'},
      );
      expect(
        await gerador.corrigirAberta(pergunta: 'p', modelo: 'm', resposta: 'r'),
        isTrue,
      );
    });
  });

  group('repositório', () {
    RepositorioEstudoLocal repositorio({List<PerguntaGerada>? perguntas}) =>
        RepositorioEstudoLocal(
          gerador: GeradorFixo(perguntas ?? [fotossintese, membrana]),
          agora: () => DateTime(2026, 12, 25),
        );
    const pedido = PedidoPerguntas(
      tipo: TipoPergunta.misturadas,
      quantidade: 10,
    );

    test('cria um documento sem mostrar as respostas', () async {
      final repo = repositorio();
      final doc = await repo.criar(celulaLida, pedido);
      expect(doc.nome, 'Biologia · Célula.pdf');
      expect(doc.perguntas.map((p) => p.id), ['${doc.id}-1', '${doc.id}-2']);
      expect(doc.perguntas.last.aberta, isTrue);
      expect(doc.detalhe, '2 perguntas · por acabar');
      expect((await repo.documentos()).single.id, doc.id);
    });

    test('sem perguntas: SemPerguntas', () {
      expect(
        repositorio(perguntas: []).criar(celulaLida, pedido),
        throwsA(isA<SemPerguntas>()),
      );
    });

    test('verifica, compara, recomeça, reporta e apaga', () async {
      final repo = repositorio();
      final doc = await repo.criar(celulaLida, pedido);
      final (escolha, aberta) = (doc.perguntas[0].id, doc.perguntas[1].id);

      final semContar = await repo.verificar(doc.id, escolha, 0, contar: false);
      expect(semContar.certa, isFalse);
      expect((await repo.documento(doc.id))!.respondidas, 0);

      expect((await repo.verificar(doc.id, escolha, 1)).certa, isTrue);
      final correcao = await repo.comparar(doc.id, aberta, 'protege');
      expect(correcao.respostaModelo, membrana.resposta);
      var atual = (await repo.documento(doc.id))!;
      expect(atual.terminado, isTrue);
      expect(atual.detalhe, '2 perguntas · 100% certas');

      atual = await repo.recomecar(doc.id);
      expect(atual.respondidas, 0);

      await repo.reportar(doc.id, escolha, MotivoReporte.ofensivo);
      atual = (await repo.documento(doc.id))!;
      expect(atual.ativas.map((p) => p.id), [aberta]);

      await repo.apagar(doc.id);
      expect(await repo.documentos(), isEmpty);
    });

    test('não corrige perguntas de outros documentos', () async {
      final repo = repositorio();
      final doc = await repo.criar(celulaLida, pedido);
      expect(
        () => repo.verificar(doc.id, 'outra-1', 0),
        throwsA(isA<StateError>()),
      );
      expect(
        () => repo.comparar(doc.id, doc.perguntas.first.id, 'x'),
        throwsA(isA<StateError>()),
      );
    });

    test('guarda e lê o documento em JSON', () {
      final original = documentosEstudar().first
        ..reportes['bio-3'] = MotivoReporte.outro;
      final lido = DocumentoGuardado.deJson(
        jsonDecode(jsonEncode(original.toJson())) as Map<String, Object?>,
      );
      final cliente = lido.paraCliente();
      expect(cliente.titulo, 'Biologia · Célula.pdf');
      expect(cliente.perguntas, hasLength(10));
      expect(cliente.reportadas, {'bio-3'});
      expect(cliente.respostas['bio-9'], isFalse);
      expect(lido.pergunta('bio-1')?.certa, 0);
    });
  });

  group('domínio', () {
    test('tamanhos e páginas', () {
      expect(textoTamanho(500), '1 KB');
      expect(textoTamanho(1258291), '1,2 MB');
      expect(celulaLida.detalhe, '6 páginas · 1,2 MB');
      expect(TipoFicheiro.deNome('a.PDF'), TipoFicheiro.pdf);
      expect(TipoFicheiro.deNome('a.doc'), isNull);
      expect(TipoFicheiro.deNome('sem-extensao'), isNull);
    });

    test('o texto para a IA cabe no limite, com as páginas marcadas', () {
      final longo = DocumentoLido(
        nome: 'x.pdf',
        tipo: TipoFicheiro.pdf,
        tamanho: 1,
        paginas: [List.filled(5000, 'a').join(), '', 'fim'],
      );
      final texto = longo.textoParaIa(limite: 100);
      expect(texto, startsWith('[página 1]\n${'a' * 50}\n\n[página 3]'));
      expect(texto, endsWith('fim'));
    });

    test('o detalhe dos documentos de Estudar', () {
      final [bio, his] = [for (final d in documentosEstudar()) d.paraCliente()];
      expect(bio.detalhe, '10 perguntas · 80% certas');
      expect(his.detalhe, '8 abertas · por acabar');
      expect(bio.erradas.map((p) => p.id), ['bio-9', 'bio-10']);
      expect(his.porResponder, hasLength(6));
    });

    test('o tempo do FimEstudo', () {
      ResultadoEstudo com(Duration tempo) => ResultadoEstudo(
        documento: 'd',
        certas: 0,
        total: 0,
        xp: 0,
        tempo: tempo,
        temErros: false,
      );
      expect(com(const Duration(seconds: 20)).textoTempo, '1 min');
      expect(com(const Duration(minutes: 6, seconds: 10)).textoTempo, '6 min');
    });

    test('a sessão: escolher, escrever, corrigir e saltar', () {
      final doc = documentoAberta().paraCliente();
      var sessao = SessaoEstudo(
        documento: doc,
        perguntas: doc.porResponder,
        antes: doc.respondidas,
      );
      expect((sessao.numero, sessao.total), (4, 10));
      expect(sessao.atual.aberta, isTrue);
      expect(sessao.podeVerificar, isFalse);
      sessao = sessao.escrever('  ');
      expect(sessao.podeVerificar, isFalse);
      sessao = sessao.escrever('Protege a célula');
      expect(sessao.podeVerificar, isTrue);
      sessao = sessao.corrigirAberta(
        const CorrecaoAberta(certa: true, respostaModelo: 'm'),
      );
      expect((sessao.certas, sessao.respondidas), (1, 1));
      expect(sessao.escrever('outra'), same(sessao));
      sessao = sessao.seguinte().saltar();
      expect(sessao.numero, 6);
      sessao = sessao.escolher(2);
      expect(sessao.escolhida, isNull, reason: 'a 6.ª é aberta');
      final escolha = SessaoEstudo(
        documento: doc,
        perguntas: [doc.perguntas.first],
      ).escolher(1).corrigir(const Correcao(escolhida: 1, indiceCerto: 0));
      expect((escolha.certas, escolha.respondidas), (0, 1));
    });
  });
}

/// Um ZIP com [ficheiros] (texto UTF-8), guardados ou comprimidos.
Uint8List _zip(Map<String, String> ficheiros, {bool comprimir = false}) {
  final saida = BytesBuilder();
  final central = BytesBuilder();
  void u16(BytesBuilder b, int v) =>
      b.add((ByteData(2)..setUint16(0, v, Endian.little)).buffer.asUint8List());
  void u32(BytesBuilder b, int v) =>
      b.add((ByteData(4)..setUint32(0, v, Endian.little)).buffer.asUint8List());

  for (final MapEntry(key: nome, value: texto) in ficheiros.entries) {
    final dados = utf8.encode(texto);
    final guardado = comprimir ? ZLibEncoder(raw: true).convert(dados) : dados;
    final nomeBytes = utf8.encode(nome);
    final inicio = saida.length;
    u32(saida, 0x04034b50);
    for (final v in [20, 0, comprimir ? 8 : 0, 0, 0]) {
      u16(saida, v);
    }
    for (final v in [0, guardado.length, dados.length]) {
      u32(saida, v);
    }
    u16(saida, nomeBytes.length);
    u16(saida, 0);
    saida
      ..add(nomeBytes)
      ..add(guardado);

    u32(central, 0x02014b50);
    for (final v in [20, 20, 0, comprimir ? 8 : 0, 0, 0]) {
      u16(central, v);
    }
    for (final v in [0, guardado.length, dados.length]) {
      u32(central, v);
    }
    for (final v in [nomeBytes.length, 0, 0, 0, 0]) {
      u16(central, v);
    }
    u32(central, 0);
    u32(central, inicio);
    central.add(nomeBytes);
  }
  final inicioCentral = saida.length;
  final tamanhoCentral = central.length;
  saida.add(central.takeBytes());
  u32(saida, 0x06054b50);
  for (final v in [0, 0, ficheiros.length, ficheiros.length]) {
    u16(saida, v);
  }
  u32(saida, tamanhoCentral);
  u32(saida, inicioCentral);
  u16(saida, 0);
  return saida.takeBytes();
}
