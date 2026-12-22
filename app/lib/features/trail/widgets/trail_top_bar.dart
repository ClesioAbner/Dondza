import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../core/catalog/category_repository.dart';
import '../../../core/clock.dart';
import '../../../core/progress/progress_controller.dart';
import '../../../core/widgets/widgets.dart';

/// Topo da trilha: o tema escolhido (abre o J02) e os contadores de
/// sequência, XP e vidas.
class TrailTopBar extends ConsumerWidget {
  const TrailTopBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final now = ref.watch(clockProvider)();

    return Row(
      spacing: 10,
      children: [
        const _CategoryChip(),
        const Spacer(),
        StreakCounter(
          days: progress.streak.current(now),
          onTap: () => context.push(AppRoutes.sequencia),
        ),
        XpCounter(xp: progress.xp),
        HeartsCounter(
          count: progress.lives.count,
          onTap: () => context.push(AppRoutes.semVidas),
        ),
      ],
    );
  }
}

/// Pílula com o ícone e o nome do tema e a seta para baixo.
class _CategoryChip extends ConsumerWidget {
  const _CategoryChip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = ref.watch(progressProvider.select((p) => p.categoryId));
    final category = ref.watch(categoryCatalogProvider).value?.byId(id);
    if (category == null) return const SizedBox(height: 40);

    return DzTappable(
      onTap: () => context.push(AppRoutes.categorias),
      semanticLabel: 'Tema: ${category.name}. Mudar',
      child: Container(
        height: 40,
        padding: const EdgeInsets.only(left: 6, right: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: DzColors.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            Image.asset(
              category.icon,
              width: 28,
              height: 28,
              excludeFromSemantics: true,
            ),
            Text(
              category.name,
              style: DzText.body.copyWith(
                fontSize: 14,
                height: 1.2,
                fontWeight: FontWeight.w500,
              ),
            ),
            const DzIcon(
              DzIcons.chevronDown,
              size: 16,
              color: DzColors.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
