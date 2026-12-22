import 'package:flutter/widgets.dart';

import '../../app/theme.dart';
import '../motion.dart';
import 'dz_button.dart';
import 'dz_icon.dart';

/// Painel de feedback no fundo da lição (B11 certo, B12 errado).
///
/// Sobe de baixo (320 ms); o ícone de 40 dp salta; o «+10 XP» aparece a
/// subir. Verde (`successContainer`) no certo, vermelho no erro.
class FeedbackSheet extends StatelessWidget {
  const FeedbackSheet({
    super.key,
    required this.correct,
    required this.title,
    required this.explanation,
    required this.onContinue,
    this.xpEarned,
  });

  final bool correct;
  final String title;
  final String explanation;
  final VoidCallback onContinue;

  /// Mostrado ao lado do título quando a resposta está certa.
  final int? xpEarned;

  @override
  Widget build(BuildContext context) {
    final accent = correct ? DzColors.primaryDark : DzColors.error;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(24, 22, 24, 28 + bottomInset),
        decoration: BoxDecoration(
          color: correct ? DzColors.successContainer : DzColors.errorContainer,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(DzRadius.sheet),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              spacing: 12,
              children: [
                _ResultIcon(correct: correct, color: accent),
                Expanded(child: _Title(title, accent, xpEarned)),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              explanation,
              style: DzText.body.copyWith(
                height: 1.45,
                color: DzColors.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            DzButton(
              label: 'Continuar',
              onPressed: onContinue,
              variant: correct
                  ? DzButtonVariant.primary
                  : DzButtonVariant.danger,
            ),
          ],
        ),
      ),
    ).dzAnimate(context).dzSheetIn();
  }
}

/// Círculo de 40 dp com o visto ou o x.
class _ResultIcon extends StatelessWidget {
  const _ResultIcon({required this.correct, required this.color});

  final bool correct;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: DzIcon(
        correct ? DzIcons.check : DzIcons.close,
        size: correct ? 24 : 22,
        color: DzColors.onPrimary,
        strokeWidth: 3,
      ),
    ).dzAnimate(context).dzPop();
  }
}

/// Título 22/500 com o XP ganho em laranja.
class _Title extends StatelessWidget {
  const _Title(this.text, this.color, this.xp);

  final String text;
  final Color color;
  final int? xp;

  @override
  Widget build(BuildContext context) {
    final style = DzText.title.copyWith(fontWeight: FontWeight.w500);
    return Text.rich(
      TextSpan(
        style: style.copyWith(color: color),
        children: [
          TextSpan(text: text),
          if (xp != null) ...[
            const TextSpan(text: ' '),
            WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              child: Text(
                '+$xp XP',
                style: style.copyWith(color: DzColors.accent),
              ).dzAnimate(context).dzRise(),
            ),
          ],
        ],
      ),
    );
  }
}
