import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/account/account_controller.dart';
import '../../../core/progress/progress_controller.dart';
import '../../../core/progress/trail_position.dart';
import '../../../core/trail_level.dart';
import '../../../core/widgets/widgets.dart';
import '../../lesson/lesson_flow.dart';
import '../data/trail_repository.dart';
import '../domain/trail_unit.dart';
import '../domain/trail_window.dart';
import '../trail_geometry.dart';
import 'guest_banner.dart';
import 'next_level_teaser.dart';
import 'profile_saved_banner.dart';
import 'trail_map.dart';
import 'trail_top_bar.dart';
import 'unit_card.dart';
import 'xp_bonus_banner.dart';

/// A trilha de um nível (T02, T01 ou T03): topo, níveis, cartão da
/// unidade, mapa e, no fim, o próximo nível ou a faixa 2× XP.
///
/// As posições vêm dos HTML ([TrailGeometry]); o mapa fica centrado se o
/// ecrã for mais largo do que 390 dp e faz scroll se for mais baixo.
class TrailView extends ConsumerWidget {
  const TrailView({super.key, required this.level, this.withProfile = false});

  final TrailLevel level;

  /// Iniciante com perfil (T04): sem a faixa do convidado e com o cartão
  /// da unidade mais acima.
  final bool withProfile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unit = ref.watch(trailUnitsProvider).value?[level];
    final position = ref.watch(progressProvider.select((p) => p.trail));
    final justCreated = ref.watch(accountProvider.select((a) => a.justCreated));
    if (unit == null) return const Scaffold();

    final step = _stepIn(unit, position);
    final geometry = TrailGeometry.of(level);
    final unitTop = withProfile
        ? TrailGeometry.unitTopWithProfile
        : geometry.unitTop;
    double y(double html) => html - TrailGeometry.htmlTop;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: SizedBox(
            height: y(geometry.footerTop) + 96,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Center(
                    child: SizedBox(
                      width: TrailGeometry.width,
                      child: TrailMap(
                        level: level,
                        slots: trailWindow(unit, step),
                        onStart: () {
                          // O aviso «Perfil criado…» do T04 já cumpriu.
                          ref.read(accountProvider.notifier).dismissCreated();
                          LessonFlow(context, ref).start();
                        },
                      ),
                    ),
                  ),
                ),
                _Band(top: y(16), child: const TrailTopBar()),
                _Band(
                  top: y(68),
                  child: LevelStepper(current: level),
                ),
                if (level == TrailLevel.iniciante && !withProfile)
                  _Band(top: y(116), child: const GuestBanner()),
                _Band(
                  top: y(unitTop),
                  child: UnitCard(unit: unit, progress: step / unit.lessons),
                ),
                if (withProfile && justCreated)
                  _Band(
                    top: y(TrailGeometry.profileSavedTop),
                    child: ProfileSavedBanner(
                      xp: ref.read(progressProvider).xp,
                    ),
                  ),
                _Band(
                  top: y(geometry.footerTop),
                  child: _Footer(unit: unit, step: step),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Passo a mostrar neste nível: o atual, ou tudo feito / nada feito se a
  /// trilha estiver noutro nível.
  int _stepIn(TrailUnit unit, TrailPosition position) {
    if (position.level == level) return position.step;
    return position.level.number > level.number ? unit.steps : 0;
  }
}

/// Faixa de largura total com 16 dp de margem dos lados.
class _Band extends StatelessWidget {
  const _Band({required this.top, required this.child});

  final double top;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Positioned(left: 16, right: 16, top: top, child: child);
  }
}

/// No fim da trilha: o nível seguinte (Iniciante, Médio) ou a faixa 2× XP
/// (Difícil).
class _Footer extends StatelessWidget {
  const _Footer({required this.unit, required this.step});

  final TrailUnit unit;
  final int step;

  @override
  Widget build(BuildContext context) {
    final next = unit.level.next;
    if (next == null) return const XpBonusBanner();
    return NextLevelTeaser(
      next: next,
      remaining: unit.steps - step,
      onTap: () => showComingSoon(context),
    );
  }
}
