import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../disciplinas/domain/pergunta_quiz.dart';
import '../domain/documento.dart';
import '../domain/estudo.dart';
import 'gerador_perguntas.dart';

/// Os documentos de estudo e as suas perguntas.
///
/// Regras do fluxo: o cliente não recebe a resposta certa; manda cada
/// resposta para [verificar] ou [comparar]. Sem servidor por agora:
/// [RepositorioEstudoLocal] faz esse papel no telemóvel.
abstract interface class RepositorioEstudo {
  /// Se o aluno já aceitou enviar documentos à IA (Consentimento).
  bool get consentiu;
  Future<void> consentir();

  /// O que se pediu da última vez (Nova sessão começa aí).
  PedidoPerguntas? get ultimoPedido;
  Future<void> lembrar(PedidoPerguntas pedido);

  /// Os documentos, o mais recente primeiro.
  Future<List<DocumentoEstudo>> documentos();
  Future<DocumentoEstudo?> documento(String id);

  /// Gera as perguntas de um documento lido e guarda-o. Sem perguntas
  /// possíveis, lança [SemPerguntas].
  ///
  /// O servidor diz em [aoAvancar] quantas páginas já leu e quantas
  /// perguntas estão prontas. Quem não sabe (o local) não chama.
  Future<DocumentoEstudo> criar(
    DocumentoLido lido,
    PedidoPerguntas pedido, {
    void Function(ProgressoCriacao)? aoAvancar,
  });

  /// Corrige uma escolha múltipla. Com [contar], fica no documento.
  Future<Correcao> verificar(
    String documento,
    String pergunta,
    int escolhida, {
    bool contar = true,
  });

  /// Corrige uma pergunta aberta e devolve a resposta do documento.
  Future<CorrecaoAberta> comparar(
    String documento,
    String pergunta,
    String resposta, {
    bool contar = true,
  });

  /// Começa o documento outra vez (as respostas apagam-se).
  Future<DocumentoEstudo> recomecar(String documento);

  /// Reporta uma pergunta: deixa de contar e fica para rever.
  Future<void> reportar(
    String documento,
    String pergunta,
    MotivoReporte motivo,
  );

  /// Apaga o documento e as perguntas («Podes apagá-lo quando quiseres»).
  Future<void> apagar(String documento);
}

/// O documento não deu nenhuma pergunta.
class SemPerguntas implements Exception {
  const SemPerguntas();
}

/// Um documento como o repositório o guarda: com as respostas.
class DocumentoGuardado {
  DocumentoGuardado({
    required this.id,
    required this.nome,
    required this.perguntas,
    this.disciplina,
    this.paginas,
    this.criado,
    Map<String, bool>? respostas,
    Map<String, MotivoReporte>? reportes,
  }) : respostas = respostas ?? {},
       reportes = reportes ?? {};

  factory DocumentoGuardado.deJson(Map<String, Object?> json) {
    final perguntas = json['perguntas'] as List? ?? const [];
    final respostas = json['respostas'] as Map? ?? const {};
    final reportes = json['reportes'] as Map? ?? const {};
    final motivos = MotivoReporte.values.asNameMap();
    final criado = json['criado'];
    return DocumentoGuardado(
      id: json['id']! as String,
      nome: json['nome']! as String,
      disciplina: json['disciplina'] as String?,
      paginas: json['paginas'] as int?,
      criado: criado is String ? DateTime.tryParse(criado) : null,
      perguntas: [
        for (final p in perguntas.whereType<Map<String, Object?>>())
          ?PerguntaGerada.deJson(p),
      ],
      respostas: {
        for (final MapEntry(:key, :value) in respostas.entries)
          if (value is bool) '$key': value,
      },
      reportes: {
        for (final MapEntry(:key, :value) in reportes.entries)
          '$key': ?motivos[value],
      },
    );
  }

  final String id;
  final String nome;
  final String? disciplina;

  /// As páginas do ficheiro e quando se enviou (Estudar).
  final int? paginas;
  final DateTime? criado;
  final List<PerguntaGerada> perguntas;
  final Map<String, bool> respostas;
  final Map<String, MotivoReporte> reportes;

