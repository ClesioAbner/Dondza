import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/dondo.dart';
import '../../core/motion.dart';
import '../../core/trail_level.dart';
import '../../core/widgets/widgets.dart';
import '../lesson/lesson_controller.dart';
import '../lesson/lesson_flow.dart';
import 'widgets/level_badge.dart';
import 'widgets/perk_tile.dart';

/// X02 · Nível novo: aparece depois do teste final do Médio. O losango
/// com o «3» entra a crescer, com raios a rodar por trás.
class NivelNovoScreen extends ConsumerWidget {
  const NivelNovoScreen({super.key});

  static const _level = TrailLevel.dificil;
  static const _previous = TrailLevel.medio;

  /// Centro vertical do losango (e dos raios): 244 no HTML, menos os 8 dp
  /// de cima.
  static const _centerY = 236.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accuracy = ref.watch(
      lessonControllerProvider.select((s) => s?.result?.accuracy),
    );
    void close() => context.go(AppRoutes.trilha);

    return DzScreen(
      body: SizedBox(
        height: 504 + 3 * 54 + 2 * 8,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Positioned(
              left: 0,
              right: 0,
              top: _centerY - LevelRays.length,
              child: Center(child: LevelRays()),
            ),
            const Positioned(
              left: 0,
              right: 0,
              top: _centerY - LevelBadge.size / 2,
              child: Center(child: LevelBadge(number: 3)),
            ),
            const Positioned(
              right: 18,
              top: 72,
              child: Dondo(DondoPose.festa, size: 100),
            ),
            Positioned(
              left: 12,
              top: 8,
              child: DzIconButton(
                icon: DzIcons.close,
                semanticLabel: 'Fechar',
                onPressed: close,
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              top: 362,
              child: _Unlocked(accuracy: accuracy),
            ),
            const Positioned(left: 24, right: 24, top: 504, child: _Perks()),
          ],
        ),
      ),
      action: DzButton(
        label: 'Começar o nível ${_level.label}',
        variant: DzButtonVariant.accent,
        onPressed: () => LessonFlow(context, ref).start(),
      ),
    );
  }
}

/// «NÍVEL 3 DESBLOQUEADO», o título e como acabou o nível anterior.
class _Unlocked extends StatelessWidget {
  const _Unlocked({required this.accuracy});

  /// Percentagem de certas no teste final, se se souber.
  final int? accuracy;

  @override
  Widget build(BuildContext context) {
    const level = NivelNovoScreen._level;
    final previous = NivelNovoScreen._previous.label;
    final finished = accuracy == null
        ? 'Terminaste o $previous.'
        : 'Terminaste o $previous com $accuracy% certas.';
    return Column(
      spacing: 8,
      children: [
        Text(
          'NÍVEL ${level.number} DESBLOQUEADO',
          style: DzText.label.copyWith(
            fontWeight: FontWeight.w500,
            letterSpacing: 1.68,
            color: DzColors.accent,
          ),
        ),
        Semantics(
          header: true,
          child: Text(
            'Agora és ${level.label}!',
            textAlign: TextAlign.center,
            style: DzText.display.copyWith(
              fontSize: 32,
              height: 1.1,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.64,
            ),
          ).dzAnimate(context).dzUp(),
        ),
        Text(
          '$finished O caminho muda a partir daqui.',
          textAlign: TextAlign.center,
          style: DzText.body.copyWith(color: DzColors.onSurfaceVariant),
        ),
      ],
    );
  }
}

/// As três vantagens do Difícil.
class _Perks extends StatelessWidget {
  const _Perks();

  @override
  Widget build(BuildContext context) {
    return const Column(
      spacing: 8,
      children: [
        PerkTile(icon: DzIcons.award, text: 'Perguntas ao nível de exame'),
        PerkTile(icon: DzIcons.sparkle, text: '2× XP em cada lição'),
        PerkTile(icon: DzIcons.swords, text: 'Batalhas de mestre'),
      ],
    );
  }
}
