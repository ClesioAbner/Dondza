import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// A escolha de avatar guardada na conta: o avatar e a pele, nunca uma
/// imagem. O cabelo, a roupa e o fundo vêm com cada avatar.
@immutable
class EscolhaAvatar {
  const EscolhaAvatar({
    required this.avatar,
    this.pele = peleOmissao,
    this.fundo,
  });

  /// A pele de uma conta antiga que não a guardou.
  static const peleOmissao = 1;

  /// O id do avatar (`curto`, `trancas`…), como em `avatares.json`.
  final String avatar;

  /// A posição da pele em `peles` (os números nunca mudam).
  final int pele;

  /// O fundo de uma conta antiga, que fica até escolher outro avatar;
  /// `null`: o do avatar.
  final int? fundo;

  /// Outro avatar: o fundo antigo sai e vale o do avatar novo.
  EscolhaAvatar comAvatar(String avatar, {required int pele}) =>
      EscolhaAvatar(avatar: avatar, pele: pele);

  EscolhaAvatar comPele(int pele) =>
      EscolhaAvatar(avatar: avatar, pele: pele, fundo: fundo);

  @override
  bool operator ==(Object other) =>
      other is EscolhaAvatar &&
      other.avatar == avatar &&
      other.pele == pele &&
      other.fundo == fundo;

  @override
  int get hashCode => Object.hash(avatar, pele, fundo);
}

/// Um tom de pele, a sombra dele e o que o leitor de ecrã diz.
typedef Pele = ({Color pele, Color sombra, String descricao});

/// Um dos desenhos, com a pele e o fundo com que aparece na lista.
typedef DesenhoAvatar = ({
  String id,
  String descricao,
  String imagem,
  int pele,
  int fundo,
});

/// Os avatares de `assets/data/avatares.json`: 36 desenhos (18 homens e
/// 18 mulheres), 8 peles e os fundos. As cores guardam-se por posição e os
/// números nunca mudam; [ordemPeles] é só a ordem no ecrã. Os SVG têm
/// `{PELE}`, `{SOMBRA}` e `{FUNDO}`, trocados aqui pelas cores antes de
/// desenhar. Para juntar avatares basta o JSON.
class CatalogoAvatares {
  CatalogoAvatares({
    required this.peles,
    required this.ordemPeles,
    required this.fundos,
    required this.fundoDaLista,
    required this.avatares,
  });

  factory CatalogoAvatares.fromJson(Map<String, Object?> json) =>
      CatalogoAvatares(
        peles: [
          for (final p in _lista(json['peles']))
            (
              pele: _cor(p['pele']! as String),
              sombra: _cor(p['sombra']! as String),
              descricao: p['descricao'] as String? ?? '',
            ),
        ],
        ordemPeles: (json['ordemPeles'] as List<Object?>? ?? const [])
            .cast<int>(),
        fundos: [
          for (final f in json['fundos']! as List<Object?>) _cor(f! as String),
        ],
        fundoDaLista: json['fundoDaLista'] as int? ?? 0,
        avatares: [
          for (final a in _lista(json['avatares']))
            (
              id: a['id']! as String,
              descricao: a['descricao']! as String,
              imagem: a['imagem']! as String,
              pele: a['pele'] as int? ?? EscolhaAvatar.peleOmissao,
              fundo: a['fundo'] as int? ?? 0,
            ),
        ],
      );

  static const ficheiro = 'assets/data/avatares.json';
  static const pasta = 'assets/img/avatares';

  final List<Pele> peles;

  /// As posições das peles pela ordem do ecrã (da mais escura à mais
  /// clara); sem ela, a ordem da lista.
  final List<int> ordemPeles;
  final List<Color> fundos;

  /// O fundo de todos na lista, menos o escolhido.
  final int fundoDaLista;
  final List<DesenhoAvatar> avatares;

  /// As peles pela ordem do ecrã: a posição e a cor.
  List<(int, Pele)> get pelesNoEcra => [
    for (final i
        in ordemPeles.isEmpty
            ? List.generate(peles.length, (i) => i)
            : ordemPeles)
      if (i >= 0 && i < peles.length) (i, peles[i]),
  ];

  /// [desenho] como aparece na lista: com a pele dele e o fundo da lista.
  EscolhaAvatar naLista(DesenhoAvatar desenho) => EscolhaAvatar(
    avatar: desenho.id,
    pele: desenho.pele,
    fundo: fundoDaLista,
  );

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

  /// Os SVG já pintados, guardados em memória (com o fundo do tema, se o
  /// houver).
  final _pintados = <(EscolhaAvatar, Color?), String>{};
  final _originais = <String, String>{};

  DesenhoAvatar? desenho(String id) =>
      avatares.where((a) => a.id == id).firstOrNull;

  /// O SVG de [escolha], com as cores trocadas; `null` se o avatar não
  /// existe (um id antigo). Com [fundoTema] (o escuro), o fundo é esse.
  Future<String?> svg(
    EscolhaAvatar escolha, {
    Color? fundoTema,
    AssetBundle? bundle,
  }) async {
    final desenho = this.desenho(escolha.avatar);
    if (desenho == null) return null;
    await _original(desenho, bundle);
    return svgJa(escolha, fundoTema: fundoTema);
  }

  /// Como [svg], mas sem esperar: `null` se o desenho ainda não foi lido.
  /// Os desenhos lêem-se uma vez e ficam em memória, pintados ou não.
  String? svgJa(EscolhaAvatar escolha, {Color? fundoTema}) {
    final chave = (escolha, fundoTema);
    if (_pintados[chave] case final pronto?) return pronto;
    final desenho = this.desenho(escolha.avatar);
    final original = desenho == null ? null : _originais[desenho.id];
    if (desenho == null || original == null) return null;
    final pele = peles[escolha.pele.clamp(0, peles.length - 1)];
    final fundo =
        fundoTema ??
        fundos[(escolha.fundo ?? desenho.fundo).clamp(0, fundos.length - 1)];
    return _pintados[chave] = original
        .replaceAll('{PELE}', _hex(pele.pele))
        .replaceAll('{SOMBRA}', _hex(pele.sombra))
        .replaceAll('{FUNDO}', _hex(fundo));
  }

  Future<String> _original(DesenhoAvatar desenho, AssetBundle? bundle) async =>
      _originais[desenho.id] ??= await (bundle ?? rootBundle).loadString(
        '$pasta/${desenho.imagem}',
      );

  /// Lê o catálogo e os desenhos (texto, uns poucos kB cada) e guarda-os
  /// para [lido]: trocar de avatar ou de pele desenha logo, sem piscar.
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
