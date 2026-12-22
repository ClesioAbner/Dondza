import 'package:flutter/widgets.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/lesson_session.dart';
import '../domain/question.dart';
import 'answer_state_of.dart';
import 'word_chips.dart';

/// Completar a frase (B15): a frase com o espaço e as palavras por baixo.
class FillBlankBody extends StatelessWidget {
  const FillBlankBody({
    super.key,
    required this.session,
    required this.onSelect,
    required this.onClear,
  });

  final LessonSession session;
  final ValueChanged<int> onSelect;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final question = session.question;
    final parts = (question.sentence ?? Question.blank).split(Question.blank);
    final selected = session.selected;
    final style = DzText.title.copyWith(
      fontWeight: FontWeight.w500,
      height: 1.6,
      color: DzColors.onSurface,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
          decoration: BoxDecoration(
            color: DzColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(DzRadius.xl),
          ),
          child: Text.rich(
            TextSpan(
              style: style,
              children: [
                TextSpan(text: parts.first),
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: BlankChip(
                    word: selected == null ? null : question.options[selected],
                    state: selected == null
                        ? AnswerState.idle
                        : answerStateOf(session, selected),
                    onTap: session.answered || selected == null
                        ? null
                        : onClear,
                  ),
                ),
                TextSpan(text: parts.length > 1 ? parts[1] : ''),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        WordChips(
          words: question.options,
          used: selected,
          onTap: session.answered ? null : onSelect,
        ),
      ],
    );
  }
}
