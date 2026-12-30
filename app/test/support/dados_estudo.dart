/// Dados de exemplo do estudo com documentos (etapa 5), para testes e
/// capturas: os documentos e as perguntas dos PNG.
library;

import 'dart:async';
import 'dart:io';

import 'package:dondza/features/estudo/controlador_estudo.dart';
import 'package:dondza/features/estudo/data/gerador_perguntas.dart';
import 'package:dondza/features/estudo/data/leitor_documentos.dart';
import 'package:dondza/features/estudo/data/repositorio_estudo.dart';
import 'package:dondza/features/estudo/data/seletor_ficheiros.dart';
import 'package:dondza/features/estudo/domain/documento.dart';
import 'package:dondza/features/estudo/domain/estudo.dart';
import 'package:dondza/features/estudo/widgets/figura_documento.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show MemoryImage;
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

  /// Quais as ideias ditas; sem nada, todas como [abertasCertas].
  List<bool>? ditas;

  @override
  Future<List<bool>> ideiasDitas({
    required String pergunta,
    required List<String> ideias,
    required String resposta,
  }) async => ditas ?? [for (final _ in ideias) abertasCertas];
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

/// «A célula.pdf», «12 páginas» (Nova sessão).
final ficheiroCelula = FicheiroEscolhido(
  nome: 'A célula.pdf',
  tamanho: 1258291,
  bytes: Uint8List(8),
);

final celulaLida = DocumentoLido(
  nome: ficheiroCelula.nome,
  tipo: TipoFicheiro.pdf,
  tamanho: ficheiroCelula.tamanho,
  paginas: [
    paginaOrganelos,
    for (var i = 2; i <= 12; i++) 'A célula é a unidade básica da vida.',
  ],
);

/// A primeira página dos apontamentos (A criar). Só para os testes: a
/// célula das imagens de referência é um exemplo, não vai nos assets.
const paginaOrganelos =
    'Os organelos\n'
    'A célula vegetal tem parede celular, um vacúolo grande e '
    'cloroplastos.\n'
    'A fotossíntese ocorre nos cloroplastos, que têm clorofila.\n'
    'As mitocôndrias fazem a respiração celular e libertam energia.\n'
    'O núcleo guarda o material genético.\n'
    'A membrana plasmática controla o que entra e o que sai.\n'
    'Os ribossomas produzem as proteínas.';

/// O recorte da célula vegetal (`5-pergunta-com-figura`), com o círculo
/// no cloroplasto. Nos testes vem de `test/fixtures/estudo/celula.png`.
const figuraCelula = FiguraPergunta(
  url: 'teste://celula.png',
  largura: 980,
  altura: 680,
  x: 0.553,
  y: 0.169,
  raio: 0.097,
);

/// A pergunta com figura (`5`, `7-certa`, `8-errada`).
const fotossintese = PerguntaGerada(
  enunciado: 'Que organelo é este?',
  opcoes: ['Mitocôndria', 'Cloroplasto', 'Núcleo', 'Vacúolo'],
  certa: 1,
  pagina: 3,
  figura: figuraCelula,
  excerto:
      'A fotossíntese ocorre nos cloroplastos, organelos com clorofila, o '
      'pigmento que lhes dá a cor verde. É neles que a planta usa a luz do '
      'Sol para produzir o alimento.',
  destaques: ['fotossíntese ocorre nos cloroplastos'],
  explicacao: 'É no cloroplasto que a planta faz o alimento.',
);

/// A pergunta sem figura (`6-pergunta-sem-figura`).
const energia = PerguntaGerada(
  enunciado: 'Que organelo liberta a energia de que a célula precisa?',
  opcoes: ['Mitocôndria', 'Cloroplasto', 'Núcleo', 'Vacúolo'],
  certa: 0,
  pagina: 3,
  excerto: 'As mitocôndrias fazem a respiração celular e libertam energia.',
  destaques: ['libertam energia'],
);

/// A pergunta de escrever (`9-escrever`, `10-comparar`), com duas ideias.
const membrana = PerguntaGerada(
  enunciado: 'Para que serve a membrana plasmática?',
  resposta: textoMembrana,
  excerto: textoMembrana,
  pagina: 4,
  destaques: ['separa a célula do meio exterior', 'regula as trocas'],
  ideias: ['Separa a célula do exterior', 'Controla o que entra e sai'],
);

const textoMembrana =
    'A membrana plasmática separa a célula do meio exterior e regula as '
    'trocas de substâncias entre os dois.';

/// O que se escreve em `9-escrever`.
const respostaMembrana =
    'Separa a célula do exterior e controla o que entra e o que sai';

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

