import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../app/rotas.dart';
import '../../core/movimento.dart';
import '../../core/progress/controlador_progresso.dart';
import '../../core/relogio.dart';
import '../../core/widgets/componentes.dart';
import 'widgets/cartao_congelar.dart';
import 'widgets/cartao_semana.dart';

/// X01 · Sequência: aparece depois da primeira lição do dia. Mostra os
/// dias seguidos, a semana e as proteções.
class EcraSequencia extends ConsumerWidget {
  const EcraSequencia({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(relogioProvider)();
    final streak = ref.watch(progressoProvider.select((p) => p.streak));
    final days = streak.current(now);

    return Ecra(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 112),
            _DestaqueSequencia(days: days, isBest: days >= streak.best),
            const SizedBox(height: 117),
            CartaoSemana(today: now, playedOn: streak.playedOn),
            const SizedBox(height: 19),
            if (streak.freezes > 0) CartaoCongelar(freezes: streak.freezes),
          ],
        ),
      ),
      action: Botao(
        label: 'Continuar',
        onPressed: () => context.go(Rotas.trilha),
      ),
    );
  }
}

/// A chama de 160 dp com o número, o título e a frase por baixo.
class _DestaqueSequencia extends StatelessWidget {
  const _DestaqueSequencia({required this.days, required this.isBest});

  final int days;
  final bool isBest;

  @override
  Widget build(BuildContext context) {
    const accent = TextStyle(
      fontFamily: Tipografia.family,
      fontWeight: FontWeight.w600,
      color: Cores.accent,
    );
    return Column(
      children: [
        SizedBox(
          width: 160,
          height: 160,
          child: Stack(
            children: [
              const Icone(
                Icones.flame,
                size: 160,
                strokeWidth: 1.4,
                color: Cores.accent,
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
          style: Tipografia.body.copyWith(
            fontSize: 15,
            height: 1.2,
            color: Cores.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
