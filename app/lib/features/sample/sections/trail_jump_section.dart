import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/progress/progress_controller.dart';
import '../../../core/progress/trail_position.dart';
import '../../../core/trail_level.dart';
import '../../../core/widgets/widgets.dart';
import 'sample_section.dart';

/// Atalhos para testar a trilha no telemóvel sem jogar as lições todas:
/// põem o convidado num nível e passo e abrem a aba Trilha.
class TrailJumpSection extends ConsumerWidget {
  const TrailJumpSection({super.key});

  static const _jumps = [
    ('T02 · Iniciante, lição 2', TrailPosition(step: 1)),
    ('T01 · Médio, lição 3', TrailPosition(level: TrailLevel.medio, step: 2)),
    (
      'T01 · Médio, teste final (→ X02)',
      TrailPosition(level: TrailLevel.medio, step: 6),
    ),
    (
      'T03 · Difícil, lição 2',
      TrailPosition(level: TrailLevel.dificil, step: 1),
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SampleSection(
      title: 'TESTES DA TRILHA',
      children: [
        for (final (label, position) in _jumps)
          DzButton(
            label: label,
            variant: DzButtonVariant.outlined,
            onPressed: () {
              ref.read(progressProvider.notifier).jumpTo(position);
              context.go(AppRoutes.trilha);
            },
          ),
      ],
    );
  }
}
