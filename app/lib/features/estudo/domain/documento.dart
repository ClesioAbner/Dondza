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

  /// Um PDF com menos letras do que isto é só imagem (ErroFicheiro, fotografias).
  static const letrasMinimas = 40;
}

/// O ficheiro que o aluno escolheu no seletor do Android.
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

  /// «12 páginas» (Nova sessão).
  String get detalhe => textoPaginas(totalPaginas);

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

/// «1 página», «12 páginas».
String textoPaginas(int paginas) =>
    paginas == 1 ? '1 página' : '$paginas páginas';

/// O que impede de ler um ficheiro (`12-ficheiro-ilegivel`): o mesmo
/// ecrã, com outra frase.
enum ProblemaFicheiro {
  /// Sem texto para ler: fotografias (o servidor tenta a leitura de
  /// imagem antes, quando a tiver).
  fotografias(
    'escuras e tremidas',
    'As páginas são fotografias escuras ou tremidas. Tira-as outra vez '
        'com luz, ou envia o PDF original.',
  ),
  palavraPasse(
    'com palavra-passe',
    'O ficheiro tem palavra-passe. Tira-a e envia-o outra vez.',
  ),
  grande('mais de 10 MB', 'O ficheiro passa de 10 MB. Envia um mais pequeno.'),
  vazio('vazio', 'O ficheiro está vazio. Escolhe outro.'),
  semRede('por enviar', 'Estás sem internet. Liga-te e envia outra vez.'),
  outro(
    'não se consegue abrir',
    'Só consigo ler PDF ou Word, até 10 MB. Envia o ficheiro original.',
  );

  const ProblemaFicheiro(this.detalhe, this.texto);

  /// Por baixo do nome: «6 páginas, sem texto legível».
  final String detalhe;

  /// A frase do ecrã.
  final String texto;

  static ProblemaFicheiro deNome(String? nome) =>
      values.asNameMap()[nome] ?? outro;
}

/// Porque é que um documento não se pode usar.
sealed class ErroDocumento implements Exception {
  const ErroDocumento();

  ProblemaFicheiro get problema;
}

/// Não é PDF nem DOCX, passa de 10 MB, está vazio, com palavra-passe ou
/// estragado.
final class FicheiroInvalido extends ErroDocumento {
  const FicheiroInvalido([this.problema = ProblemaFicheiro.outro]);

  @override
  final ProblemaFicheiro problema;
}

/// Um PDF só com imagens, sem texto para ler.
final class PdfSemTexto extends ErroDocumento {
  const PdfSemTexto({this.paginas});

  /// As páginas do PDF, para «6 páginas, escuras e tremidas».
  final int? paginas;

  @override
  ProblemaFicheiro get problema => ProblemaFicheiro.fotografias;
}
