import 'package:flutter/widgets.dart';

import '../../app/tokens.dart';
import '../movimento.dart';

/// Número que conta de 0 até [value] (`xpCount`: 1100 ms, atraso 300).
class ContagemAnimada extends StatefulWidget {
  const ContagemAnimada(this.value, {super.key, this.style});

  final int value;
  final TextStyle? style;

  @override
  State<ContagemAnimada> createState() => _EstadoContagem();
}

class _EstadoContagem extends State<ContagemAnimada>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: Movimento.xpCount,
  );
  late final _count = CurvedAnimation(parent: _controller, curve: Curvas.up);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (context.reduceMotion) {
      _controller.value = 1;
    } else {
      Future.delayed(Movimento.xpCountDelay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _count.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${widget.value}',
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _count,
        builder: (_, _) => Text(
          '${(widget.value * _count.value).round()}',
          style: widget.style,
        ),
      ),
    );
  }
}
