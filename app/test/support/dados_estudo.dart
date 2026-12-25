/// Dados de exemplo do estudo com documentos (etapa 5), para testes e
/// capturas: os documentos e as perguntas dos PNG.
library;

import 'package:dondza/features/estudo/controlador_estudo.dart';
import 'package:dondza/features/estudo/data/gerador_perguntas.dart';
import 'package:dondza/features/estudo/data/leitor_documentos.dart';
import 'package:dondza/features/estudo/data/repositorio_estudo.dart';
import 'package:dondza/features/estudo/data/seletor_ficheiros.dart';
import 'package:dondza/features/estudo/domain/documento.dart';
import 'package:dondza/features/estudo/domain/estudo.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/misc.dart';

/// Um gerador que devolve sempre [perguntas] e corrige as abertas com
/// [abertasCertas].
class GeradorFixo implements GeradorPerguntas {
  GeradorFixo(this.perguntas, {this.disciplina, this.abertasCertas = true});

  final List<PerguntaGerada> perguntas;
  final String? disciplina;
  bool abertasCertas;

  /// Uma falha da IA ou da rede no próximo pedido.
  Object? falha;

  /// Os pedidos recebidos.
  final pedidos = <PedidoPerguntas>[];

  @override
  Future<PerguntasGeradas> gerar(
    DocumentoLido documento,
    PedidoPerguntas pedido,
  ) async {
    pedidos.add(pedido);
    if (falha case final erro?) {
      falha = null;
      throw erro;
    }
    return PerguntasGeradas(
      disciplina: disciplina,
      perguntas: perguntas.take(pedido.quantidade).toList(),
    );
  }

  @override
  Future<bool> corrigirAberta({
    required String pergunta,
    required String modelo,
    required String resposta,
  }) async => abertasCertas;
}

/// Um leitor que devolve [documento] ou lança [erro].
class LeitorFixo implements LeitorDocumentos {
  LeitorFixo({this.documento, this.erro});

  final DocumentoLido? documento;
  final ErroDocumento? erro;

  @override
  Future<DocumentoLido> ler(FicheiroEscolhido ficheiro) async {
    if (erro case final erro?) throw erro;
    return documento!;
  }
}

/// «Biologia · Célula.pdf», «6 páginas · 1,2 MB» (Opcoes).
final ficheiroCelula = FicheiroEscolhido(
  nome: 'Biologia · Célula.pdf',
  tamanho: 1258291,
  bytes: Uint8List(8),
);

final celulaLida = DocumentoLido(
  nome: ficheiroCelula.nome,
  tipo: TipoFicheiro.pdf,
  tamanho: ficheiroCelula.tamanho,
  paginas: List.filled(6, 'A célula é a unidade básica da vida.'),
);

/// A pergunta do QuizDoc.
const fotossintese = PerguntaGerada(
  enunciado: 'Em que organelo ocorre a fotossíntese?',
  opcoes: ['Mitocôndria', 'Cloroplasto', 'Núcleo', 'Ribossoma'],
  certa: 1,
  pagina: 3,
);

/// A pergunta da Aberta.
const membrana = PerguntaGerada(
  enunciado: 'Explica para que serve a membrana celular.',
  resposta:
      'A membrana celular controla o que entra e sai da célula e protege-a.',
  pagina: 3,
);

/// Uma escolha múltipla qualquer; a certa é a primeira.
PerguntaGerada escolha(int n) => PerguntaGerada(
  enunciado: 'Pergunta $n?',
  opcoes: ['Certa $n', 'Errada A', 'Errada B', 'Errada C'],
  certa: 0,
  pagina: 1,
);

/// Uma aberta qualquer.
PerguntaGerada aberta(int n) => PerguntaGerada(
  enunciado: 'Explica a ideia $n.',
  resposta: 'A resposta $n.',
  pagina: 2,
);

/// Os dois documentos de Estudar: «10 perguntas · 80% certas» e
/// «8 abertas · por acabar».
List<DocumentoGuardado> documentosEstudar() => [
  DocumentoGuardado(
    id: 'bio',
    nome: 'Célula.pdf',
    disciplina: 'Biologia',
    perguntas: [for (var i = 1; i <= 10; i++) escolha(i)],
    respostas: {for (var i = 1; i <= 10; i++) 'bio-$i': i <= 8},
  ),
  DocumentoGuardado(
    id: 'his',
    nome: 'Apontamentos.docx',
    disciplina: 'História',
    perguntas: [for (var i = 1; i <= 8; i++) aberta(i)],
    respostas: {'his-1': true, 'his-2': true},
  ),
];

/// O documento do QuizDoc: 10 perguntas, 2 respondidas, a 3.ª é a da
/// fotossíntese («3/10»).
DocumentoGuardado documentoQuizDoc() => DocumentoGuardado(
  id: 'bio',
  nome: 'Célula.pdf',
  disciplina: 'Biologia',
  perguntas: [
    escolha(1),
    escolha(2),
    fotossintese,
    for (var i = 4; i <= 10; i++) escolha(i),
  ],
  respostas: {'bio-1': true, 'bio-2': true},
);

/// O documento da Aberta: 10 perguntas, 3 respondidas, a 4.ª é a da
/// membrana («4/10»).
DocumentoGuardado documentoAberta() => DocumentoGuardado(
  id: 'bio',
  nome: 'Célula.pdf',
  disciplina: 'Biologia',
  perguntas: [
    escolha(1),
    escolha(2),
    escolha(3),
    membrana,
    for (var i = 5; i <= 10; i++) aberta(i),
  ],
  respostas: {'bio-1': true, 'bio-2': true, 'bio-3': false},
);

/// O estudo com [iniciais], o [gerador], o [seletor] e o [leitor] dados.
/// [consentiu]: o Consentimento já foi aceite.
List<Override> comEstudo({
  List<DocumentoGuardado> iniciais = const [],
  GeradorPerguntas? gerador,
  SeletorFicheiros? seletor,
  LeitorDocumentos? leitor,
  bool consentiu = false,
}) {
  final repositorio = RepositorioEstudoLocal(
    gerador: gerador ?? GeradorFixo([fotossintese, membrana]),
    iniciais: iniciais,
  );
  if (consentiu) repositorio.consentir();
  return [
    repositorioEstudoProvider.overrideWithValue(repositorio),
    seletorFicheirosProvider.overrideWithValue(
      seletor ?? SeletorFicheirosFalso(ficheiroCelula),
    ),
    leitorDocumentosProvider.overrideWithValue(
      leitor ?? LeitorFixo(documento: celulaLida),
    ),
  ];
}

/// O FimEstudo do PNG: «8/10 certas», «+80 XP», «6 min».
List<Override> comFimEstudo([
  ResultadoEstudo resultado = const ResultadoEstudo(
    documento: 'bio',
    certas: 8,
    total: 10,
    xp: 80,
    tempo: Duration(minutes: 6),
    temErros: true,
  ),
]) => [fimEstudoProvider.overrideWith(() => _FimFixo(resultado))];

class _FimFixo extends ControladorFimEstudo {
  _FimFixo(this._resultado);

  final ResultadoEstudo _resultado;

  @override
  ResultadoEstudo? build() => _resultado;
}
