import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../disciplinas/data/banco_quiz.dart';
import '../domain/dicas.dart';
import '../domain/lugar.dart';
import '../domain/marcas.dart';

/// Os lugares da Volta ao mundo e o progresso de quem viaja. Sem servidor
/// por agora: os lugares vêm de `lugares.json` e o progresso fica no
/// telemóvel. Com servidor, os carimbos e as dicas passam a ser contados
/// lá, por conta.
/// O nome de um lugar e o autor e a licença da fotografia dele.
typedef CreditoFoto = ({String lugar, String credito});

abstract interface class RepositorioMundo {
  /// Todos os lugares que se podem mostrar.
  Future<List<Lugar>> lugares();

  /// O autor e a licença de cada fotografia da app, revista ou não (o
  /// Duelo de bandeiras também as usa): «Créditos das fotografias».
  Future<List<CreditoFoto>> creditos();

  /// As línguas e os marcos da história do mapa.
  Future<LinguasHistoria> linguasHistoria();

  /// Os países das bandeiras da app (o código e o nome), para o passaporte.
  Future<Map<String, String>> paises();

  /// Os lugares feitos e os carimbos ganhos.
  ({Set<String> feitos, Set<String> carimbos}) progresso();

  Future<void> guardarProgresso({
    required Set<String> feitos,
    required Set<String> carimbos,
  });

  /// As dicas pedidas no dia guardado.
  DicasDoDia dicas();

  Future<void> guardarDicas(DicasDoDia dicas);
}

/// Lê os lugares do pacote e guarda o progresso com shared_preferences
/// (ou em memória, sem preferências: testes).
class RepositorioMundoLocal implements RepositorioMundo {
  RepositorioMundoLocal([
    this._prefs,
    AssetBundle? bundle,
    this.soRevistos = kReleaseMode,
  ]) : _bundle = bundle ?? rootBundle;

  static const ficheiro = 'assets/data/mundo/lugares.json';
  static const ficheiroMarcas = 'assets/data/mundo/mapa_linguas_historia.json';

  /// Mudar a versão se o formato mudar.
  static const chave = 'dondza.mundo.v1';
  static const chaveDicas = 'dondza.dicas.v1';

  final AssetBundle _bundle;
  final SharedPreferencesWithCache? _prefs;

  /// Em produção só aparecem os lugares que um professor já reviu.
  final bool soRevistos;

  final _memoria = <String, String>{};

  Future<List<Lugar>>? _leitura;

  @override
  Future<List<Lugar>> lugares() async => [
    for (final lugar in await _todos())
      if (!soRevistos || lugar.revisto) lugar,
  ];

  @override
  Future<List<CreditoFoto>> creditos() async => [
    for (final lugar in await _todos())
      (lugar: lugar.nome, credito: lugar.credito),
  ];

  /// Todos os lugares do ficheiro, lidos uma vez. Se a leitura falha,
  /// esquece-a: «Tentar outra vez» lê de novo.
  Future<List<Lugar>> _todos() =>
      _leitura ??= _ler().catchError((Object erro, StackTrace pilha) {
        _leitura = null;
        Error.throwWithStackTrace(erro, pilha);
      });

  Future<List<Lugar>> _ler() async {
    final json =
        jsonDecode(await _bundle.loadString(ficheiro)) as Map<String, Object?>;
    return [
      for (final item in json['lugares']! as List)
        Lugar.fromJson(item as Map<String, Object?>),
    ];
  }

  @override
  Future<LinguasHistoria> linguasHistoria() async => LinguasHistoria.fromJson(
    jsonDecode(await _bundle.loadString(ficheiroMarcas))
        as Map<String, Object?>,
  );

  @override
  Future<Map<String, String>> paises() async {
    final json = jsonDecode(
      await _bundle.loadString(BancoQuiz.ficheiroGeografia),
    ) as Map<String, Object?>;
    return {
      for (final p in (json['paises']! as List).cast<Map<String, Object?>>())
        p['codigo']! as String: p['nome']! as String,
    };
  }

  String? _getString(String chave) =>
      _prefs == null ? _memoria[chave] : _prefs.getString(chave);

  Future<void> _setString(String chave, String valor) async {
    if (_prefs == null) {
      _memoria[chave] = valor;
    } else {
      await _prefs.setString(chave, valor);
    }
  }

  @override
  ({Set<String> feitos, Set<String> carimbos}) progresso() {
    final texto = _getString(chave);
    if (texto == null) return (feitos: const {}, carimbos: const {});
    try {
      final json = jsonDecode(texto) as Map<String, Object?>;
      Set<String> conjunto(String nome) => {
        ...(json[nome] as List? ?? const []).cast<String>(),
      };
      return (feitos: conjunto('feitos'), carimbos: conjunto('carimbos'));
    } on Object catch (erro) {
      debugPrint('Volta ao mundo inválida, a recomeçar: $erro');
      return (feitos: const {}, carimbos: const {});
    }
  }

  @override
  Future<void> guardarProgresso({
    required Set<String> feitos,
    required Set<String> carimbos,
  }) => _setString(
    chave,
    jsonEncode({
      'feitos': [...feitos],
      'carimbos': [...carimbos],
    }),
  );

  @override
  DicasDoDia dicas() {
    final texto = _getString(chaveDicas);
    if (texto == null) return const DicasDoDia();
    try {
      return DicasDoDia.fromJson(jsonDecode(texto) as Map<String, Object?>);
    } on Object {
      return const DicasDoDia();
    }
  }

  @override
  Future<void> guardarDicas(DicasDoDia dicas) =>
      _setString(chaveDicas, jsonEncode(dicas.toJson()));
}

final repositorioMundoProvider = Provider<RepositorioMundo>(
  (_) => RepositorioMundoLocal(),
);
