import 'package:flutter/widgets.dart';

import '../../../app/aparencia.dart';
import '../../../core/movimento.dart';
import '../../../core/widgets/componentes.dart';

/// O espaço da frase no B15: vazio, com a palavra escolhida, ou já
/// verificado (verde / vermelho, a tremer se errado).
class Lacuna extends StatelessWidget {
  const Lacuna({super.key, this.word, required this.state, this.onTap});

  /// `null` = espaço vazio.
  final String? word;
  final EstadoResposta state;

  /// Tocar tira a palavra (antes de verificar).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (background, border, text) = switch (state) {
      EstadoResposta.correct => (
        Cores.successContainer,
        Cores.primary,
        Cores.primaryDark,
      ),
      EstadoResposta.wrong => (Cores.errorContainer, Cores.error, Cores.error),
      _ when word == null => (
        Cores.surface,
        Cores.outlineVariant,
        Cores.outlineVariant,
      ),
      _ => (Cores.surface, Cores.primary, Cores.primary),
    };

    Widget chip = Caixa3D(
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
          style: Tipografia.title.copyWith(
            fontWeight: FontWeight.w500,
            height: 1.2,
            color: text,
          ),
        ),
      ),
    );
    if (state == EstadoResposta.wrong) chip = chip.dzAnimate(context).dzShake();

    return Tocavel(
      onTap: onTap,
      semanticLabel: word == null ? 'Espaço vazio' : 'Espaço: $word',
      child: chip,
    );
  }
}

/// As palavras para escolher. A que está no espaço fica apagada.
class FichasPalavras extends StatelessWidget {
  const FichasPalavras({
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
          _Ficha(
            word: words[i],
            used: used == i,
            onTap: onTap == null || used == i ? null : () => onTap!(i),
          ),
      ],
    );
  }
}

/// Palavra de 48 dp, 18/500, com base 3D. Usada: só o fundo cinzento.
class _Ficha extends StatelessWidget {
  const _Ficha({required this.word, required this.used, this.onTap});

  final String word;
  final bool used;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      semanticLabel: used ? '$word (usada)' : word,
      child: Caixa3D(
        height: 48,
        radius: Raios.m,
        color: used ? Cores.surfaceContainerHigh : Cores.surface,
        borderColor: used ? null : Cores.outlineVariant,
        baseColor: used ? null : Cores.outlineVariant,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Center(
          widthFactor: 1,
          child: Text(
            word,
            style: Tipografia.question.copyWith(
              height: 1.2,
              color: used ? Cores.surfaceContainerHigh : Cores.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
