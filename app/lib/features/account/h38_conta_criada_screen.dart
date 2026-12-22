import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../app/rotas.dart';
import '../../core/account/controlador_conta.dart';
import '../../core/dondo.dart';
import '../../core/movimento.dart';
import '../../core/progress/controlador_progresso.dart';
import '../../core/relogio.dart';
import '../../core/widgets/componentes.dart';

/// H38 · Perfil criado: o Dondo em festa, o que ficou guardado (XP,
/// sequência, meta) e o lembrete diário. Segue para a trilha (T04).
class EcraPerfilPronto extends ConsumerWidget {
  const EcraPerfilPronto({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(contaProvider.select((a) => a.profile));
    final progress = ref.watch(progressoProvider);
    final now = ref.watch(relogioProvider)();
    if (profile == null) return const Scaffold();

    return Ecra(
      backdrop: const _Painel(),
      action: Botao(
        label: 'Continuar a trilha',
        onPressed: () => context.go(Rotas.trilha),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Destaque(),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Saudacao(firstName: profile.firstName),
                const SizedBox(height: 26),
                _Guardados(
                  xp: progress.xp,
                  days: progress.streak.current(now),
                  goal: profile.goal.label,
                ),
                const SizedBox(height: 12),
                _LinhaLembrete(
                  on: profile.reminder,
                  hour: profile.reminderHour,
                  onChanged: (on) => ref
                      .read(contaProvider.notifier)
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
class _Painel extends StatelessWidget {
  const _Painel();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.paddingOf(context).top + 282,
      decoration: const BoxDecoration(
        color: Cores.surfaceContainerLow,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
    );
  }
}

/// O Dondo de 210 em festa, 32 dp abaixo da barra de estado.
class _Destaque extends StatelessWidget {
  const _Destaque();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 282,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: EdgeInsets.only(bottom: 40),
          child: Dondo(PoseDondo.festa, size: 210),
        ),
      ),
    );
  }
}

/// «Bem-vinda, Ana!» (32/600 verde) e a frase por baixo.
class _Saudacao extends StatelessWidget {
  const _Saudacao({required this.firstName});

  final String firstName;

  @override
  Widget build(BuildContext context) {
    Widget title = Semantics(
      header: true,
      child: Text(
        'Bem-vinda, $firstName!',
        textAlign: TextAlign.center,
        style: Tipografia.headline.copyWith(
          fontSize: 32,
          height: 1.1,
          letterSpacing: -0.64,
          color: Cores.primary,
        ),
      ),
    );
    if (!context.reduceMotion) {
      title = title
          .animate()
          .fadeIn(duration: Movimento.transition, curve: Movimento.out)
          .moveY(begin: 12, end: 0, duration: Movimento.transition);
    }
    return Column(
      spacing: 8,
      children: [
        title,
        Text(
          'O teu perfil está pronto. Vamos manter a sequência?',
          textAlign: TextAlign.center,
          style: Tipografia.body.copyWith(
            height: 1.4,
            color: Cores.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Cartão de 80 dp com 3 colunas: XP, sequência e meta.
class _Guardados extends StatelessWidget {
  const _Guardados({required this.xp, required this.days, required this.goal});

  final int xp;
  final int days;
  final String goal;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Raios.xl),
        border: Border.all(color: Cores.outlineVariant),
      ),
      child: Row(
        children: [
          _Numero(value: Text('$xp'), label: 'XP guardados'),
          const _Divisoria(),
          _Numero(
            value: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                const Icone(Icones.flame, size: 18, color: Cores.accent),
                Text('$days'),
              ],
            ),
            label: days == 1 ? 'dia seguido' : 'dias seguidos',
          ),
          const _Divisoria(),
          _Numero(value: Text(goal), label: 'meta diária'),
        ],
      ),
    );
  }
}

class _Numero extends StatelessWidget {
  const _Numero({required this.value, required this.label});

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
              style: Tipografia.title.copyWith(
                fontWeight: FontWeight.w500,
                height: 1,
              ),
              child: value,
            ),
            Text(
              label,
              style: Tipografia.bodySmall.copyWith(
                fontSize: 12,
                height: 1.2,
                color: Cores.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Traço vertical de 1 dp, com 14 dp de margem em cima e em baixo.
class _Divisoria extends StatelessWidget {
  const _Divisoria();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      margin: const EdgeInsets.symmetric(vertical: 14),
      color: Cores.outlineVariant,
    );
  }
}

/// «Lembrete diário — Todos os dias às 19:00» com o interruptor.
class _LinhaLembrete extends StatelessWidget {
  const _LinhaLembrete({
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
        border: Border.all(color: Cores.outlineVariant),
      ),
      child: Row(
        spacing: 12,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Cores.surfaceContainerLow,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Center(
              child: Icone(
                Icones.bell,
                size: 18,
                color: Cores.primaryDark,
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
                  style: Tipografia.body.copyWith(
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  'Todos os dias às $hour:00',
                  style: Tipografia.bodySmall.copyWith(
                    fontSize: 12,
                    color: Cores.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Interruptor(
            value: on,
            semanticLabel: 'Lembrete diário',
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
