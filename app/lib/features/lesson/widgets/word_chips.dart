import 'package:flutter/widgets.dart';

import '../../../app/theme.dart';
import '../../../core/motion.dart';
import '../../../core/widgets/widgets.dart';

/// O espaço da frase no B15: vazio, com a palavra escolhida, ou já
/// verificado (verde / vermelho, a tremer se errado).
class BlankChip extends StatelessWidget {
  const BlankChip({super.key, this.word, required this.state, this.onTap});

  /// `null` = espaço vazio.
  final String? word;
  final AnswerState state;

  /// Tocar tira a palavra (antes de verificar).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (background, border, text) = switch (state) {
      AnswerState.correct => (
        DzColors.successContainer,
        DzColors.primary,
        DzColors.primaryDark,
      ),
      AnswerState.wrong => (
        DzColors.errorContainer,
        DzColors.error,
        DzColors.error,
      ),
      _ when word == null => (
        DzColors.surface,
        DzColors.outlineVariant,
        DzColors.outlineVariant,
      ),
      _ => (DzColors.surface, DzColors.primary, DzColors.primary),
    };

    Widget chip = Dz3DBox(
      height: 40,
      width: word == null ? 96 : null,
      radius: 12,
      color: background,
      borderColor: border,
      baseColor: border.withValues(alpha: 0.33),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Center(
        widthFactor: 1,
        child: Text(
          word ?? '',
          style: DzText.title.copyWith(
            fontWeight: FontWeight.w500,
            height: 1.2,
            color: text,
          ),
        ),
      ),
    );
    if (state == AnswerState.wrong) chip = chip.dzAnimate(context).dzShake();

    return DzTappable(
      onTap: onTap,
      semanticLabel: word == null ? 'Espaço vazio' : 'Espaço: $word',
      child: chip,
    );
  }
}

/// As palavras para escolher. A que está no espaço fica apagada.
class WordChips extends StatelessWidget {
  const WordChips({
    super.key,
    required this.words,
    required this.used,
    required this.onTap,
  });

  final List<String> words;

  /// Índice da palavra que está no espaço.
  final int? used;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 10,
      children: [
        for (var i = 0; i < words.length; i++)
          _WordChip(
            word: words[i],
            used: used == i,
            onTap: onTap == null || used == i ? null : () => onTap!(i),
          ),
      ],
    );
  }
}

/// Palavra de 48 dp, 18/500, com base 3D. Usada: só o fundo cinzento.
class _WordChip extends StatelessWidget {
  const _WordChip({required this.word, required this.used, this.onTap});

  final String word;
  final bool used;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return DzTappable(
      onTap: onTap,
      semanticLabel: used ? '$word (usada)' : word,
      child: Dz3DBox(
        height: 48,
        radius: DzRadius.m,
        color: used ? DzColors.surfaceContainerHigh : DzColors.surface,
        borderColor: used ? null : DzColors.outlineVariant,
        baseColor: used ? null : DzColors.outlineVariant,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Center(
          widthFactor: 1,
          child: Text(
            word,
            style: DzText.question.copyWith(
              height: 1.2,
              color: used ? DzColors.surfaceContainerHigh : DzColors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
