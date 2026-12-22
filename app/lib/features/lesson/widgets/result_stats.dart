import 'package:flutter/widgets.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/lesson_session.dart';

/// Os três cartões do B13: XP (a contar), precisão e tempo.
class ResultStats extends StatelessWidget {
  const ResultStats({super.key, required this.result});

  final LessonResult result;

  @override
  Widget build(BuildContext context) {
    final time = formatDuration(result.duration);
    return Row(
      spacing: 10,
      children: [
        Expanded(
          child: StatTile(
            label: 'XP TOTAL',
            icon: DzIcons.star,
            color: DzColors.accent,
            iconStroke: 2.2,
            semanticValue: '${result.xp}',
            value: AnimatedCount(result.xp),
          ),
        ),
        Expanded(
          child: StatTile(
            label: 'PRECISÃO',
            icon: DzIcons.check,
            color: DzColors.primary,
            iconStroke: 2.6,
            semanticValue: '${result.accuracy}%',
            value: Text('${result.accuracy}%'),
          ),
        ),
        Expanded(
          child: StatTile(
            label: 'TEMPO',
            icon: DzIcons.clock,
            color: DzColors.onSurface,
            semanticValue: time,
            value: Text(time),
          ),
        ),
      ],
    );
  }
}

/// `m:ss` (ex.: 1:24).
String formatDuration(Duration duration) {
  final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
  return '${duration.inMinutes}:$seconds';
}