/// Os três documentos de Estudar, o mais recente primeiro (com o relógio
/// dos testes, domingo 20): «Biologia, a célula» de ontem com 80 %,
/// «História, apontamentos» de sexta com 60 % e «Física, movimento» de
/// segunda, por começar.
List<DocumentoGuardado> documentosEstudar() => [
  DocumentoGuardado(
    id: 'bio',
    nome: 'a célula.pdf',
    disciplina: 'Biologia',
    perguntas: [for (var i = 1; i <= 10; i++) escolha(i)],
    respostas: {for (var i = 1; i <= 10; i++) 'bio-$i': i <= 8},
    paginas: 12,
    criado: DateTime(2026, 12, 19, 18),
  ),
  DocumentoGuardado(
    id: 'his',
    nome: 'apontamentos.docx',
    disciplina: 'História',
    perguntas: [for (var i = 1; i <= 5; i++) aberta(i)],
    respostas: {for (var i = 1; i <= 5; i++) 'his-$i': i <= 3},
    paginas: 8,
    criado: DateTime(2026, 12, 18, 9),
  ),
  DocumentoGuardado(
    id: 'fis',
    nome: 'movimento.pdf',
    disciplina: 'Física',
    perguntas: [for (var i = 1; i <= 6; i++) escolha(i)],
    paginas: 5,
    criado: DateTime(2026, 12, 14, 20),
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

/// O documento sem figura: 10 perguntas, 5 certas, a 6.ª é a da energia
/// («6 de 10»).
DocumentoGuardado documentoSemFigura() => DocumentoGuardado(
  id: 'bio',
  nome: 'Célula.pdf',
  disciplina: 'Biologia',
  perguntas: [
    for (var i = 1; i <= 5; i++) escolha(i),
    energia,
    for (var i = 7; i <= 10; i++) escolha(i),
  ],
  respostas: {for (var i = 1; i <= 5; i++) 'bio-$i': true},
);

/// O documento da escrita: 10 perguntas, 3 certas, a 4.ª é a da membrana
/// («4 de 10»).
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
  respostas: {'bio-1': true, 'bio-2': true, 'bio-3': true},
);

/// O estudo com [iniciais], o [gerador], o [seletor] e o [leitor] dados.
/// [consentiu]: o Consentimento já foi aceite.
List<Override> comEstudo({
  List<DocumentoGuardado> iniciais = const [],
  GeradorPerguntas? gerador,
  SeletorFicheiros? seletor,
  LeitorDocumentos? leitor,
  bool consentiu = false,
  PedidoPerguntas? ultimoPedido,
}) {
  final repositorio = RepositorioEstudoLocal(
    gerador: gerador ?? GeradorFixo([fotossintese, membrana]),
    iniciais: iniciais,
  );
  if (consentiu) unawaited(repositorio.consentir());
  if (ultimoPedido != null) unawaited(repositorio.lembrar(ultimoPedido));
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

/// O resultado do PNG (`11-resultado`): 8 certas em 10, 6 minutos,
/// falhou a 3.ª e a 7.ª.
const resultadoPng = ResultadoEstudo(
  documento: 'bio',
  marcas: [true, true, false, true, true, true, false, true, true, true],
  tempo: Duration(minutes: 6),
  xp: 80,
  falhadas: [
    FalhadaEstudo(
      pergunta: PerguntaEstudo(
        id: 'bio-3',
        enunciado: 'Que organelo é este?',
        pagina: 3,
      ),
      numero: 3,
      excerto: ExcertoDocumento(
        texto: 'A fotossíntese ocorre nos cloroplastos.',
        pagina: 3,
      ),
    ),
    FalhadaEstudo(
      pergunta: PerguntaEstudo(
        id: 'bio-7',
        enunciado: 'O que faz o ribossoma?',
        pagina: 5,
      ),
      numero: 7,
      excerto: ExcertoDocumento(
        texto: 'Os ribossomas produzem as proteínas.',
        pagina: 5,
      ),
    ),
  ],
);

/// O resultado já à vista.
List<Override> comFimEstudo([ResultadoEstudo resultado = resultadoPng]) => [
  fimEstudoProvider.overrideWith(() => _FimFixo(resultado)),
];

/// As figuras vêm do disco: `test/fixtures/estudo/celula.png`.
final List<Override> comFiguras = [
  imagemFiguraProvider.overrideWithValue(
    (_) =>
        MemoryImage(File('test/fixtures/estudo/celula.png').readAsBytesSync()),
  ),
];

class _FimFixo extends ControladorFimEstudo {
  _FimFixo(this._resultado);

  final ResultadoEstudo _resultado;

  @override
  ResultadoEstudo? build() => _resultado;
}
