import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/nivel_trilha.dart';
import '../../caminho/data/repositorio_passos.dart';
import '../../caminho/domain/passo.dart';
import '../../mundo/data/repositorio_mundo.dart';
import '../../mundo/domain/lugar.dart';
import '../domain/disciplina.dart';
import '../domain/fonte_ronda.dart';
import '../domain/pergunta_quiz.dart';
import 'banco_quiz.dart';

/// As disciplinas e as rondas de perguntas.
///
/// Regras do fluxo: o cliente não recebe a resposta certa; pede uma ronda
/// e manda cada resposta para [verificar]. Sem servidor por agora:
/// [RepositorioQuizLocal] faz esse papel com o banco de `assets/data/quiz/`.
abstract interface class RepositorioQuiz {
  Future<List<Disciplina>> disciplinas();

  Future<ResumoGeografia> geografia();

  /// Sorteia uma ronda nova (até 10 perguntas, por ordem de nível).
  Future<List<PerguntaQuiz>> novaRonda(FonteRonda fonte);

  /// Corrige a opção [escolhida] da pergunta [idPergunta] da última ronda.
  Future<Correcao> verificar(String idPergunta, int escolhida);

  /// Volta a uma Marra parada a meio, com as [perguntas] guardadas no
  /// telemóvel (as opções pela mesma ordem): [verificar] passa a corrigi-las.
  Future<void> retomar(FonteLicao fonte, List<PerguntaQuiz> perguntas);

  /// Não volta a mostrar a pergunta [idPergunta] (reportada como ofensiva).
  void esconder(String idPergunta);
}

/// O banco local, com a chave das respostas guardada só aqui.
class RepositorioQuizLocal implements RepositorioQuiz {
  RepositorioQuizLocal({
    AssetBundle? bundle,
    Random? sorte,
    this._lugares,
    RepositorioPassos? passos,
  }) : _bundle = bundle ?? rootBundle,
       _sorte = sorte ?? Random(),
       _passos = passos ?? RepositorioPassosLocal(bundle: bundle);

  final AssetBundle _bundle;
  final Random _sorte;

  /// Os lugares da Volta ao mundo: as perguntas misturadas levam a
  /// fotografia de um de Moçambique. Sem eles, vão só com as do banco.
  final Future<List<Lugar>> Function()? _lugares;

  /// Os passos do caminho, com as perguntas de cada Marra.
  final RepositorioPassos _passos;

  /// As perguntas reportadas como ofensivas: não voltam.
  final _escondidas = <String>{};

  /// Índice da opção certa de cada pergunta sorteada.
  final _chave = <String, int>{};

  /// A explicação de cada pergunta sorteada que a tem.
  final _explicacoes = <String, String>{};

  /// O banco lido. Se a leitura falha, esquece-a (também na cache do
  /// [AssetBundle]): «Tentar outra vez» lê de novo.
  Future<BancoQuiz>? _leitura;

  Future<BancoQuiz> get _banco =>
      _leitura ??= _ler().catchError((Object erro, StackTrace pilha) {
        _leitura = null;
        _bundle
          ..evict(BancoQuiz.ficheiroDisciplinas)
          ..evict(BancoQuiz.ficheiroGeografia);
        Error.throwWithStackTrace(erro, pilha);
      });

  Future<BancoQuiz> _ler() async {
    final disciplinas = await _bundle.loadString(BancoQuiz.ficheiroDisciplinas);
    final geografia = await _bundle.loadString(BancoQuiz.ficheiroGeografia);
    return BancoQuiz.fromJson(
      disciplinas: jsonDecode(disciplinas) as Map<String, Object?>,
      geografia: jsonDecode(geografia) as Map<String, Object?>,
    );
  }

  @override
  Future<List<Disciplina>> disciplinas() async =>
      (await _banco).disciplinas.map((d) => d.disciplina).toList();

  @override
  Future<ResumoGeografia> geografia() async {
    final banco = await _banco;
    return ResumoGeografia(
      paises: banco.paises.length,
      perguntas: banco.disciplina(Disciplina.geografia).perguntas.length,
    );
  }

