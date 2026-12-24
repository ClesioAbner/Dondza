/// Ícones de traço do design novo: os mesmos `<path>` dos HTML (grelha de
/// 24, traço 2, pontas redondas), desenhados com flutter_svg.
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Os traços (`d` do `<path>`) de cada ícone.
abstract final class Icones {
  static const inicio = 'M4 11l8-7 8 7v9h-5v-6H9v6H4z';
  static const estudar = 'M6 3h8l4 4v14H6zM14 3v4h4M9 12h6M9 16h6';
  static const jogar = 'M8 5l11 7-11 7z';
  static const progresso = 'M5 20V11M12 20V4M19 20v-6';
  static const perfil =
      'M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM4 21a8 8 0 0 1 16 0';
  static const chama =
      'M12 3c1 4 5 5 5 10a5 5 0 0 1-10 0c0-2 1-3 2-4 0 2 1 3 2 3 0-3-1-5 1-9z';
  static const mais = 'M12 5v14M5 12h14';
  static const fechar = 'M6 6l12 12M18 6L6 18';
  static const certo = 'M5 12.5l4.5 4.5L19 7';
}

/// Um ícone de [Icones] com a cor e o tamanho dados. É decorativo: quem o
/// usa dá o texto ao leitor de ecrã.
class Icone extends StatelessWidget {
  const Icone(this.traco, {super.key, required this.cor, this.tamanho = 24});

  final String traco;
  final Color cor;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SvgPicture.string(_svg, width: tamanho, height: tamanho),
    );
  }

  String get _svg {
    final hex = cor.toARGB32().toRadixString(16).padLeft(8, '0');
    final rgb = '#${hex.substring(2)}';
    final opacidade = cor.a;
    return '<svg viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">'
        '<path d="$traco" fill="none" stroke="$rgb" stroke-opacity="$opacidade" '
        'stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
        '</svg>';
  }
}
