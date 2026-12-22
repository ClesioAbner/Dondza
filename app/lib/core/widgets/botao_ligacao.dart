import 'package:flutter/widgets.dart';

import '../../app/aparencia.dart';
import 'tocavel.dart';

/// Ligação em texto, sem fundo (ex.: «Alterar número» no A08).
/// Alvo de toque com 44 dp de altura.
class BotaoLigacao extends StatelessWidget {
  const BotaoLigacao({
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
    fontFamily: Tipografia.family,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: Cores.primary,
  );

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onPressed,
      semanticLabel: label,
      child: SizedBox(
        height: Tamanhos.touchMin,
        child: Center(child: Text(label, style: style ?? _default)),
      ),
    );
  }
}
