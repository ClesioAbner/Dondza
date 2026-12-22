import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../app/tokens.dart';
import '../motion.dart';

/// Área tocável da Dondza: semântica de botão e um leve afundar ao tocar
/// (`motion.duration.tap`, 150 ms).
///
/// Todos os elementos tocáveis (botões, opções, nós da trilha) usam este
/// widget, para o toque e a acessibilidade serem iguais em toda a app.
class DzTappable extends StatefulWidget {
  const DzTappable({
    super.key,
    required this.child,
    required this.onTap,
    this.semanticLabel,
    this.selected,
  });

  final Widget child;

  /// `null` desativa o toque.
  final VoidCallback? onTap;

  /// Texto lido pelo leitor de ecrã (os `aria-label` dos HTML).
  final String? semanticLabel;

  /// Para opções que podem estar escolhidas.
  final bool? selected;

  @override
  State<DzTappable> createState() => _DzTappableState();
}

class _DzTappableState extends State<DzTappable> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  void _handleTap() {
    HapticFeedback.selectionClick();
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final scale = _pressed && !context.reduceMotion ? 0.97 : 1.0;
    return Semantics(
      button: true,
      enabled: enabled,
      selected: widget.selected,
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? _handleTap : null,
        onTapDown: enabled ? (_) => _setPressed(true) : null,
        onTapUp: enabled ? (_) => _setPressed(false) : null,
        onTapCancel: () => _setPressed(false),
        child: AnimatedScale(
          scale: scale,
          duration: DzMotion.tap,
          curve: DzMotion.out,
          child: widget.child,
        ),
      ),
    );
  }
}
