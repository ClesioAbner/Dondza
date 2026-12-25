import 'dart:convert';
import 'dart:io' show ZLibDecoder;
import 'dart:typed_data';

/// Lê o texto de um DOCX, sem pacotes.
///
/// Um DOCX é um ZIP: o texto está em `word/document.xml` (parágrafos
/// `<w:p>` com o texto em `<w:t>`) e o número de páginas, se o Word o
/// guardou, em `docProps/app.xml`. Um ficheiro que não é assim lança
/// [FormatException].
({List<String> paginas, int? totalPaginas}) lerDocx(Uint8List bytes) {
  final zip = _Zip(bytes);
  final documento = zip.ler('word/document.xml');
  if (documento == null) {
    throw const FormatException('Não é um DOCX: falta word/document.xml.');
  }
  final propriedades = zip.ler('docProps/app.xml');
  final paginas = propriedades == null
      ? null
      : RegExp(r'<Pages>(\d+)</Pages>').firstMatch(propriedades)?.group(1);
  return (paginas: _paginas(documento), totalPaginas: int.tryParse('$paginas'));
}

/// O texto, partido nas quebras de página que o Word guarda.
List<String> _paginas(String xml) {
  final paginas = <String>[];
  final pagina = StringBuffer();
  final paragrafo = StringBuffer();

  void fecharParagrafo() {
    final texto = paragrafo.toString().trim();
    if (texto.isNotEmpty) pagina.writeln(texto);
    paragrafo.clear();
  }

  void fecharPagina() {
    fecharParagrafo();
    paginas.add(pagina.toString().trim());
    pagina.clear();
  }

  for (final marca in _marcas.allMatches(xml)) {
    final texto = marca.group(1);
    final tag = marca.group(0)!;
    if (texto != null) {
      paragrafo.write(_entidades(texto));
    } else if (tag == '<w:tab/>') {
      paragrafo.write(' ');
    } else if (tag == '</w:p>') {
      fecharParagrafo();
    } else {
      fecharPagina();
    }
  }
  fecharPagina();
  // Uma quebra no fim (ou no início) não faz uma página vazia.
  while (paginas.length > 1 && paginas.last.isEmpty) {
    paginas.removeLast();
  }
  if (paginas.length > 1 && paginas.first.isEmpty) paginas.removeAt(0);
  return paginas;
}

/// O texto (`<w:t>`), os tabs, os fins de parágrafo e as quebras de página
/// (a que se escreveu e a que o Word desenhou da última vez).
final _marcas = RegExp(
  r'<w:t(?:\s[^>]*)?>([^<]*)</w:t>|<w:tab/>|</w:p>'
  r'|<w:br\b[^>]*w:type="page"[^>]*/>|<w:lastRenderedPageBreak/>',
);

final _entidade = RegExp(r'&(#x[0-9a-fA-F]+|#\d+|amp|lt|gt|quot|apos);');

String _entidades(String texto) => texto.replaceAllMapped(_entidade, (m) {
  final nome = m.group(1)!;
  return switch (nome) {
    'amp' => '&',
    'lt' => '<',
    'gt' => '>',
    'quot' => '"',
    'apos' => "'",
    _ when nome.startsWith('#x') => String.fromCharCode(
      int.parse(nome.substring(2), radix: 16),
    ),
    _ => String.fromCharCode(int.parse(nome.substring(1))),
  };
});

/// Um leitor de ZIP mínimo: o directório central e as entradas guardadas
/// (método 0) ou comprimidas (método 8, deflate).
class _Zip {
  _Zip(this._bytes) : _dados = ByteData.sublistView(_bytes);

  final Uint8List _bytes;
  final ByteData _dados;

  static const _fimDirectorio = 0x06054b50;
  static const _entradaDirectorio = 0x02014b50;
  static const _cabecalhoLocal = 0x04034b50;

  int _u16(int i) => _dados.getUint16(i, Endian.little);
  int _u32(int i) => _dados.getUint32(i, Endian.little);

  void _confirmar(bool condicao) {
    if (!condicao) throw const FormatException('ZIP estragado.');
  }

  /// O texto (UTF-8) da entrada [nome]; `null` se não existe.
  String? ler(String nome) {
    _confirmar(_bytes.length >= 22);
    // O fim do directório central está nos últimos 22 bytes, mais o
    // comentário (até 65 535).
    var fim = _bytes.length - 22;
    final limite = fim - 0xFFFF < 0 ? 0 : fim - 0xFFFF;
    while (fim >= limite && _u32(fim) != _fimDirectorio) {
      fim--;
    }
    _confirmar(fim >= limite);
    final entradas = _u16(fim + 10);
    var i = _u32(fim + 16);
    for (var n = 0; n < entradas; n++) {
      _confirmar(i + 46 <= _bytes.length && _u32(i) == _entradaDirectorio);
      final metodo = _u16(i + 10);
      final comprimido = _u32(i + 20);
      final tamanhoNome = _u16(i + 28);
      final local = _u32(i + 42);
      final nomeEntrada = utf8.decode(
        _bytes.sublist(i + 46, i + 46 + tamanhoNome),
        allowMalformed: true,
      );
      if (nomeEntrada == nome) {
        return utf8.decode(
          _conteudo(local, metodo, comprimido),
          allowMalformed: true,
        );
      }
      i += 46 + tamanhoNome + _u16(i + 30) + _u16(i + 32);
    }
    return null;
  }

  List<int> _conteudo(int local, int metodo, int comprimido) {
    _confirmar(local + 30 <= _bytes.length && _u32(local) == _cabecalhoLocal);
    final inicio = local + 30 + _u16(local + 26) + _u16(local + 28);
    _confirmar(inicio + comprimido <= _bytes.length);
    final dados = Uint8List.sublistView(_bytes, inicio, inicio + comprimido);
    return switch (metodo) {
      0 => dados,
      8 => ZLibDecoder(raw: true).convert(dados),
      _ => throw const FormatException('Compressão do ZIP não suportada.'),
    };
  }
}
