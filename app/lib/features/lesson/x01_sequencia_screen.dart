import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/clock.dart';
import '../../core/motion.dart';
import '../../core/progress/progress_controller.dart';
import '../../core/widgets/widgets.dart';
import 'widgets/freeze_card.dart';
import 'widgets/week_card.dart';

/// X01 · Sequência: aparece depois da primeira lição do dia. Mostra os
/// dias seguidos, a semana e as proteções.
class SequenciaScreen extends ConsumerWidget {
  const SequenciaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider)();
    final streak = ref.watch(progressProvider.select((p) => p.streak));
    final days = streak.current(now);

    return DzScreen(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 112),
            _StreakHero(days: days, isBest: days >= streak.best),
            const SizedBox(height: 117),
            WeekCard(today: now, playedOn: streak.playedOn),
            const SizedBox(height: 19),
            if (streak.freezes > 0) FreezeCard(freezes: streak.freezes),
          ],
        ),
      ),
      action: DzButton(
        label: 'Continuar',
        onPressed: () => context.go(AppRoutes.trilha),
      ),
    );
  }
}

/// A chama de 160 dp com o número, o título e a frase por baixo.
class _StreakHero extends StatelessWidget {
  const _StreakHero({required this.days, required this.isBest});

  final int days;
  final bool isBest;

  @override
  Widget build(BuildContext context) {
    const accent = TextStyle(
      fontFamily: DzText.family,
      fontWeight: FontWeight.w600,
      color: DzColors.accent,
    );
    return Column(
      children: [
        SizedBox(
          width: 160,
          height: 160,
          child: Stack(
            children: [
              const DzIcon(
                DzIcons.flame,
                size: 160,
                strokeWidth: 1.4,
                color: DzColors.accent,
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 66,
                child: ExcludeSemantics(
                  child: Text(
                    '$days',
                    textAlign: TextAlign.center,
                    style: accent.copyWith(
                      fontSize: 44,
                      height: 1.2,
                      letterSpacing: -0.88,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: Text(
            days == 1 ? '1 dia seguido!' : '$days dias seguidos!',
            textAlign: TextAlign.center,
            style: accent.copyWith(
              fontSize: 34,
              height: 1.2,
              letterSpacing: -0.68,
            ),
          ).dzAnimate(context).dzUp(),
        ),
        const SizedBox(height: 8),
        Text(
          isBest
              ? 'A tua melhor sequência até hoje.'
              : 'Volta amanhã para chegar aos ${days + 1}.',
          textAlign: TextAlign.center,
          style: DzText.body.copyWith(
            fontSize: 15,
            height: 1.2,
            color: DzColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
