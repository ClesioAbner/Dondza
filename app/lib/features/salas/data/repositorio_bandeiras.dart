import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';

import '../../disciplinas/data/banco_quiz.dart';
import '../../disciplinas/domain/pergunta_quiz.dart';
import '../../mundo/data/repositorio_mundo.dart';
import '../domain/cultura.dart';

/// As perguntas do Duelo de bandeiras, como as dará o servidor: «De que
/// país é?» e, a quem acerta, a pergunta de cultura do país. O cliente
/// nunca recebe a certa antes de responder.
abstract interface class RepositorioBandeiras {
  /// As [quantidade] rondas. A bandeira de Moçambique não se pergunta: vem
  /// logo a pergunta de cultura (`4-a-nossa-bandeira`).
  Future<List<PerguntaQuiz>> ronda(int quantidade);

  /// A pergunta de cultura do país da bandeira [idBandeira]; `null` se o
  /// país não a tem (salta-se para a bandeira seguinte).
  Future<PerguntaQuiz?> cultura(String idBandeira);

  /// Corrige uma pergunta da ronda ou de cultura; [escolhida] é `null` se
  /// o tempo acabou.
  Future<RespostaBandeira> verificar(String id, int? escolhida);
}

/// Sem servidor: os países de `geografia.json` e as perguntas de
/// [ficheiro]. Acrescentar um país ao ficheiro não obriga a mudar código.
class RepositorioBandeirasLocal implements RepositorioBandeiras {
  RepositorioBandeirasLocal({AssetBundle? bundle, Random? sorte, this.ordem})
    : _bundle = bundle ?? rootBundle,
      _sorte = sorte ?? Random();

  static const ficheiro = 'assets/data/mundo/bandeiras_cultura.json';

  /// O país que não se pergunta pela bandeira.
  static const mocambique = 'mz';

  final AssetBundle _bundle;
  final Random _sorte;

  /// Os países das rondas, por esta ordem (testes); por omissão, ao acaso.
  final List<String>? ordem;

  /// A certa de cada pergunta dada.
  final _chave = <String, int>{};

  /// O país de cada bandeira dada.
  final _paisDaBandeira = <String, String>{};

  /// A curiosidade de cada pergunta de cultura dada.
  final _curiosidades = <String, Curiosidade>{};

  Future<_Banco>? _leitura;

  Future<_Banco> get _banco =>
      _leitura ??= _ler().catchError((Object erro, StackTrace pilha) {
        _leitura = null;
        Error.throwWithStackTrace(erro, pilha);
      });

  Future<_Banco> _ler() async {
    final geografia = jsonDecode(
      await _bundle.loadString(BancoQuiz.ficheiroGeografia),
    ) as Map<String, Object?>;
    final cultura =
        jsonDecode(await _bundle.loadString(ficheiro)) as Map<String, Object?>;
    final lugares = jsonDecode(
      await _bundle.loadString(RepositorioMundoLocal.ficheiro),
    ) as Map<String, Object?>;
    return _Banco(
      paises: [
        for (final p
            in (geografia['paises']! as List).cast<Map<String, Object?>>())
          Pais.fromJson(p),
      ],
      cultura: {
        for (final p
            in (cultura['paises']! as List).cast<Map<String, Object?>>())
          p['codigo']! as String: PerguntaCultura.fromJson(p),
      },
      creditos: {
        for (final l
            in (lugares['lugares']! as List).cast<Map<String, Object?>>())
          l['imagem']! as String: l['credito']! as String,
      },
    );
  }

  @override
  Future<List<PerguntaQuiz>> ronda(int quantidade) async {
    final banco = await _banco;
    _chave.clear();
    _paisDaBandeira.clear();
    _curiosidades.clear();
    final ordem = this.ordem;
    final paises = ordem == null
        ? ([...banco.paises]..shuffle(_sorte))
        : [
            for (final codigo in ordem)
              banco.paises.firstWhere((p) => p.codigo == codigo),
          ];
    return [
      for (final pais in paises.take(quantidade))
        if (pais.codigo == mocambique && banco.cultura[mocambique] != null)
          _perguntaCultura(banco, banco.cultura[mocambique]!)
        else
          _perguntaBandeira(pais, banco.paises),
    ];
  }

  @override
  Future<PerguntaQuiz?> cultura(String idBandeira) async {
    final codigo = _paisDaBandeira[idBandeira];
    if (codigo == null) {
      throw StateError('A bandeira $idBandeira não é desta ronda.');
    }
    final banco = await _banco;
    final pergunta = banco.cultura[codigo];
    return pergunta == null ? null : _perguntaCultura(banco, pergunta);
  }

  @override
  Future<RespostaBandeira> verificar(String id, int? escolhida) async {
    final certa = _chave[id];
    if (certa == null) throw StateError('A pergunta $id não é desta ronda.');
    return RespostaBandeira(indiceCerto: certa, curiosidade: _curiosidades[id]);
  }

  /// «De que país é?»: a bandeira e quatro nomes.
  PerguntaQuiz _perguntaBandeira(Pais pais, List<Pais> todos) {
    final outros = [...todos.where((p) => p.codigo != pais.codigo)]
      ..shuffle(_sorte);
    final opcoes = [pais.nome, ...outros.take(3).map((p) => p.nome)]
      ..shuffle(_sorte);
    final id = 'bandeira-${pais.codigo}';
    _chave[id] = opcoes.indexOf(pais.nome);
    _paisDaBandeira[id] = pais.codigo;
    return PerguntaQuiz(
      id: id,
      enunciado: 'De que país é?',
      opcoes: opcoes,
      forma: FormaPergunta.imagem,
      imagem: pais.bandeira,
    );
  }

  /// A pergunta de cultura, com as opções baralhadas e a fotografia do
  /// país (ou a bandeira, se não a tem).
  PerguntaQuiz _perguntaCultura(_Banco banco, PerguntaCultura pergunta) {
    final certa = pergunta.opcoes[pergunta.certa];
    final opcoes = [...pergunta.opcoes]..shuffle(_sorte);
    final id = 'cultura-${pergunta.codigo}';
    _chave[id] = opcoes.indexOf(certa);
    _curiosidades[id] = Curiosidade(
      codigo: pergunta.codigo,
      pais: pergunta.pais,
      sabias: pergunta.sabias,
      daCarimbo: pergunta.codigo != mocambique,
    );
    return PerguntaQuiz(
      id: id,
      enunciado: pergunta.pergunta,
      opcoes: opcoes,
      forma: pergunta.temFotografia
          ? FormaPergunta.fotografia
          : FormaPergunta.imagem,
      imagem: pergunta.ficheiro,
      credito: banco.creditos[pergunta.imagem],
      cultura: (codigo: pergunta.codigo, nome: pergunta.pais),
    );
  }
}

/// Os ficheiros lidos.
class _Banco {
  const _Banco({
    required this.paises,
    required this.cultura,
    required this.creditos,
  });

  final List<Pais> paises;

  /// A pergunta de cada país que a tem, pelo código.
  final Map<String, PerguntaCultura> cultura;

  /// O autor e a licença de cada fotografia, pelo nome do ficheiro.
  final Map<String, String> creditos;
}
