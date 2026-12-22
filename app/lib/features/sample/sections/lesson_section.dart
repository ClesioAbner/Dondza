import 'package:flutter/widgets.dart';

import '../../../app/theme.dart';
import '../../../core/dondo.dart';
import '../../../core/widgets/widgets.dart';
import 'sample_section.dart';

/// Peças da lição: cabeçalho, Dondo com balão, opções e contadores.
class LessonSection extends StatelessWidget {
  const LessonSection({super.key});

  @override
  Widget build(BuildContext context) {
    void tap() {}
    return SampleSection(
      title: 'LIÇÃO',
      children: [
        LessonHeader(
          progress: 0.4,
          lives: 4,
          onClose: tap,
          onHeartsTap: tap,
          animateLifeLoss: true,
        ),
        DondoBubble.question(
          text: 'Que rio atravessa Tete e desagua no oceano Índico?',
          mascot: DondoPose.pensa.inQuestion,
        ),
        DondoBubble.hint(
          text: 'Por onde queres começar? Podes mudar a qualquer momento.',
          mascot: DondoPose.boa.inHint,
        ),
        AnswerOption(letter: 'A', label: 'Zambeze', onTap: tap),
        AnswerOption(
          letter: 'B',
          label: 'Limpopo',
          state: AnswerState.selected,
          onTap: tap,
        ),
        const AnswerOption(
          letter: 'C',
          label: 'Save',
          state: AnswerState.correct,
        ),
        const AnswerOption(
          letter: 'D',
          label: 'Rovuma',
          state: AnswerState.wrong,
        ),
        Wrap(
          spacing: DzSpacing.l,
          children: [
            HeartsCounter(count: 5, onTap: tap),
            StreakCounter(days: 7, onTap: tap),
            const XpCounter(xp: 1140),
          ],
        ),
        const Row(
          spacing: 10,
          children: [
            Expanded(
              child: StatTile(
                label: 'XP TOTAL',
                icon: DzIcons.star,
                color: DzColors.accent,
                iconStroke: 2.2,
                semanticValue: '40',
                value: AnimatedCount(40),
              ),
            ),
            Expanded(
              child: StatTile(
                label: 'PRECISÃO',
                icon: DzIcons.check,
                color: DzColors.primary,
                iconStroke: 2.6,
                value: Text('80%'),
              ),
            ),
            Expanded(
              child: StatTile(
                label: 'TEMPO',
                icon: DzIcons.clock,
                color: DzColors.onSurface,
                value: Text('1:24'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