  /// O id estável da pergunta [i].
  String idPergunta(int i) => '$id-${i + 1}';

  PerguntaGerada? pergunta(String idPergunta) {
    for (final (i, p) in perguntas.indexed) {
      if (this.idPergunta(i) == idPergunta) return p;
    }
    return null;
  }

  /// O documento como o cliente o vê: sem as respostas certas.
  DocumentoEstudo paraCliente() => DocumentoEstudo(
    id: id,
    nome: nome,
    disciplina: disciplina,
    perguntas: [
      for (final (i, p) in perguntas.indexed)
        PerguntaEstudo(
          id: idPergunta(i),
          enunciado: p.enunciado,
          opcoes: p.opcoes,
          pagina: p.pagina,
        ),
    ],
    respostas: Map.unmodifiable(respostas),
    reportadas: Set.unmodifiable(reportes.keys),
    paginas: paginas,
    criado: criado,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'nome': nome,
    'disciplina': ?disciplina,
    'paginas': ?paginas,
    'criado': ?criado?.toIso8601String(),
    'perguntas': [for (final p in perguntas) p.toJson()],
    'respostas': respostas,
    'reportes': {
      for (final MapEntry(:key, :value) in reportes.entries) key: value.name,
    },
  };
}

/// Os documentos no telemóvel: em [prefs] se há, senão só em memória
/// (testes). As perguntas vêm do [gerador].
class RepositorioEstudoLocal implements RepositorioEstudo {
  RepositorioEstudoLocal({
    required this._gerador,
    SharedPreferencesWithCache? prefs,
    DateTime Function()? agora,
    List<DocumentoGuardado> iniciais = const [],
  }) : _prefs = prefs,
       _agora = agora ?? DateTime.now,
       _documentos = [...iniciais, ..._lerDe(prefs)],
       _consentiu = prefs?.getBool(chaveConsentimento) ?? false,
       _ultimoPedido = _pedidoDe(prefs?.getString(chavePedido));

  static const chave = 'dondza.estudo.v1';
  static const chaveConsentimento = 'dondza.estudo-consentimento.v1';

  /// A última escolha da Nova sessão: «10:escolhaMultipla».
  static const chavePedido = 'dondza.estudo-pedido.v1';

  final GeradorPerguntas _gerador;
  final SharedPreferencesWithCache? _prefs;
  final DateTime Function() _agora;
  final List<DocumentoGuardado> _documentos;
  bool _consentiu;
  PedidoPerguntas? _ultimoPedido;

  static PedidoPerguntas? _pedidoDe(String? texto) {
    final partes = texto?.split(':');
    if (partes == null || partes.length != 2) return null;
    final quantidade = int.tryParse(partes[0]);
    final tipo = TipoPergunta.values.asNameMap()[partes[1]];
    if (quantidade == null || quantidade < 1 || tipo == null) return null;
    return PedidoPerguntas(tipo: tipo, quantidade: quantidade);
  }

  static List<DocumentoGuardado> _lerDe(SharedPreferencesWithCache? prefs) {
    final texto = prefs?.getString(chave);
    if (texto == null) return [];
    try {
      return [
        for (final d
            in (jsonDecode(texto) as List).cast<Map<String, Object?>>())
          DocumentoGuardado.deJson(d),
      ];
    } on Object catch (erro) {
      // Dados estragados: começa sem documentos, em vez de não abrir.
      debugPrint('Documentos de estudo ilegíveis: $erro');
      return [];
    }
  }

  Future<void> _guardar() async {
    await _prefs?.setString(
      chave,
      jsonEncode([for (final d in _documentos) d.toJson()]),
    );
  }

  DocumentoGuardado _doc(String id) => _documentos.firstWhere(
    (d) => d.id == id,
    orElse: () => throw StateError('O documento $id não existe.'),
  );

  PerguntaGerada _pergunta(DocumentoGuardado doc, String id) =>
      doc.pergunta(id) ??
      (throw StateError('A pergunta $id não é do documento ${doc.id}.'));

  @override
  bool get consentiu => _consentiu;

