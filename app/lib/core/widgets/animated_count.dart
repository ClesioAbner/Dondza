import 'package:flutter/widgets.dart';

import '../../app/tokens.dart';
import '../motion.dart';

/// Número que conta de 0 até [value] (`xpCount`: 1100 ms, atraso 300).
class AnimatedCount extends StatefulWidget {
  const AnimatedCount(this.value, {super.key, this.style});

  final int value;
  final TextStyle? style;

  @override
  State<AnimatedCount> createState() => _AnimatedCountState();
}

class _AnimatedCountState extends State<AnimatedCount>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: DzMotion.xpCount,
  );
  late final _count = CurvedAnimation(parent: _controller, curve: DzCurves.up);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (context.reduceMotion) {
      _controller.value = 1;
    } else {
      Future.delayed(DzMotion.xpCountDelay, () {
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