  @override
  Future<List<PerguntaQuiz>> novaRonda(FonteRonda fonte) async {
    if (fonte is FonteLicao) return _rondaPasso(fonte);
    if (fonte is FonteSozinho) return _rondaSozinho(fonte);
    final banco = await _banco;
    _chave.clear();
    _explicacoes.clear();
    return switch (fonte) {
      FonteDisciplina(:final id) => _rondaDisciplina(banco.disciplina(id)),
      FonteGeo(:final modo) => _rondaGeo(banco, modo),
      FonteLicao() => throw StateError('A Marra vem de _rondaPasso.'),
      FonteSozinho() => throw StateError('O Sozinho vem de _rondaSozinho.'),
      FonteTreino(:final disciplina, :final quantidade) => _rondaDisciplina(
        banco.disciplina(disciplina),
        quantidade: quantidade,
      ),
      FonteMistura(:final quantidade) => _rondaMistura(
        banco,
        quantidade,
        lugar: await _lugarDeMocambique(),
      ),
      FonteLugar(:final lugar) => _rondaLugar(lugar),
    };
  }

  @override
  Future<Correcao> verificar(String idPergunta, int escolhida) async {
    final certa = _chave[idPergunta];
    if (certa == null) {
      throw StateError('A pergunta $idPergunta não é desta ronda.');
    }
    return Correcao(
      escolhida: escolhida,
      indiceCerto: certa,
      explicacao: _explicacoes[idPergunta],
    );
  }

  @override
  Future<void> retomar(FonteLicao fonte, List<PerguntaQuiz> perguntas) async {
    final idFluxo = Disciplina.idsFluxo[fonte.disciplina] ?? fonte.disciplina;
    final conteudo = await _passos.disciplina(idFluxo);
    final porId = {
      for (final p
          in conteudo.passo(fonte.nivel, fonte.passo)?.perguntas ??
              const <PerguntaPasso>[])
        p.id: p,
    };
    _chave.clear();
    _explicacoes.clear();
    for (final pergunta in perguntas) {
      final original = porId[pergunta.id];
      if (original == null) {
        throw StateError('A pergunta ${pergunta.id} já não está no passo.');
      }
      _chave[pergunta.id] = pergunta.opcoes.indexOf(
        original.opcoes[original.certa],
      );
      _explicacoes[pergunta.id] = original.explicacao;
    }
  }

  @override
  void esconder(String idPergunta) => _escondidas.add(idPergunta);

  /// Sorteia até 10 perguntas (ou [quantidade], num treino ou numa
  /// batalha) e ordena-as por nível (regras do fluxo).
  List<PerguntaQuiz> _rondaDisciplina(
    DisciplinaBanco disciplina, {
    int quantidade = Disciplina.perguntasPorRonda,
  }) {
    final sorteadas = [...disciplina.perguntas]..shuffle(_sorte);
    final ronda = sorteadas.take(quantidade).toList()
      ..sort((a, b) => a.nivel.index.compareTo(b.nivel.index));
    return [
      for (final p in ronda)
        _pergunta(
          id: p.id,
          enunciado: p.enunciado,
          certa: p.certa,
          erradas: p.erradas,
          nivel: p.nivel,
          revisto: p.revisto,
          explicacao: p.explicacao,
        ),
    ];
  }

  /// As perguntas de todas as disciplinas, baralhadas: [quantidade] delas,
  /// por ordem de nível. Com [lugar], uma é «Que lugar é este?», com a
  /// fotografia, num sítio ao acaso.
  List<PerguntaQuiz> _rondaMistura(
    BancoQuiz banco,
    int quantidade, {
    Lugar? lugar,
  }) {
    final todas = [
      for (final disciplina in banco.disciplinas) ...disciplina.perguntas,
    ]..shuffle(_sorte);
    final doBanco = lugar == null ? quantidade : quantidade - 1;
    final ronda = todas.take(doBanco).toList()
      ..sort((a, b) => a.nivel.index.compareTo(b.nivel.index));
    final perguntas = [
      for (final p in ronda)
        _pergunta(
          id: p.id,
          enunciado: p.enunciado,
          certa: p.certa,
          erradas: p.erradas,
          nivel: p.nivel,
          revisto: p.revisto,
          explicacao: p.explicacao,
        ),
    ];
    if (lugar != null) {
      perguntas.insert(
        _sorte.nextInt(perguntas.length + 1),
        _perguntaDoLugar(lugar, 0),
      );
    }
    return perguntas;
  }

  /// Um lugar de Moçambique ao acaso, para as perguntas misturadas; `null`
  /// sem lugares. Se não se lêem, a ronda vai sem fotografia: as perguntas
  /// do banco chegam para jogar.
  Future<Lugar?> _lugarDeMocambique() async {
    final lugares = _lugares;
    if (lugares == null) return null;
    final List<Lugar> todos;
    try {
      todos = await lugares();
    } on Object {
      return null;
    }
    final deCa = [
      for (final lugar in todos)
        if (lugar.emMocambique && lugar.perguntas.isNotEmpty) lugar,
    ];
    return deCa.isEmpty ? null : deCa[_sorte.nextInt(deCa.length)];
  }

