import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/clock.dart';
import '../../../core/progress/lives.dart';
import '../../../core/progress/progress_controller.dart';
import '../../../core/widgets/widgets.dart';
import 'result_stats.dart';

/// Os 5 corações do X03 e a contagem até à próxima vida, atualizada a cada
/// segundo.
class LivesStatus extends ConsumerStatefulWidget {
  const LivesStatus({super.key});

  @override
  ConsumerState<LivesStatus> createState() => _LivesStatusState();
}

class _LivesStatusState extends ConsumerState<LivesStatus> {
  late final Timer _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      ref.read(progressProvider.notifier).refreshLives();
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
    final lives = ref.watch(progressProvider.select((p) => p.lives));
    final untilNext = lives.untilNext(ref.read(clockProvider)());
    return Column(
      children: [
        Semantics(
          label: lives.count == 1 ? '1 vida' : '${lives.count} vidas',
          excludeSemantics: true,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 8,
            children: [
              for (var i = 0; i < Lives.max; i++)
                DzIcon(
                  DzIcons.heart,
                  size: 34,
                  color: i < lives.count
                      ? DzColors.error
                      : DzColors.outlineVariant,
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
                    color: DzColors.onSurface,
                  ),
                ),
              ],
            ),
            style: DzText.bodySmall.copyWith(color: DzColors.onSurfaceVariant),
          ),
        ],
      ],
    );
  }
}
