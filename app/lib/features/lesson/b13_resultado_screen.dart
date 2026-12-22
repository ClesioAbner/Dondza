import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/dondo.dart';
import '../../core/motion.dart';
import '../../core/progress/progress_controller.dart';
import '../../core/trail_level.dart';
import '../../core/widgets/widgets.dart';
import 'domain/lesson_session.dart';
import 'lesson_controller.dart';
import 'widgets/result_stats.dart';
import 'widgets/streak_card.dart';

/// B13 · Lição completa: o Dondo em festa, XP, precisão, tempo e sequência.
class LicaoCompletaScreen extends ConsumerWidget {
  const LicaoCompletaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(
      lessonControllerProvider.select((session) => session?.result),
    );
    if (result == null) return const SizedBox.shrink();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.trilha);
      },
      child: DzScreen(
        body: LessonCompleteSummary(result: result),
        action: DzButton(
          label: 'Continuar',
          onPressed: () => _continue(context, ref, result),
        ),
      ),
    );
  }

  /// Depois da primeira lição: convite para guardar (H42). Depois: o nível
  /// novo (X02) se o teste final o abriu, a sequência (X01) na primeira
  /// lição do dia, ou a trilha.
  void _continue(BuildContext context, WidgetRef ref, LessonResult result) {
    final progress = ref.read(progressProvider);
    if (!progress.savePromptSeen && !result.context.practice) {
      ref.read(progressProvider.notifier).markSavePromptSeen();
      context.push(AppRoutes.guardar);
    } else if (result.unlocked == TrailLevel.dificil) {
      context.go(AppRoutes.novoNivel);
    } else if (result.firstToday) {
      context.go(AppRoutes.sequencia);
    } else {
      context.go(AppRoutes.trilha);
    }
  }
}

/// Conteúdo do B13 (também fica visível por trás do H42).
class LessonCompleteSummary extends StatelessWidget {
  const LessonCompleteSummary({super.key, required this.result});

  final LessonResult result;

  @override
  Widget build(BuildContext context) {
    final lesson = result.context;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 62),
          Center(
            child: const Dondo(
              DondoPose.festa,
              size: DzSizes.mascotCelebration,
            ).dzAnimate(context).dzJump(),
          ),
          const SizedBox(height: 22),
          Text(
            'Lição completa!',
            textAlign: TextAlign.center,
            style: DzText.display.copyWith(
              fontWeight: FontWeight.w600,
              color: DzColors.primary,
            ),
          ).dzAnimate(context).dzUp(),
          const SizedBox(height: 8),
          Text(
            lesson.finalTest
                ? '${lesson.unitTitle}, teste final.'
                : '${lesson.unitTitle}, lição ${lesson.number} de ${lesson.count}.',
            textAlign: TextAlign.center,
            style: DzText.body.copyWith(
              height: 1.45,
              color: DzColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 51),
          ResultStats(result: result),
          const SizedBox(height: 36),
          StreakCard(days: result.streakDays),
        ],
      ),
    );
  }
}
