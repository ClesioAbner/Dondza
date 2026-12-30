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
import 'package:dondza/features/estudo/widgets/excerto_documento.dart';
import 'package:dondza/features/estudo/widgets/regua.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/dados_estudo.dart';
import '../support/sessao.dart';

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
      expect(doc.nome, 'A célula.pdf');
      expect(doc.perguntas.map((p) => p.id), ['${doc.id}-1', '${doc.id}-2']);
      expect(doc.perguntas.last.aberta, isTrue);
      expect(doc.respondidas, 0);
      expect(doc.percentagem, isNull);
      expect(doc.paginas, 12);
      expect(doc.criado, DateTime(2026, 12, 25));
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
      expect(atual.percentagem, 100);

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
      expect(cliente.titulo, 'Biologia, a célula');
      expect(cliente.paginas, 12);
      expect(cliente.criado, DateTime(2026, 12, 19, 18));
      expect(cliente.perguntas, hasLength(10));
      expect(cliente.reportadas, {'bio-3'});
      expect(cliente.respostas['bio-9'], isFalse);
      expect(lido.pergunta('bio-1')?.certa, 0);
    });
  });

  group('domínio', () {
    test('páginas e tipos de ficheiro', () {
      expect(textoPaginas(1), '1 página');
      expect(celulaLida.detalhe, '12 páginas');
      expect(tituloDoFicheiro('A célula.pdf'), 'A célula');
      expect(tituloDoFicheiro('.oculto'), '.oculto');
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

    test('os documentos de Estudar: título, detalhe e anel', () {
      final [bio, his, fis] = [
        for (final d in documentosEstudar()) d.paraCliente(),
      ];
      expect(bio.titulo, 'Biologia, a célula');
      expect(bio.detalheLista(agoraTeste), '12 páginas, ontem');
      expect(his.detalheLista(agoraTeste), '8 páginas, sexta');
      expect(fis.detalheLista(agoraTeste), '5 páginas, segunda');
      expect(
        [bio.percentagem, his.percentagem, fis.percentagem],
        [80, 60, null],
      );
      expect(bio.erradas.map((p) => p.id), ['bio-9', 'bio-10']);
      expect(fis.respondidas, 0);

      // Antes de se saberem as páginas e a data, o detalhe fica vazio.
      const antigo = DocumentoEstudo(id: 'x', nome: 'x.pdf', perguntas: []);
      expect(antigo.detalheLista(agoraTeste), '');
      expect(antigo.titulo, 'x');
    });

    test('quando foi: hoje, ontem, a semana e depois a data', () {
      DateTime dia(int d) => DateTime(2026, 12, d, 23);
      expect(quandoFoi(dia(20), agoraTeste), 'hoje');
      expect(quandoFoi(dia(19), agoraTeste), 'ontem');
      expect(quandoFoi(dia(19), DateTime(2026, 12, 20, 0, 1)), 'ontem');
      expect(quandoFoi(dia(14), agoraTeste), 'segunda');
      expect(quandoFoi(dia(13), agoraTeste), '13 de dez.');
      expect(quandoFoi(DateTime(2026, 5, 2), agoraTeste), '2 de maio');
    });

    test('Nova sessão: máximo, começo, tempo e botão', () {
      expect(RegrasEstudo.maximoPara(1), 3);
      expect(RegrasEstudo.maximoPara(0), 1);
      expect(RegrasEstudo.maximoPara(12), 30);
      expect(RegrasEstudo.maximoPara(400), 30);

      expect(RegrasEstudo.quantidadeParaComecar(30), 10);
      expect(RegrasEstudo.quantidadeParaComecar(3), 3);
      expect(RegrasEstudo.quantidadeParaComecar(30, ultima: 16), 16);
      expect(RegrasEstudo.quantidadeParaComecar(12, ultima: 30), 12);

      expect(RegrasEstudo.tempoPara(1), 'cerca de 1 minuto');
      expect(RegrasEstudo.tempoPara(10), 'cerca de 6 minutos');
      expect(RegrasEstudo.tempoPara(15), 'cerca de 9 minutos');
      expect(RegrasEstudo.tempoPara(30), 'cerca de 18 minutos');

      expect(RegrasEstudo.botaoCriar(1), 'Criar 1 pergunta');
      expect(RegrasEstudo.botaoCriar(10), 'Criar 10 perguntas');
    });

    test('os números da régua', () {
      expect(Regua.numeros(1), [1]);
      expect(Regua.numeros(3), [1, 2, 3]);
      expect(Regua.numeros(5), [1, 2, 3, 4, 5]);
      expect(Regua.numeros(12), [5, 12]);
      expect(Regua.numeros(16), [5, 10, 16]);
      expect(Regua.numeros(30), [5, 10, 15, 20, 25, 30]);
    });

    test('o resultado: o tempo e «Marrar as 2 que falhei»', () {
      ResultadoEstudo com(Duration tempo) =>
          ResultadoEstudo(documento: 'd', marcas: const [], tempo: tempo);
      expect(com(const Duration(seconds: 20)).textoTempo, '1 minuto');
      expect(
        com(const Duration(minutes: 6, seconds: 10)).textoTempo,
        '6 minutos',
      );
      expect(resultadoPng.textoMarrar, 'Marrar as 2 que falhei');
      expect((resultadoPng.certas, resultadoPng.total), (8, 10));
      expect(resultadoPng.falhadas.first.detalhe, 'Pergunta 3, página 3');
    });

    test('as ideias: os títulos da comparação', () {
      CorrecaoAberta com(List<bool> ditas) => CorrecaoAberta(
        certa: ditas.every((d) => d),
        respostaModelo: 'm',
        ideias: [for (final d in ditas) (texto: 'i', dita: d)],
      );
      expect(com([true, true]).titulo, 'Disseste as duas ideias.');
      expect(com([true, false]).titulo, 'Faltou uma ideia.');
      expect(com([false, false]).titulo, 'Ainda não é isto.');
      expect(com([true, false, false]).titulo, 'Faltaram 2 ideias.');
      expect(com([false, true]).aceite().certa, isTrue);
    });

    test('o gerador local: ideias ditas por palavras importantes', () async {
      final gerador = GeradorLocal();
      expect(
        await gerador.ideiasDitas(
          pergunta: membrana.enunciado,
          ideias: membrana.ideias,
          resposta: respostaMembrana,
        ),
        [true, true],
      );
      expect(
        await gerador.ideiasDitas(
          pergunta: membrana.enunciado,
          ideias: membrana.ideias,
          resposta: 'Separa a célula do exterior.',
        ),
        [true, false],
      );
    });

    test('o excerto: os destaques sublinhados, sem se sobreporem', () {
      final partes = partesSublinhadas(
        const ExcertoDocumento(
          texto: textoMembrana,
          destaques: ['separa a célula do meio exterior', 'regula as trocas'],
        ),
      );
      expect(partes.map((p) => p.text).join(), textoMembrana);
      expect(
        [
          for (final p in partes)
            if (p.style != null) p.text,
        ],
        ['separa a célula do meio exterior', 'regula as trocas'],
      );
    });

    test('a figura: só com 600 píxeis e o círculo só com a posição', () {
      expect(figuraCelula.mostrar, isTrue);
      expect(figuraCelula.temCirculo, isTrue);
      expect(
        const FiguraPergunta(url: 'u', largura: 599, altura: 400).mostrar,
        isFalse,
      );
      final lida = FiguraPergunta.deJson(figuraCelula.toJson())!;
      expect((lida.x, lida.raio), (figuraCelula.x, figuraCelula.raio));
      expect(FiguraPergunta.deJson({'url': 'u', 'largura': 900}), isNull);
    });

    test('a sessão: escolher, escrever, corrigir e saltar', () {
      final doc = documentoAberta().paraCliente();
      var sessao = SessaoEstudo(
        documento: doc,
        perguntas: doc.porResponder,
        marcasAntes: const [true, true, true],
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
      expect(sessao.resultados, [true]);
      expect(sessao.marcas, [true, true, true, true]);
      expect(sessao.escrever('outra'), same(sessao));
      // «É ofensiva»: a 5.ª sai e o total desce.
      sessao = sessao.seguinte().saltar();
      expect((sessao.numero, sessao.total), (5, 9));
      sessao = sessao.escolher(2);
      expect(sessao.escolhida, isNull, reason: 'a seguinte é aberta');
    });

    test('a que falhou volta uma vez no fim e não muda a nota', () {
      final doc = documentoQuizDoc().paraCliente();
      var sessao = SessaoEstudo(
        documento: doc,
        perguntas: doc.porResponder.take(2).toList(),
      );
      final primeira = sessao.atual;
      sessao = sessao
          .escolher(3)
          .corrigir(
            const CorrecaoEstudo(
              correcao: Correcao(escolhida: 3, indiceCerto: 1),
            ),
          );
      expect(sessao.perguntas, hasLength(3));
      expect(sessao.perguntas.last, same(primeira));
      expect(sessao.falhadas.single.numero, 1);
      sessao = sessao
          .seguinte()
          .escolher(0)
          .corrigir(
            const CorrecaoEstudo(
              correcao: Correcao(escolhida: 0, indiceCerto: 0),
            ),
          );
      sessao = sessao.seguinte();
      expect(sessao.repeticao, isTrue);
      expect(sessao.numero, 2, reason: 'a contagem fica na última');
      // Errar outra vez não a faz voltar nem muda a nota.
      sessao = sessao
          .escolher(3)
          .corrigir(
            const CorrecaoEstudo(
              correcao: Correcao(escolhida: 3, indiceCerto: 1),
            ),
          );
      expect(sessao.perguntas, hasLength(3));
      expect(sessao.resultados, [false, true]);
      expect(sessao.seguinte().terminada, isTrue);
    });

    test('«Não concordo»: conta como certa e já não volta', () {
      final doc = documentoAberta().paraCliente();
      var sessao = SessaoEstudo(
        documento: doc,
        perguntas: doc.porResponder.take(1).toList(),
      );
      sessao = sessao
          .escrever('nada')
          .corrigirAberta(
            const CorrecaoAberta(certa: false, respostaModelo: 'm'),
          );
      expect(sessao.perguntas, hasLength(2));
      sessao = sessao.discordar();
      expect(sessao.correcaoAberta!.certa, isTrue);
      expect(sessao.resultados, [true]);
      expect(sessao.falhadas, isEmpty);
      expect(sessao.perguntas, hasLength(1));
      expect(sessao.seguinte().terminada, isTrue);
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
