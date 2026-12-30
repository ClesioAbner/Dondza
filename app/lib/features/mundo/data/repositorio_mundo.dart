import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/dicas.dart';
import '../domain/lugar.dart';
import '../domain/marcas.dart';

/// O nome de um lugar e o autor e a licença de uma fotografia dele.
typedef CreditoFoto = ({String lugar, String credito});

/// O progresso guardado: as perguntas certas e os carimbos, com o dia.
typedef ProgressoVolta = ({Set<String> certas, Map<String, DateTime> carimbos});

/// Os lugares da Volta ao mundo e o progresso de quem viaja. Sem servidor
/// por agora: os lugares vêm de `lugares.json` e o progresso fica no
/// telemóvel. Com servidor, as certas, os carimbos e as dicas passam a ser
/// contados lá, por conta, a partir das respostas guardadas.
abstract interface class RepositorioMundo {
  /// Todos os lugares que se podem mostrar.
  Future<List<Lugar>> lugares();

  /// As 8 zonas, cada uma com os seus lugares.
  Future<List<Zona>> zonas();

  /// O autor e a licença de cada fotografia da app, revista ou não (o
  /// Duelo de bandeiras também as usa): «Créditos das fotografias».
  Future<List<CreditoFoto>> creditos();

  /// As línguas e os marcos da história do mapa.
  Future<LinguasHistoria> linguasHistoria();

  /// O contorno simplificado de cada continente (caixa de 100), para os
  /// carimbos e o anel das zonas do mundo.
  Future<Map<String, String>> continentes();

  /// As perguntas certas e os carimbos ganhos.
  ProgressoVolta progresso();

  Future<void> guardarProgresso(ProgressoVolta progresso);

  /// Se já tocou em «Embarcar» na capa: depois disso, a capa segue
  /// sozinha.
  bool get embarcou;

  Future<void> marcarEmbarque();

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
  static const ficheiroContinentes = 'assets/data/mundo/continentes.json';

  /// Mudar a versão se o formato mudar. A v1 (3 certas de 5 e um carimbo
  /// por província ou país) fica guardada, mas já não se lê: as perguntas
  /// mudaram e a regra também.
  static const chave = 'dondza.mundo.v2';
  static const chaveDicas = 'dondza.dicas.v1';
  static const chaveEmbarque = 'dondza.mundo-embarque.v1';

  final AssetBundle _bundle;
  final SharedPreferencesWithCache? _prefs;

  /// Em produção só aparecem os lugares que um professor já reviu.
  final bool soRevistos;

  final _memoria = <String, String>{};

  Future<({List<Lugar> lugares, List<Zona> zonas})>? _leitura;

  /// Em produção, uma zona só aparece com todos os lugares revistos (senão
  /// o carimbo ficava com menos perguntas).
  @override
  Future<List<Lugar>> lugares() async {
    final (:lugares, :zonas) = await _todos();
    if (!soRevistos) return lugares;
    final revistos = {
      for (final l in lugares)
        if (l.revisto) l.id,
    };
    final mostrar = {
      for (final zona in zonas)
        if (zona.lugares.every(revistos.contains)) ...zona.lugares,
    };
    return [
      for (final lugar in lugares)
        if (mostrar.contains(lugar.id)) lugar,
    ];
  }

  @override
  Future<List<Zona>> zonas() async => (await _todos()).zonas;

  /// A fotografia de cada lugar e a de cada pergunta, uma vez cada.
  @override
  Future<List<CreditoFoto>> creditos() async => {
    // Um conjunto: o mesmo autor, no mesmo lugar, aparece uma só vez,
    // pela ordem dos lugares.
    for (final lugar in (await _todos()).lugares) ...{
      (lugar: lugar.nome, credito: lugar.credito),
      for (final pergunta in lugar.perguntas)
        for (final imagem in [?pergunta.imagem, ...pergunta.imagens])
          if (imagem.credito.isNotEmpty)
            (lugar: lugar.nome, credito: imagem.credito),
    },
  }.toList();

  /// O ficheiro, lido uma vez. Se a leitura falha, esquece-a: «Tentar
  /// outra vez» lê de novo.
  Future<({List<Lugar> lugares, List<Zona> zonas})> _todos() =>
      _leitura ??= _ler().catchError((Object erro, StackTrace pilha) {
        _leitura = null;
        Error.throwWithStackTrace(erro, pilha);
      });

  Future<({List<Lugar> lugares, List<Zona> zonas})> _ler() async {
    final json =
        jsonDecode(await _bundle.loadString(ficheiro)) as Map<String, Object?>;
    return (
      lugares: [
        for (final item in json['lugares']! as List)
          Lugar.fromJson(item as Map<String, Object?>),
      ],
      zonas: [
        for (final item in json['zonas']! as List)
          Zona.fromJson(item as Map<String, Object?>),
      ],
    );
  }

  @override
  Future<LinguasHistoria> linguasHistoria() async => LinguasHistoria.fromJson(
    jsonDecode(await _bundle.loadString(ficheiroMarcas))
        as Map<String, Object?>,
  );

  @override
  Future<Map<String, String>> continentes() async {
    final json = jsonDecode(
      await _bundle.loadString(ficheiroContinentes),
    ) as Map<String, Object?>;
    return (json['continentes']! as Map).cast<String, String>();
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

  static const _vazio = (certas: <String>{}, carimbos: <String, DateTime>{});

  @override
  ProgressoVolta progresso() {
    final texto = _getString(chave);
    if (texto == null) return _vazio;
    try {
      final json = jsonDecode(texto) as Map<String, Object?>;
      return (
        certas: {...(json['certas'] as List? ?? const []).cast<String>()},
        carimbos: {
          for (final MapEntry(:key, :value)
              in (json['carimbos'] as Map? ?? const {})
                  .cast<String, String>()
                  .entries)
            key: DateTime.parse(value),
        },
      );
    } on Object catch (erro) {
      debugPrint('Volta ao mundo inválida, a recomeçar: $erro');
      return _vazio;
    }
  }

  @override
  Future<void> guardarProgresso(ProgressoVolta progresso) => _setString(
    chave,
    jsonEncode({
      'certas': [...progresso.certas],
      'carimbos': {
        for (final MapEntry(:key, :value) in progresso.carimbos.entries)
          key: value.toIso8601String(),
      },
    }),
  );

  @override
  bool get embarcou => _getString(chaveEmbarque) != null;

  @override
  Future<void> marcarEmbarque() => _setString(chaveEmbarque, '1');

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
