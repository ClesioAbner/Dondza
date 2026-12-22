import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/account/account_controller.dart';
import '../../core/clock.dart';
import '../../core/dondo.dart';
import '../../core/motion.dart';
import '../../core/progress/progress_controller.dart';
import '../../core/widgets/widgets.dart';

/// H38 · Perfil criado: o Dondo em festa, o que ficou guardado (XP,
/// sequência, meta) e o lembrete diário. Segue para a trilha (T04).
class PerfilProntoScreen extends ConsumerWidget {
  const PerfilProntoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(accountProvider.select((a) => a.profile));
    final progress = ref.watch(progressProvider);
    final now = ref.watch(clockProvider)();
    if (profile == null) return const Scaffold();

    return DzScreen(
      backdrop: const _Panel(),
      action: DzButton(
        label: 'Continuar a trilha',
        onPressed: () => context.go(AppRoutes.trilha),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Hero(),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Greeting(firstName: profile.firstName),
                const SizedBox(height: 26),
                _SavedStats(
                  xp: progress.xp,
                  days: progress.streak.current(now),
                  goal: profile.goal.label,
                ),
                const SizedBox(height: 12),
                _ReminderRow(
                  on: profile.reminder,
                  hour: profile.reminderHour,
                  onChanged: (on) => ref
                      .read(accountProvider.notifier)
                      .update((p) => p.copyWith(reminder: on)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Painel verde-claro do topo: 282 dp abaixo da barra de estado (290 no
/// HTML, que começa 8 dp acima) e também por trás dela.
class _Panel extends StatelessWidget {
  const _Panel();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.paddingOf(context).top + 282,
      decoration: const BoxDecoration(
        color: DzColors.surfaceContainerLow,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
    );
  }
}

/// O Dondo de 210 em festa, 32 dp abaixo da barra de estado.
class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 282,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: EdgeInsets.only(bottom: 40),
          child: Dondo(DondoPose.festa, size: 210),
        ),
      ),
    );
  }
}

/// «Bem-vinda, Ana!» (32/600 verde) e a frase por baixo.
class _Greeting extends StatelessWidget {
  const _Greeting({required this.firstName});

  final String firstName;

  @override
  Widget build(BuildContext context) {
    Widget title = Semantics(
      header: true,
      child: Text(
        'Bem-vinda, $firstName!',
        textAlign: TextAlign.center,
        style: DzText.headline.copyWith(
          fontSize: 32,
          height: 1.1,
          letterSpacing: -0.64,
          color: DzColors.primary,
        ),
      ),
    );
    if (!context.reduceMotion) {
      title = title
          .animate()
          .fadeIn(duration: DzMotion.transition, curve: DzMotion.out)
          .moveY(begin: 12, end: 0, duration: DzMotion.transition);
    }
    return Column(
      spacing: 8,
      children: [
        title,
        Text(
          'O teu perfil está pronto. Vamos manter a sequência?',
          textAlign: TextAlign.center,
          style: DzText.body.copyWith(
            height: 1.4,
            color: DzColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Cartão de 80 dp com 3 colunas: XP, sequência e meta.
class _SavedStats extends StatelessWidget {
  const _SavedStats({required this.xp, required this.days, required this.goal});

  final int xp;
  final int days;
  final String goal;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(DzRadius.xl),
        border: Border.all(color: DzColors.outlineVariant),
      ),
      child: Row(
        children: [
          _Stat(value: Text('$xp'), label: 'XP guardados'),
          const _Divider(),
          _Stat(
            value: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                const DzIcon(DzIcons.flame, size: 18, color: DzColors.accent),
                Text('$days'),
              ],
            ),
            label: days == 1 ? 'dia seguido' : 'dias seguidos',
          ),
          const _Divider(),
          _Stat(value: Text(goal), label: 'meta diária'),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final Widget value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: MergeSemantics(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 6,
          children: [
            DefaultTextStyle.merge(
              style: DzText.title.copyWith(
                fontWeight: FontWeight.w500,
                height: 1,
              ),
              child: value,
            ),
            Text(
              label,
              style: DzText.bodySmall.copyWith(
                fontSize: 12,
                height: 1.2,
                color: DzColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Traço vertical de 1 dp, com 14 dp de margem em cima e em baixo.
class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      margin: const EdgeInsets.symmetric(vertical: 14),
      color: DzColors.outlineVariant,
    );
  }
}

/// «Lembrete diário — Todos os dias às 19:00» com o interruptor.
class _ReminderRow extends StatelessWidget {
  const _ReminderRow({
    required this.on,
    required this.hour,
    required this.onChanged,
  });

  final bool on;
  final int hour;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 5, 13, 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: DzColors.outlineVariant),
      ),
      child: Row(
        spacing: 12,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: DzColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Center(
              child: DzIcon(
                DzIcons.bell,
                size: 18,
                color: DzColors.primaryDark,
                strokeWidth: 1.9,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lembrete diário',
                  style: DzText.body.copyWith(
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  'Todos os dias às $hour:00',
                  style: DzText.bodySmall.copyWith(
                    fontSize: 12,
                    color: DzColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          DzSwitch(
            value: on,
            semanticLabel: 'Lembrete diário',
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
