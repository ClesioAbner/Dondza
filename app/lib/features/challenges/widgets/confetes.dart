import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../app/aparencia.dart';
import '../../../core/motion/animar.dart';

/// Confetes da vitória (K05): 16 papelinhos que caem 330 dp a rodar, em
/// ciclos de 3,2 s. Com movimento reduzido ficam parados, espalhados.
class Confetes extends StatefulWidget {
  const Confetes({super.key});

  static const _colors = [
    Cores.accent,
    Cores.primary,
    Cores.accentContainerHigh,
    Cores.secondaryContainer,
    Cores.primaryDark,
    Cores.confettiAmber,
  ];

  @override
  State<Confetes> createState() => _EstadoConfetes();
}

class _EstadoConfetes extends State<Confetes>
    with SingleTickerProviderStateMixin {
  static const _cycle = 3.2;
  late final _clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  );

  /// Segundos desde o início (o relógio dá voltas de 3,2 s).
  double _time = 0;
  double _last = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock
        ..addListener(_tick)
        ..repeat();
    }
  }

  void _tick() {
    var delta = _clock.value - _last;
    if (delta < 0) delta += 1;
    _last = _clock.value;
    setState(() => _time += delta * _cycle);
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = context.reduceMotion;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: ClipRect(
          child: SizedBox(
            height: 250,
            child: Stack(
              children: [for (var i = 0; i < 16; i++) _piece(i, still)],
            ),
          ),
        ),
      ),
    );
  }

  Widget _piece(int i, bool still) {
    // Atrasos do HTML: 0,37 s entre cada um, em grupos de 6.
    final delay = (i % 6) * 0.37 + (i ~/ 6) * 0.02;
    final double t;
    if (still) {
      // Parados a meio da queda, cada um a uma altura diferente.
      t = 0.12 + ((i * 7) % 16) / 16 * 0.55;
    } else {
      final local = _time - delay;
      if (local < 0) return const SizedBox.shrink();
      t = (local % _cycle) / _cycle;
    }
    final round = i % 3 == 0;
    final eased = Curves.easeIn.transform(t);
    final opacity = t < 0.08
        ? t / 0.08
        : t > 0.8
        ? (1 - t) / 0.2
        : 1.0;
    return Positioned(
      left: 14 + 23.0 * i,
      top: -30 + 360 * eased,
      child: Opacity(
        opacity: opacity.clamp(0, 1),
        child: Transform.rotate(
          angle: eased * 600 * math.pi / 180,
          child: Container(
            width: round ? 9 : 8,
            height: round ? 9 : 13,
            decoration: BoxDecoration(
              color: Confetes._colors[i % Confetes._colors.length],
              borderRadius: BorderRadius.circular(round ? 5 : 2),
            ),
          ),
        ),
      ),
    );
  }
}
