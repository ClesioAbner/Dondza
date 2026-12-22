import 'package:flutter/widgets.dart';

import '../../core/trail_level.dart';
import 'widgets/trail_view.dart';

/// T03 · Difícil: nós em losango laranja e 2× XP em todas as lições.
class TrilhaDificilScreen extends StatelessWidget {
  const TrilhaDificilScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const TrailView(level: TrailLevel.dificil);
}
