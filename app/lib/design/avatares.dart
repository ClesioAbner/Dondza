import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// A escolha de avatar guardada na conta: só três valores, nunca uma
/// imagem (design → 8.1 Avatares).
@immutable
class EscolhaAvatar {
  const EscolhaAvatar({
    required this.avatar,
    this.pele = peleOmissao,
    this.fundo = 0,
  });

  /// O tom de pele de quem abre o ecrã pela primeira vez (o segundo).
  static const peleOmissao = 1;

  /// O id do avatar (`curto`, `trancas`…), como em `avatares.json`.
  final String avatar;

  /// A posição da pele em `peles` e do fundo em `fundos`.
  final int pele;
  final int fundo;

  EscolhaAvatar copyWith({String? avatar, int? pele, int? fundo}) =>
      EscolhaAvatar(
        avatar: avatar ?? this.avatar,
        pele: pele ?? this.pele,
        fundo: fundo ?? this.fundo,
      );

  @override
  bool operator ==(Object other) =>
      other is EscolhaAvatar &&
      other.avatar == avatar &&
      other.pele == pele &&
      other.fundo == fundo;

  @override
  int get hashCode => Object.hash(avatar, pele, fundo);
}

/// Um tom de pele e a sombra dele.
typedef Pele = ({Color pele, Color sombra});

/// Um dos 12 desenhos.
typedef DesenhoAvatar = ({String id, String descricao, String imagem});

/// Os avatares de `assets/data/avatares.json`: 12 desenhos, 5 peles e
/// 6 fundos. Os SVG têm `{PELE}`, `{SOMBRA}` e `{FUNDO}`, trocados aqui
/// pelas cores antes de desenhar. Para juntar avatares basta o JSON.
class CatalogoAvatares {
  CatalogoAvatares({
    required this.peles,
    required this.fundos,
    required this.avatares,
  });

  factory CatalogoAvatares.fromJson(Map<String, Object?> json) =>
      CatalogoAvatares(
        peles: [
          for (final p in _lista(json['peles']))
            (
              pele: _cor(p['pele']! as String),
              sombra: _cor(p['sombra']! as String),
            ),
        ],
        fundos: [
          for (final f in json['fundos']! as List<Object?>) _cor(f! as String),
        ],
        avatares: [
          for (final a in _lista(json['avatares']))
            (
              id: a['id']! as String,
              descricao: a['descricao']! as String,
              imagem: a['imagem']! as String,
            ),
        ],
      );

  static const ficheiro = 'assets/data/avatares.json';
  static const pasta = 'assets/img/avatares';

  final List<Pele> peles;
  final List<Color> fundos;
  final List<DesenhoAvatar> avatares;

  /// O catálogo, lido uma vez. Se a leitura falha, esquece-a.
  static Future<CatalogoAvatares>? _leitura;

  static Future<CatalogoAvatares> ler([AssetBundle? bundle]) =>
      _leitura ??= _ler(bundle ?? rootBundle)
          .catchError((Object erro, StackTrace pilha) {
            _leitura = null;
            Error.throwWithStackTrace(erro, pilha);
          });

  static Future<CatalogoAvatares> _ler(AssetBundle bundle) async =>
      CatalogoAvatares.fromJson(
        jsonDecode(await bundle.loadString(ficheiro)) as Map<String, Object?>,
      );

  /// O catálogo já lido, para desenhar sem esperar; `null` antes disso.
  static CatalogoAvatares? get lido => _lido;
  static CatalogoAvatares? _lido;

  /// Os SVG já pintados, guardados em memória.
  final _pintados = <EscolhaAvatar, String>{};
  final _originais = <String, String>{};

  DesenhoAvatar? desenho(String id) =>
      avatares.where((a) => a.id == id).firstOrNull;

  /// O SVG de [escolha], com as cores trocadas; `null` se o avatar não
  /// existe (um id antigo).
  Future<String?> svg(EscolhaAvatar escolha, [AssetBundle? bundle]) async {
    final desenho = this.desenho(escolha.avatar);
    if (desenho == null) return null;
    await _original(desenho, bundle);
    return svgJa(escolha);
  }

  /// Como [svg], mas sem esperar: `null` se o desenho ainda não foi lido.
  /// Depois de [preparar], todos estão lidos e trocar de avatar, pele ou
  /// fundo desenha logo, sem piscar.
  String? svgJa(EscolhaAvatar escolha) {
    if (_pintados[escolha] case final pronto?) return pronto;
    final desenho = this.desenho(escolha.avatar);
    final original = desenho == null ? null : _originais[desenho.id];
    if (original == null) return null;
    final pele = peles[escolha.pele.clamp(0, peles.length - 1)];
    final fundo = fundos[escolha.fundo.clamp(0, fundos.length - 1)];
    return _pintados[escolha] = original
        .replaceAll('{PELE}', _hex(pele.pele))
        .replaceAll('{SOMBRA}', _hex(pele.sombra))
        .replaceAll('{FUNDO}', _hex(fundo));
  }

  Future<String> _original(DesenhoAvatar desenho, AssetBundle? bundle) async =>
      _originais[desenho.id] ??= await (bundle ?? rootBundle).loadString(
        '$pasta/${desenho.imagem}',
      );

  /// Lê o catálogo e os 12 desenhos (uns 25 kB) e guarda-os para [lido].
  static Future<CatalogoAvatares> preparar([AssetBundle? bundle]) async {
    final catalogo = await ler(bundle);
    await Future.wait([
      for (final desenho in catalogo.avatares)
        catalogo._original(desenho, bundle),
    ]);
    return _lido = catalogo;
  }

  static List<Map<String, Object?>> _lista(Object? json) =>
      (json! as List<Object?>).cast<Map<String, Object?>>();

  static Color _cor(String hex) =>
      Color(int.parse('FF${hex.substring(1)}', radix: 16));

  static String _hex(Color cor) =>
      '#${(cor.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
}
