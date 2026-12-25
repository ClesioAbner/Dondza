import 'dart:typed_data';

/// Os ficheiros que se podem enviar (Enviar): PDF ou DOCX.
enum TipoFicheiro {
  pdf,
  docx;

  /// O tipo pela extensão do nome (`Célula.PDF` → [pdf]); `null` se não
  /// é aceite.
  static TipoFicheiro? deNome(String nome) {
    final ponto = nome.lastIndexOf('.');
    if (ponto < 0) return null;
    return values.asNameMap()[nome.substring(ponto + 1).toLowerCase()];
  }
}

/// Os limites do estudo com documentos.
abstract final class LimitesDocumento {
  /// «PDF ou DOCX, até 10 MB».
  static const bytes = 10 * 1024 * 1024;

  /// O texto mandado à IA: cerca de 7 000 tokens, dentro do limite por
  /// minuto do plano gratuito do Groq.
  static const caracteresIa = 28000;

  /// Um PDF com menos letras do que isto é só imagem (ErroScan).
  static const letrasMinimas = 40;
}

/// O ficheiro que o aluno escolheu no selector do Android.
class FicheiroEscolhido {
  const FicheiroEscolhido({
    required this.nome,
    required this.tamanho,
    this.bytes,
  });

  final String nome;

  /// Em bytes.
  final int tamanho;

  /// O conteúdo; `null` quando passa de [LimitesDocumento.bytes] (o Android
  /// nem o chega a ler).
  final Uint8List? bytes;
}

/// O texto de um documento, já lido no telemóvel.
class DocumentoLido {
  const DocumentoLido({
    required this.nome,
    required this.tipo,
    required this.tamanho,
    required this.paginas,
    this._totalPaginas,
  });

  final String nome;
  final TipoFicheiro tipo;
  final int tamanho;

  /// O texto de cada página. No DOCX, as páginas são as quebras que o Word
  /// guarda no ficheiro.
  final List<String> paginas;

  /// As páginas que o Word diz ter (no DOCX), se as diz.
  final int? _totalPaginas;

  int get totalPaginas => _totalPaginas ?? paginas.length;

  /// «6 páginas · 1,2 MB» (Opcoes).
  String get detalhe {
    final paginas = totalPaginas == 1 ? '1 página' : '$totalPaginas páginas';
    return '$paginas · ${textoTamanho(tamanho)}';
  }

  /// O texto para a IA, com «[página N]» antes de cada página, para as
  /// perguntas dizerem de onde vêm. Se passa de [limite], cada página
  /// leva a mesma parte.
  String textoParaIa({int limite = LimitesDocumento.caracteresIa}) {
    final comTexto = [
      for (final (i, texto) in paginas.indexed)
        if (texto.trim().isNotEmpty) (numero: i + 1, texto: texto.trim()),
    ];
    if (comTexto.isEmpty) return '';
    final parte = limite ~/ comTexto.length;
    return [
      for (final pagina in comTexto)
        '[página ${pagina.numero}]\n'
            '${pagina.texto.length > parte ? pagina.texto.substring(0, parte) : pagina.texto}',
    ].join('\n\n');
  }
}

/// «1,2 MB» ou «340 KB».
String textoTamanho(int bytes) {
  const mega = 1024 * 1024;
  if (bytes < mega) return '${(bytes / 1024).ceil()} KB';
  return '${(bytes / mega).toStringAsFixed(1).replaceAll('.', ',')} MB';
}

/// Porque é que um documento não se pode usar.
sealed class ErroDocumento implements Exception {
  const ErroDocumento();
}

/// Não é PDF nem DOCX, passa de 10 MB, ou está estragado (ErroFicheiro).
final class FicheiroInvalido extends ErroDocumento {
  const FicheiroInvalido();
}

/// Um PDF só com imagens, sem texto para ler (ErroScan).
final class PdfSemTexto extends ErroDocumento {
  const PdfSemTexto();
}
