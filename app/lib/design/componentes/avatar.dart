import 'dart:io';

import 'package:flutter/widgets.dart';

import '../cores.dart';
import 'imagem.dart';

/// A cara redonda de uma pessoa: a fotografia dela ou, se não houver, um
/// dos seis bichos de `assets/img/bichos/`. O bicho sai do [id] da pessoa,
/// por isso é sempre o mesmo, em todos os ecrãs e em todos os telemóveis.
///
/// O anel por fora é o `box-shadow` dos desenhos: não ocupa espaço.
class Avatar extends StatelessWidget {
  const Avatar({
    super.key,
    required this.id,
    required this.tamanho,
    this.foto,
    this.ficheiro,
    this.anel = 0,
    this.corAnel = CorExtra.branco,
    this.descricao = 'Fotografia de perfil',
    this.redondo = true,
  });

  /// Os seis bichos, pela ordem em que se escolhem.
  static const bichos = [
    'bicho_leao.svg',
    'bicho_elefante.svg',
    'bicho_hipopotamo.svg',
    'bicho_coruja.svg',
    'bicho_tartaruga.svg',
    'bicho_galinha.svg',
  ];

  /// O bicho de quem tem este [id]. Uma soma simples dos caracteres (e não o
  /// `hashCode`, que pode mudar entre versões do Dart).
  static String bichoDe(String id) {
    var soma = 0;
    for (final unidade in id.codeUnits) {
      soma = (soma * 31 + unidade) & 0x7fffffff;
    }
    return 'bichos/${bichos[soma % bichos.length]}';
  }

  /// O identificador estável da pessoa.
  final String id;
  final double tamanho;

  /// Fotografia de exemplo, em `assets/img/<foto>.jpg`.
  final String? foto;

  /// Fotografia escolhida pela pessoa, guardada no telemóvel. Tem prioridade
  /// sobre [foto].
  final String? ficheiro;

  final double anel;
  final Color corAnel;

  /// O que o leitor de ecrã diz.
  final String descricao;

  /// Redondo (o normal) ou quadrado (a fotografia presa no caderno do
  /// Encontrámos).
  final bool redondo;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: descricao,
      child: Container(
        width: tamanho,
        height: tamanho,
        decoration: BoxDecoration(
          shape: redondo ? BoxShape.circle : BoxShape.rectangle,
          color: CorExtra.verdeClaro,
          boxShadow: anel > 0
              ? [BoxShadow(color: corAnel, spreadRadius: anel)]
              : null,
        ),
        clipBehavior: redondo ? Clip.antiAlias : Clip.hardEdge,
        child: _imagem(context),
      ),
    );
  }

  Widget _imagem(BuildContext context) {
    final bicho = Imagem(
      bichoDe(id),
      largura: tamanho,
      altura: tamanho,
      ajuste: BoxFit.cover,
    );
    final cache = (tamanho * MediaQuery.devicePixelRatioOf(context)).ceil();
    if (ficheiro case final caminho?) {
      return Image.file(
        File(caminho),
        fit: BoxFit.cover,
        cacheWidth: cache,
        // A fotografia pode ter sido apagada: fica o bicho.
        errorBuilder: (_, _, _) => bicho,
      );
    }
    if (foto case final exemplo?) {
      return Image.asset(
        Imagem.caminho('$exemplo.jpg'),
        fit: BoxFit.cover,
        cacheWidth: cache,
      );
    }
    return bicho;
  }
}
