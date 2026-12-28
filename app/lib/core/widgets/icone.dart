/// Ícones de traço da Dondza (grelha 24, traço 2 por omissão).
///
/// Os caminhos SVG vêm dos HTML de `dondza-design/screens`, para o desenho
/// ficar igual ao design.
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Os ícones usados na app. O valor é o atributo `d` do `<path>`.
enum Icones {
  close('M6 6l12 12M18 6L6 18'),
  back('M15 5l-7 7 7 7'),
  chevronRight('M9 5l7 7-7 7'),
  chevronDown('M6 9l6 6 6-6'),
  check('M5 12l4 4 10-10'),
  heart(
    'M12 21s-7.5-4.6-9.6-9.2A5.4 5.4 0 0 1 12 6.2a5.4 5.4 0 0 1 9.6 5.6'
    'C19.5 16.4 12 21 12 21z',
  ),
  flame(
    'M12 3c1 4 5 5 5 10a5 5 0 0 1-10 0c0-2 1-3 2-4 0 2 1 3 2 3 0-3-1-5 1-9z',
  ),
  star(
    'M12 3l2.7 5.6 6.1.9-4.4 4.3 1 6.1L12 17l-5.4 2.9 1-6.1L3.2 9.5l6.1-.9z',
  ),
  clock('M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18zM12 7v5l3 2'),
  book('M4 5a2 2 0 0 1 2-2h13v15H6a2 2 0 0 0-2 2zM4 20a2 2 0 0 0 2 1h13v-3'),
  lock('M6 11h12v9H6zM8 11V8a4 4 0 0 1 8 0v3'),
  award('M12 15a6 6 0 1 0 0-12 6 6 0 0 0 0 12zM8.5 14l-1.5 7 5-3 5 3-1.5-7'),
  sparkle(
    'M12 3l1.8 5.2L19 10l-5.2 1.8L12 17l-1.8-5.2L5 10l5.2-1.8z'
    'M19 16l.8 2.2L22 19l-2.2.8L19 22l-.8-2.2L16 19l2.2-.8z',
  ),
  swords(
    'M14.5 17.5L3 6V3h3l11.5 11.5M13 19l6-6M16 16l4 4M19 21l2-2'
    'M9.5 17.5L21 6V3h-3L6.5 14.5M11 19l-6-6M8 16l-4 4M5 21l-2-2',
  ),
  trophy(
    'M8 4h8v5a4 4 0 0 1-8 0zM8 6H4v1a4 4 0 0 0 4 4M16 6h4v1a4 4 0 0 1-4 4'
    'M12 13v4M8 21h8M10 17h4',
  ),
  user('M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM4 21a8 8 0 0 1 16 0'),
  users(
    'M9 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM2 21a7 7 0 0 1 14 0'
    'M16 3.5a4 4 0 0 1 0 7.5M18 14a6 6 0 0 1 4 7',
  ),
  trail(
    'M6 19a2 2 0 1 0 0-4 2 2 0 0 0 0 4zM18 9a2 2 0 1 0 0-4 2 2 0 0 0 0 4z'
    'M6 15V9a4 4 0 0 1 4-4h4M18 9v6a4 4 0 0 1-4 4h-4',
  ),
  freeze('M12 2v20M4.5 6.5l15 11M19.5 6.5l-15 11M9 3.5l3 2 3-2M9 20.5l3-2 3 2'),
  mail('M4 6h16v12H4zM4 7l8 6 8-6'),
  phone(
    'M5 4h4l2 5-2.5 1.5a11 11 0 0 0 5 5L15 13l5 2v4a1 1 0 0 1-1 1A16 16 0 0 1 4 5'
    'a1 1 0 0 1 1-1z',
  ),
  bell('M6 17v-6a6 6 0 0 1 12 0v6l2 2H4zM10 21h4'),
  sliders('M4 7h10M18 7h2M4 17h2M10 17h10M16 4v6M8 14v6'),
  pencil('M4 20h4L19 9l-4-4L4 16zM14 6l4 4'),
  shield('M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z'),
  download('M12 4v12M7 11l5 5 5-5M4 20h16'),
  downloadPack('M12 3v12M7 10l5 5 5-5M5 21h14'),
  checklist(
    'M10 6h10M10 12h10M10 18h10M4 6l1.2 1.2L7.5 5M4 12l1.2 1.2L7.5 11'
    'M4 18l1.2 1.2L7.5 17',
  ),
  document('M6 3h9l4 4v14H6zM14 3v5h5M9 13h7M9 17h5'),
  file('M6 3h9l4 4v14H6zM14 3v5h5'),
  device('M8 3h8v18H8zM11 18h2'),
  logout('M15 4h4v16h-4M10 8l-4 4 4 4M6 12h10'),
  chat('M4 5h16v11H9l-5 4z'),
  camera('M4 8h3l2-3h6l2 3h3v12H4zM12 17a3.5 3.5 0 1 0 0-7 3.5 3.5 0 0 0 0 7z'),
  plus('M12 5v14M5 12h14'),
  search('M11 18a7 7 0 1 0 0-14 7 7 0 0 0 0 14zM20 20l-4-4'),
  filter('M4 6h16M7 12h10M10 18h4'),
  hash('M4 9h16M4 15h16M10 3L8 21M16 3l-2 18'),
  copy('M9 9h11v11H9zM5 15H4V4h11v1'),
  share('M4 12v8h16v-8M12 3v13M7 8l5-5 5 5'),
  refresh('M20 11a8 8 0 1 0-2.3 5.7M20 4v7h-7'),
  wifiOff(
    'M3 3l18 18M5 9a11 11 0 0 1 4-2.5M19 9a11 11 0 0 0-3.5-2.4'
    'M8.5 13a6 6 0 0 1 2-1.2M15.5 13a6 6 0 0 0-1.5-1M12 18h.01',
  );

  const Icones(this.path);

  final String path;
}

/// Desenha um [Icones] com a cor e a espessura de traço pedidas.
class Icone extends StatelessWidget {
  const Icone(
    this.icon, {
    super.key,
    this.size = 24,
    required this.color,
    this.strokeWidth = 2,
  });

  final Icones icon;
  final double size;
  final Color color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SvgPicture.string(
        _svg(icon.path, color, strokeWidth),
        width: size,
        height: size,
      ),
    );
  }
}

/// SVG completo de um ícone de traço. O flutter_svg guarda em cache por texto,
/// por isso cada combinação só é lida uma vez.
String _svg(String path, Color color, double stroke) {
  return '<svg viewBox="0 0 24 24" fill="none" stroke="${_hex(color)}" '
      'stroke-opacity="${color.a}" stroke-width="$stroke" '
      'stroke-linecap="round" stroke-linejoin="round">'
      '<path d="$path"/></svg>';
}

String _hex(Color c) {
  final rgb = c.toARGB32() & 0xFFFFFF;
  return '#${rgb.toRadixString(16).padLeft(6, '0')}';
}
