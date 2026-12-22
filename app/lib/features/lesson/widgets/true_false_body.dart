import 'package:flutter/widgets.dart';

import '../../../app/theme.dart';
import '../../../core/motion.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/lesson_session.dart';
import 'answer_state_of.dart';

/// Os dois cartões Verdadeiro / Falso do B14.
class TrueFalseBody extends StatelessWidget {
  const TrueFalseBody({
    super.key,
    required this.session,
    required this.onSelect,
  });

  final LessonSession session;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final labels = session.question.options;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        spacing: 12,
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: _TrueFalseCard(
                label: labels[i],
                icon: i == 0 ? DzIcons.check : DzIcons.close,
                state: answerStateOf(session, i),
                animate: session.selected == i,
                onTap: session.answered ? null : () => onSelect(i),
              ),
            ),
        ],
      ),
    );
  }
}

/// Cartão de 150 dp: círculo de 52 dp com o ícone e o texto 18/500.
class _TrueFalseCard extends StatelessWidget {
  const _TrueFalseCard({
    required this.label,
    required this.icon,
    required this.state,
    required this.animate,
    required this.onTap,
  });

  final String label;
  final DzIcons icon;
  final AnswerState state;
  final bool animate;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (background, border, circle) = switch (state) {
      AnswerState.idle => (
        DzColors.surface,
        DzColors.outlineVariant,
        DzColors.surfaceContainerLow,
      ),
      AnswerState.selected => (
        DzColors.secondaryContainer,
        DzColors.primary,
        DzColors.primary,
      ),
      AnswerState.correct => (
        DzColors.successContainer,
        DzColors.primary,
        DzColors.primary,
      ),
      AnswerState.wrong => (
        DzColors.errorContainer,
        DzColors.error,
        DzColors.error,
      ),
    };
    final idle = state == AnswerState.idle;

    Widget card = Dz3DBox(
      height: 150,
      radius: DzRadius.xl,
      color: background,
      borderColor: border,
      baseColor: idle ? border : border.withValues(alpha: 0.33),
      depth: 5,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 10,
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: circle, shape: BoxShape.circle),
            child: DzIcon(
              icon,
              size: 26,
              strokeWidth: 2.6,
              color: idle ? DzColors.primaryDark : DzColors.onPrimary,
            ),
          ),
          Text(label, style: DzText.question.copyWith(height: 1.2)),
        ],
      ),
    );
    if (animate && state == AnswerState.wrong) {
      card = card.dzAnimate(context).dzShake();
    }

    return DzTappable(
      onTap: onTap,
      selected: state == AnswerState.selected,
      semanticLabel: switch (state) {
        AnswerState.correct => '$label, certo',
        AnswerState.wrong => '$label, errado',
        AnswerState.selected => '$label, escolhido',
        AnswerState.idle => label,
      },
      child: card,
    );
  }
}
