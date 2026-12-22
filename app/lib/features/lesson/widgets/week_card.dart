import 'package:flutter/widgets.dart';

import '../../../app/theme.dart';
import '../../../core/clock.dart';
import '../../../core/widgets/widgets.dart';

/// Os 7 dias da semana (segunda a domingo) no X01. Os dias jogados têm um
/// círculo laranja com visto; os outros ficam vazios.
class WeekCard extends StatelessWidget {
  const WeekCard({super.key, required this.today, required this.playedOn});

  final DateTime today;

  /// Se houve lição nesse dia.
  final bool Function(DateTime day) playedOn;

  static const _letters = ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'];
  static const _names = [
    'segunda',
    'terça',
    'quarta',
    'quinta',
    'sexta',
    'sábado',
    'domingo',
  ];

  @override
  Widget build(BuildContext context) {
    final monday = dayOf(today).subtract(Duration(days: today.weekday - 1));
    return Container(
      // 16 × 18 no HTML, menos a borda de 2 dp (lá é uma sombra inset).
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(DzRadius.xl),
        border: Border.all(color: DzColors.outlineVariant, width: 2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var i = 0; i < 7; i++)
            _Day(
              letter: _letters[i],
              name: _names[i],
              played: playedOn(monday.add(Duration(days: i))),
            ),
        ],
      ),
    );
  }
}

/// Letra 12 e círculo de 36 dp.
class _Day extends StatelessWidget {
  const _Day({required this.letter, required this.name, required this.played});

  final String letter;
  final String name;
  final bool played;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        label: played ? '$name, jogado' : '$name, sem lição',
        excludeSemantics: true,
        child: Column(
          spacing: 6,
          children: [
            Text(
              letter,
              style: DzText.bodySmall.copyWith(
                fontSize: 12,
                height: 1.2,
                color: DzColors.onSurfaceVariant,
              ),
            ),
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: played ? DzColors.accent : DzColors.surfaceContainer,
                shape: BoxShape.circle,
              ),
              child: played
                  ? const DzIcon(
                      DzIcons.check,
                      size: 18,
                      strokeWidth: 3,
                      color: DzColors.onPrimary,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
