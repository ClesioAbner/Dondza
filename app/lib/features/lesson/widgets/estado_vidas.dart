import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/aparencia.dart';
import '../../../core/progress/controlador_progresso.dart';
import '../../../core/progress/vidas.dart';
import '../../../core/relogio.dart';
import '../../../core/widgets/componentes.dart';
import 'estatisticas_resultado.dart';

/// Os 5 corações do X03 e a contagem até à próxima vida, atualizada a cada
/// segundo.
class EstadoVidas extends ConsumerStatefulWidget {
  const EstadoVidas({super.key});

  @override
  ConsumerState<EstadoVidas> createState() => _EstadoVidas();
}

class _EstadoVidas extends ConsumerState<EstadoVidas> {
  late final Timer _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      ref.read(progressoProvider.notifier).refreshLives();
      setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lives = ref.watch(progressoProvider.select((p) => p.lives));
    final untilNext = lives.untilNext(ref.read(relogioProvider)());
    return Column(
      children: [
        Semantics(
          label: lives.count == 1 ? '1 vida' : '${lives.count} vidas',
          excludeSemantics: true,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 8,
            children: [
              for (var i = 0; i < Vidas.max; i++)
                Icone(
                  Icones.heart,
                  size: 34,
                  color: i < lives.count ? Cores.error : Cores.outlineVariant,
                ),
            ],
          ),
        ),
        if (untilNext != null) ...[
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              text: 'Próxima vida em ',
              children: [
                TextSpan(
                  text: formatDuration(untilNext),
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Cores.onSurface,
                  ),
                ),
              ],
            ),
            style: Tipografia.bodySmall.copyWith(color: Cores.onSurfaceVariant),
          ),
        ],
      ],
    );
  }
}
