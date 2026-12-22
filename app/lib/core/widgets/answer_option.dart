import 'package:flutter/widgets.dart';

import '../../app/theme.dart';
import '../motion.dart';
import 'dz_3d_box.dart';
import 'dz_icon.dart';
import 'dz_tappable.dart';

/// Estado de uma resposta.
enum AnswerState { idle, selected, correct, wrong }

/// Opção de escolha múltipla (B10–B12): 58 dp, raio 16, borda 2 dp,
/// base 3D e a letra num círculo de 30 dp.
///
/// Certa e errada levam sempre um ícone (visto / x): o estado nunca depende
/// só da cor. A certa mostra um anel a expandir; a errada treme.
class AnswerOption extends StatelessWidget {
  const AnswerOption({
    super.key,
    required this.letter,
    required this.label,
    this.state = AnswerState.idle,
    this.onTap,
    this.animate = true,
  });

  final String letter;
  final String label;
  final AnswerState state;

  /// `null` depois de verificada a resposta.
  final VoidCallback? onTap;

  /// Anima o estado certo/errado. Falso na certa revelada depois de um erro.
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final c = _colors[state]!;
    Widget option = Dz3DBox(
      height: DzSizes.answerOption,
      radius: DzRadius.l,
      color: c.background,
      borderColor: c.border,
      baseColor: c.border.withValues(alpha: 0.2),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        spacing: 14,
        children: [
          _LetterBadge(letter, background: c.badge, foreground: c.badgeText),
          Expanded(
            child: Text(
              label,
              style: DzText.bodyLarge.copyWith(fontSize: 17, color: c.text),
            ),
          ),
          if (_stateIcon case final icon?)
            DzIcon(icon, size: 20, color: c.border, strokeWidth: 2.6),
        ],
      ),
    );

    option = switch (state) {
      _ when !animate => option,
      AnswerState.correct =>
        option
            .dzAnimate(context)
            .dzOkRing(radius: DzRadius.l, color: DzColors.primary),
      AnswerState.wrong => option.dzAnimate(context).dzShake(),
      _ => option,
    };

    return DzTappable(
      onTap: onTap,
      selected: state == AnswerState.selected,
      semanticLabel: 'Opção $letter: $label${_semanticSuffix ?? ''}',
      child: option,
    );
  }

  DzIcons? get _stateIcon => switch (state) {
    AnswerState.correct => DzIcons.check,
    AnswerState.wrong => DzIcons.close,
    _ => null,
  };

  String? get _semanticSuffix => switch (state) {
    AnswerState.correct => ', certa',
    AnswerState.wrong => ', errada',
    _ => null,
  };
}

/// Círculo de 30 dp com a letra da opção.
class _LetterBadge extends StatelessWidget {
  const _LetterBadge(
    this.letter, {
    required this.background,
    required this.foreground,
  });

  final String letter;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Text(
        letter,
        style: DzText.bodySmall.copyWith(
          fontWeight: FontWeight.w500,
          color: foreground,
        ),
      ),
    );
  }
}

typedef _Colors = ({
  Color background,
  Color border,
  Color text,
  Color badge,
  Color badgeText,
});

/// Cores de cada estado, tiradas de B10, B11 e B12.
const Map<AnswerState, _Colors> _colors = {
  AnswerState.idle: (
    background: DzColors.surface,
    border: DzColors.outlineVariant,
    text: DzColors.onSurface,
    badge: DzColors.surfaceContainerLow,
    badgeText: DzColors.primaryDark,
  ),
  AnswerState.selected: (
    background: DzColors.secondaryContainer,
    border: DzColors.primary,
    text: DzColors.onSurface,
    badge: DzColors.primary,
    badgeText: DzColors.onPrimary,
  ),
  AnswerState.correct: (
    background: DzColors.successContainer,
    border: DzColors.primary,
    text: DzColors.primaryDark,
    badge: DzColors.primary,
    badgeText: DzColors.onPrimary,
  ),
  AnswerState.wrong: (
    background: DzColors.errorContainer,
    border: DzColors.error,
    text: DzColors.error,
    badge: DzColors.error,
    badgeText: DzColors.onPrimary,
  ),
};
