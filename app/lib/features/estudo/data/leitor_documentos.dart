import 'dart:io' show Directory;
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx_engine/pdfrx_engine.dart';

import '../domain/documento.dart';
import 'leitor_docx.dart';

/// Lê o texto do ficheiro escolhido, no telemóvel: só o texto segue para a
/// IA. Lança [FicheiroInvalido] ou [PdfSemTexto] (o ErroFicheiro).
abstract interface class LeitorDocumentos {
  Future<DocumentoLido> ler(FicheiroEscolhido ficheiro);
}

/// O texto de cada página de um PDF.
typedef LerPdf = Future<List<String>> Function(Uint8List bytes);

/// O texto de um DOCX e as páginas que o Word diz ter.
typedef LerDocx = Future<({List<String> paginas, int? totalPaginas})> Function(
  Uint8List bytes,
);

class LeitorDocumentosLocal implements LeitorDocumentos {
  const LeitorDocumentosLocal({
    this._lerPdf = lerTextoPdf,
    this._lerDocx = _lerDocxAParte,
  });

  final LerPdf _lerPdf;
  final LerDocx _lerDocx;

  @override
  Future<DocumentoLido> ler(FicheiroEscolhido ficheiro) async {
    final tipo = TipoFicheiro.deNome(ficheiro.nome);
    final bytes = ficheiro.bytes;
    if (bytes == null || ficheiro.tamanho > LimitesDocumento.bytes) {
      throw const FicheiroInvalido(ProblemaFicheiro.grande);
    }
    if (bytes.isEmpty) throw const FicheiroInvalido(ProblemaFicheiro.vazio);
    if (tipo == null) throw const FicheiroInvalido();
    final List<String> paginas;
    int? totalPaginas;
    try {
      switch (tipo) {
        case TipoFicheiro.pdf:
          paginas = await _lerPdf(bytes);
        case TipoFicheiro.docx:
          final docx = await _lerDocx(bytes);
          paginas = docx.paginas;
          totalPaginas = docx.totalPaginas;
      }
    } on Object catch (erro) {
      // Protegido por palavra-passe, estragado ou com outra extensão.
      throw FicheiroInvalido(
        '$erro'.toLowerCase().contains('password')
            ? ProblemaFicheiro.palavraPasse
            : ProblemaFicheiro.outro,
      );
    }
    final letras = paginas.fold(0, (soma, p) => soma + _letras(p));
    if (letras < LimitesDocumento.letrasMinimas) {
      throw tipo == TipoFicheiro.pdf
          ? PdfSemTexto(paginas: paginas.length)
          : const FicheiroInvalido(ProblemaFicheiro.vazio);
    }
    return DocumentoLido(
      nome: ficheiro.nome,
      tipo: tipo,
      tamanho: ficheiro.tamanho,
      paginas: paginas,
      totalPaginas: totalPaginas,
    );
  }

  static final _letra = RegExp(r'\p{L}', unicode: true);

  static int _letras(String texto) => _letra.allMatches(texto).length;
}

/// O DOCX lê-se noutro isolate, para não prender o ecrã.
Future<({List<String> paginas, int? totalPaginas})> _lerDocxAParte(
  Uint8List bytes,
) => Isolate.run(() => lerDocx(bytes));

/// Lê o texto de cada página com o PDFium (pacote pdfrx_engine).
Future<List<String>> lerTextoPdf(Uint8List bytes) async {
  await pdfrxInitialize(tmpPath: Directory.systemTemp.path);
  final documento = await PdfDocument.openData(bytes);
  try {
    return [
      for (final pagina in documento.pages)
        await pagina.loadSearchText(ensureLoaded: true) ?? '',
    ];
  } finally {
    await documento.dispose();
  }
}

final leitorDocumentosProvider = Provider<LeitorDocumentos>(
  (_) => const LeitorDocumentosLocal(),
);