  /// A Marra de um passo: as perguntas dele que se podem mostrar, por
  /// [escolherMarra]. Sem o passo escrito, nenhuma.
  Future<List<PerguntaQuiz>> _rondaPasso(FonteLicao fonte) async {
    final idFluxo = Disciplina.idsFluxo[fonte.disciplina] ?? fonte.disciplina;
    final regras = await _passos.regras();
    final conteudo = await _passos.disciplina(idFluxo);
    _chave.clear();
    _explicacoes.clear();
    final passo = conteudo.passo(fonte.nivel, fonte.passo);
    if (passo == null) return const [];
    final visiveis = [
      for (final p in passo.visiveis(regras))
        if (!_escondidas.contains(p.id)) p,
    ];
    final anterior = fonte.anterior;
    final escolhidas = anterior == null
        ? escolherMarra(visiveis, regras.perguntasPorPasso, _sorte)
        : repetirMarra(
            visiveis,
            regras.perguntasPorPasso,
            anterior,
            _sorte,
          ).perguntas;
    return [
      for (final p in escolhidas)
        _pergunta(
          id: p.id,
          enunciado: p.pergunta,
          certa: p.opcoes[p.certa],
          erradas: [
            for (final (i, opcao) in p.opcoes.indexed)
              if (i != p.certa) opcao,
          ],
          nivel: passo.nivel,
          revisto: p.revisto,
          explicacao: p.explicacao.isEmpty ? null : p.explicacao,
        ),
    ];
  }

  /// O Sozinho: as perguntas dos passos já passados, baralhadas, cada uma
  /// com a sua origem («Matemática, passo 3»).
  Future<List<PerguntaQuiz>> _rondaSozinho(FonteSozinho fonte) async {
    final regras = await _passos.regras();
    final banco = await _banco;
    final nomes = {
      for (final d in banco.disciplinas) d.disciplina.id: d.disciplina.nome,
    };
    final todas = <(PerguntaPasso, NivelTrilha, String)>[];
    for (final p in fonte.passos) {
      final conteudo = await _passos.disciplina(
        Disciplina.idsFluxo[p.disciplina] ?? p.disciplina,
      );
      final passo = conteudo.passo(p.nivel, p.numero);
      if (passo == null) continue;
      final origem = '${nomes[p.disciplina] ?? ''}, passo ${p.numero}';
      for (final pergunta in passo.visiveis(regras)) {
        if (!_escondidas.contains(pergunta.id)) {
          todas.add((pergunta, passo.nivel, origem));
        }
      }
    }
    todas.shuffle(_sorte);
    _chave.clear();
    _explicacoes.clear();
    return [
      for (final (p, nivel, origem) in todas.take(fonte.quantidade))
        _pergunta(
          id: p.id,
          enunciado: p.pergunta,
          certa: p.opcoes[p.certa],
          erradas: [
            for (final (i, opcao) in p.opcoes.indexed)
              if (i != p.certa) opcao,
          ],
          nivel: nivel,
          revisto: p.revisto,
          explicacao: p.explicacao.isEmpty ? null : p.explicacao,
          origem: origem,
        ),
    ];
  }

  List<PerguntaQuiz> _rondaGeo(BancoQuiz banco, ModoGeo modo) {
    final nomes = [for (final p in banco.paises) p.nome];
    switch (modo) {
      case ModoGeo.bandeira:
        return [
          for (final pais in _sortear(banco.paises))
            _pergunta(
              id: 'geo-bandeira-${pais.codigo}',
              enunciado: 'De que país é esta bandeira?',
              certa: pais.nome,
              erradas: _outros(nomes, pais.nome),
              forma: FormaPergunta.imagem,
              imagem: pais.bandeira,
            ),
        ];
      case ModoGeo.escolhe:
        return [
          for (final pais in _sortear(banco.paises))
            _escolherBandeira(pais, banco.paises),
        ];
      case ModoGeo.mapa:
        return _rondaImagens(
          banco.mapas,
          tipo: 'mapa',
          enunciado: 'Que país tem esta forma?',
          nomes: {...banco.mapas.map((m) => m.nome), ...banco.distractores},
        );
      case ModoGeo.cultura:
        return _rondaImagens(
          banco.monumentos,
          tipo: 'cultura',
          enunciado: 'Em que país fica este monumento?',
          nomes: {
            ...banco.monumentos.map((m) => m.nome),
            ...banco.distractores,
          },
        );
    }
  }

