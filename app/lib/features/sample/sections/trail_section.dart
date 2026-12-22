import 'package:flutter/widgets.dart';

import '../../../core/trail_level.dart';
import '../../../core/widgets/widgets.dart';
import 'sample_section.dart';

/// Nós da trilha nos três níveis e o seletor de níveis.
class TrailSection extends StatelessWidget {
  const TrailSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SampleSection(
      title: 'TRILHA',
      children: [
        for (final level in TrailLevel.values) ...[
          LevelStepper(current: level),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Wrap(
              spacing: 20,
              runSpacing: 20,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final state in TrailNodeState.values)
                  TrailNode(
                    level: level,
                    state: state,
                    onTap: state == TrailNodeState.current ? () {} : null,
                    semanticLabel: state == TrailNodeState.current
                        ? 'Lição atual, começar'
                        : null,
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
