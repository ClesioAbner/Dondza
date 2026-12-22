import 'package:flutter/widgets.dart';

import '../../app/theme.dart';
import 'dz_tappable.dart';

/// Ligação em texto, sem fundo (ex.: «Já tenho conta» no H42).
/// Alvo de toque com 44 dp de altura.
class DzLinkButton extends StatelessWidget {
  const DzLinkButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Por omissão 14/500 verde.
  final TextStyle? style;

  static const _default = TextStyle(
    fontFamily: DzText.family,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: DzColors.primary,
  );

  @override
  Widget build(BuildContext context) {
    return DzTappable(
      onTap: onPressed,
      semanticLabel: label,
      child: SizedBox(
        height: DzSizes.touchMin,
        child: Center(child: Text(label, style: style ?? _default)),
      ),
    );
  }
}
