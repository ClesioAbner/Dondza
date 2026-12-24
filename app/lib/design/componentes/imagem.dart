import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../cores.dart';
import '../medidas.dart';

/// Uma imagem de `assets/img/`, PNG, JPG ou SVG, pelo nome do ficheiro.
/// Decorativa: o texto ao lado diz o que é.
class Imagem extends StatelessWidget {
  const Imagem(
    this.ficheiro, {
    super.key,
    this.largura,
    this.altura,
    this.ajuste = BoxFit.contain,
  });

  final String ficheiro;
  final double? largura;
  final double? altura;
  final BoxFit ajuste;

  static String caminho(String ficheiro) => 'assets/img/$ficheiro';

  @override
  Widget build(BuildContext context) {
    final caminho = Imagem.caminho(ficheiro);
    return ExcludeSemantics(
      child: ficheiro.endsWith('.svg')
          ? SvgPicture.asset(
              caminho,
              width: largura,
              height: altura,
              fit: ajuste,
            )
          : Image.asset(caminho, width: largura, height: altura, fit: ajuste),
    );
  }
}

/// Uma bandeira (flag-icons, MIT) com cantos redondos e um anel à volta.
class Bandeira extends StatelessWidget {
  const Bandeira(
    this.codigo, {
    super.key,
    required this.largura,
    required this.altura,
    this.raio = 6,
    this.anel = Sombra.anelBranco,
  });

  /// Contorno fino escuro (`box-shadow: 0 0 0 1px #1F2A2220`).
  static const contornoFino = [
    BoxShadow(color: CorExtra.linhaBandeira, spreadRadius: 1),
  ];

  /// O código do país (`mz`) ou o ficheiro (`fl_mz.svg`).
  final String codigo;
  final double largura;
  final double altura;
  final double raio;
  final List<BoxShadow> anel;

  String get _ficheiro => codigo.endsWith('.svg') ? codigo : 'fl_$codigo.svg';

  @override
  Widget build(BuildContext context) {
    return Container(
      width: largura,
      height: altura,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(raio),
        boxShadow: anel,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(raio),
        child: Imagem(_ficheiro, ajuste: BoxFit.cover),
      ),
    );
  }
}