  List<PerguntaQuiz> _rondaImagens(
    List<ImagemPais> imagens, {
    required String tipo,
    required String enunciado,
    required Set<String> nomes,
  }) {
    return [
      for (final item in _sortear(imagens))
        _pergunta(
          id: 'geo-$tipo-${item.imagem.split('.').first}',
          enunciado: enunciado,
          certa: item.nome,
          erradas: _outros(nomes.toList(), item.nome),
          forma: FormaPergunta.imagem,
          imagem: item.imagem,
        ),
    ];
  }

  PerguntaQuiz _escolherBandeira(Pais pais, List<Pais> todos) {
    final outros = [...todos.where((p) => p != pais)]..shuffle(_sorte);
    final opcoes = [pais, ...outros.take(3)]..shuffle(_sorte);
    final id = 'geo-escolhe-${pais.codigo}';
    _chave[id] = opcoes.indexOf(pais);
    return PerguntaQuiz(
      id: id,
      enunciado: 'Toca na bandeira: ${pais.nome}',
      opcoes: [for (final p in opcoes) p.nome],
      forma: FormaPergunta.escolherImagem,
      imagensOpcoes: [for (final p in opcoes) p.bandeira],
    );
  }

  /// As cinco perguntas do lugar, pela ordem (a primeira é sempre «Que
  /// lugar é este?»), todas com a fotografia.
  List<PerguntaQuiz> _rondaLugar(Lugar lugar) => [
    for (var i = 0; i < lugar.perguntas.length; i++) _perguntaDoLugar(lugar, i),
  ];

  /// A pergunta [i] de [lugar], com a fotografia.
  PerguntaQuiz _perguntaDoLugar(Lugar lugar, int i) {
    final p = lugar.perguntas[i];
    return _pergunta(
      id: lugar.idPergunta(i),
      enunciado: p.pergunta,
      certa: p.opcoes[p.certa],
      erradas: [
        for (final (j, opcao) in p.opcoes.indexed)
          if (j != p.certa) opcao,
      ],
      revisto: lugar.revisto,
      forma: FormaPergunta.fotografia,
      imagem: lugar.foto,
      credito: lugar.credito,
      dica: p.dica,
    );
  }

  /// Baralha as opções e guarda onde ficou a certa.
  PerguntaQuiz _pergunta({
    required String id,
    required String enunciado,
    required String certa,
    required List<String> erradas,
    NivelTrilha? nivel,
    bool revisto = false,
    FormaPergunta forma = FormaPergunta.texto,
    String? imagem,
    String? credito,
    String? dica,
    String? explicacao,
    String? origem,
  }) {
    final opcoes = [certa, ...erradas]..shuffle(_sorte);
    _chave[id] = opcoes.indexOf(certa);
    if (explicacao != null) _explicacoes[id] = explicacao;
    return PerguntaQuiz(
      id: id,
      enunciado: enunciado,
      opcoes: opcoes,
      nivel: nivel,
      revisto: revisto,
      forma: forma,
      imagem: imagem,
      credito: credito,
      dica: dica,
      origem: origem,
    );
  }

  List<T> _sortear<T>(List<T> todos) =>
      ([...todos]..shuffle(_sorte)).take(Disciplina.perguntasPorRonda).toList();

  /// 3 nomes diferentes de [certo].
  List<String> _outros(List<String> nomes, String certo) =>
      ([...nomes.where((n) => n != certo)]..shuffle(_sorte)).take(3).toList();
}

final repositorioQuizProvider = Provider<RepositorioQuiz>(
  (ref) => RepositorioQuizLocal(
    lugares: ref.watch(repositorioMundoProvider).lugares,
    passos: ref.watch(repositorioPassosProvider),
  ),
);

/// As 13 disciplinas.
final disciplinasProvider = FutureProvider<List<Disciplina>>(
  (ref) => ref.watch(repositorioQuizProvider).disciplinas(),
);

/// Uma disciplina pelo id (D_xxx); `null` se não existe.
final disciplinaProvider = FutureProvider.family<Disciplina?, String>((
  ref,
  id,
) async {
  final todas = await ref.watch(disciplinasProvider.future);
  for (final disciplina in todas) {
    if (disciplina.id == id) return disciplina;
  }
  return null;
});

/// Os números do menu de Geografia (D_geo).
final geografiaProvider = FutureProvider<ResumoGeografia>(
  (ref) => ref.watch(repositorioQuizProvider).geografia(),
);
