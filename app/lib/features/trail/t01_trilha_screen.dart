import 'package:flutter/widgets.dart';

import '../../core/trail_level.dart';
import 'widgets/trail_view.dart';

/// T01 · Médio: nós em quadrado arredondado e o troféu do teste final.
class TrilhaMedioScreen extends StatelessWidget {
  const TrilhaMedioScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const TrailView(level: TrailLevel.medio);
}