  @override
  Future<void> consentir() async {
    _consentiu = true;
    await _prefs?.setBool(chaveConsentimento, true);
  }

  @override
  PedidoPerguntas? get ultimoPedido => _ultimoPedido;

  @override
  Future<void> lembrar(PedidoPerguntas pedido) async {
    _ultimoPedido = pedido;
    await _prefs?.setString(
      chavePedido,
      '${pedido.quantidade}:${pedido.tipo.name}',
    );
  }

  @override
  Future<List<DocumentoEstudo>> documentos() async => [
    for (final d in _documentos) d.paraCliente(),
  ];

  @override
  Future<DocumentoEstudo?> documento(String id) async {
    for (final d in _documentos) {
      if (d.id == id) return d.paraCliente();
    }
    return null;
  }

  /// Um id que ainda não existe: duas criações no mesmo instante não
  /// partilham o id.
  String _idNovo() {
    final base = 'doc-${_agora().microsecondsSinceEpoch}';
    var id = base;
    for (var n = 2; _documentos.any((d) => d.id == id); n++) {
      id = '$base-$n';
    }
    return id;
  }

  @override
  Future<DocumentoEstudo> criar(
    DocumentoLido lido,
    PedidoPerguntas pedido, {
    void Function(ProgressoCriacao)? aoAvancar,
  }) async {
    final geradas = await _gerador.gerar(lido, pedido);
    if (geradas.perguntas.isEmpty) throw const SemPerguntas();
    final doc = DocumentoGuardado(
      id: _idNovo(),
      nome: lido.nome,
      disciplina: geradas.disciplina,
      perguntas: geradas.perguntas,
      paginas: lido.totalPaginas,
      criado: _agora(),
    );
    _documentos.insert(0, doc);
    await _guardar();
    return doc.paraCliente();
  }

  @override
  Future<Correcao> verificar(
    String documento,
    String pergunta,
    int escolhida, {
    bool contar = true,
  }) async {
    final doc = _doc(documento);
    final certa = _pergunta(doc, pergunta).certa;
    if (certa == null) throw StateError('A pergunta $pergunta é aberta.');
    final correcao = Correcao(escolhida: escolhida, indiceCerto: certa);
    if (contar) {
      doc.respostas[pergunta] = correcao.certa;
      await _guardar();
    }
    return correcao;
  }

  @override
  Future<CorrecaoAberta> comparar(
    String documento,
    String pergunta,
    String resposta, {
    bool contar = true,
  }) async {
    final doc = _doc(documento);
    final gerada = _pergunta(doc, pergunta);
    final modelo = gerada.resposta;
    if (!gerada.aberta || modelo == null) {
      throw StateError('A pergunta $pergunta não é aberta.');
    }
    final certa = await _gerador.corrigirAberta(
      pergunta: gerada.enunciado,
      modelo: modelo,
      resposta: resposta,
    );
    if (contar) {
      doc.respostas[pergunta] = certa;
      await _guardar();
    }
    return CorrecaoAberta(certa: certa, respostaModelo: modelo);
  }

  @override
  Future<DocumentoEstudo> recomecar(String documento) async {
    final doc = _doc(documento)..respostas.clear();
    await _guardar();
    return doc.paraCliente();
  }

  @override
  Future<void> reportar(
    String documento,
    String pergunta,
    MotivoReporte motivo,
  ) async {
    final doc = _doc(documento);
    _pergunta(doc, pergunta);
    doc.reportes[pergunta] = motivo;
    await _guardar();
  }

  @override
  Future<void> apagar(String documento) async {
    _documentos.removeWhere((d) => d.id == documento);
    await _guardar();
  }
}

/// Em memória por omissão; `main.dart` guarda-os no telemóvel.
final repositorioEstudoProvider = Provider<RepositorioEstudo>(
  (ref) => RepositorioEstudoLocal(gerador: ref.watch(geradorPerguntasProvider)),
);

/// Os documentos de Estudar. Um erro mostra-se logo («Tentar outra vez»).
final documentosProvider = FutureProvider<List<DocumentoEstudo>>(
  (ref) => ref.watch(repositorioEstudoProvider).documentos(),
  retry: (_, _) => null,
);
