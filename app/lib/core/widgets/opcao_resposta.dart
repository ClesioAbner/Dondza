import 'package:flutter/widgets.dart';

import '../../app/aparencia.dart';
import '../movimento.dart';
import 'caixa_3d.dart';
import 'icone.dart';
import 'tocavel.dart';

/// Estado de uma resposta.
enum EstadoResposta { idle, selected, correct, wrong }

/// Opção de escolha múltipla (B10–B12): 58 dp, raio 16, borda 2 dp,
/// base 3D e a letra num círculo de 30 dp.
///
/// Certa e errada levam sempre um ícone (visto / x): o estado nunca depende
/// só da cor. A certa mostra um anel a expandir; a errada treme.
class OpcaoResposta extends StatelessWidget {
  const OpcaoResposta({
    super.key,
    required this.letter,
    required this.label,
    this.state = EstadoResposta.idle,
    this.onTap,
    this.animate = true,
  });

  final String letter;
  final String label;
  final EstadoResposta state;

  /// `null` depois de verificada a resposta.
  final VoidCallback? onTap;

  /// Anima o estado certo/errado. Falso na certa revelada depois de um erro.
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final c = _colors[state]!;
    Widget option = Caixa3D(
      height: Tamanhos.answerOption,
      radius: Raios.l,
      color: c.background,
      borderColor: c.border,
      baseColor: c.border.withValues(alpha: 0.2),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        spacing: 14,
        children: [
          _EmblemaLetra(letter, background: c.badge, foreground: c.badgeText),
          Expanded(
            child: Text(
              label,
              style: Tipografia.bodyLarge.copyWith(fontSize: 17, color: c.text),
            ),
          ),
          if (_stateIcon case final icon?)
            Icone(icon, size: 20, color: c.border, strokeWidth: 2.6),
        ],
      ),
    );

    option = switch (state) {
      _ when !animate => option,
      EstadoResposta.correct =>
        option
            .dzAnimate(context)
            .dzOkRing(radius: Raios.l, color: Cores.primary),
      EstadoResposta.wrong => option.dzAnimate(context).dzShake(),
      _ => option,
    };

    return Tocavel(
      onTap: onTap,
      selected: state == EstadoResposta.selected,
      semanticLabel: 'Opção $letter: $label${_semanticSuffix ?? ''}',
      child: option,
    );
  }

  Icones? get _stateIcon => switch (state) {
    EstadoResposta.correct => Icones.check,
    EstadoResposta.wrong => Icones.close,
    _ => null,
  };

  String? get _semanticSuffix => switch (state) {
    EstadoResposta.correct => ', certa',
    EstadoResposta.wrong => ', errada',
    _ => null,
  };
}

/// Círculo de 30 dp com a letra da opção.
class _EmblemaLetra extends StatelessWidget {
  const _EmblemaLetra(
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
        style: Tipografia.bodySmall.copyWith(
          fontWeight: FontWeight.w500,
          color: foreground,
        ),
      ),
    );
  }
}

typedef _CoresOpcao = ({
  Color background,
  Color border,
  Color text,
  Color badge,
  Color badgeText,
});

/// Cores de cada estado, tiradas de B10, B11 e B12.
const Map<EstadoResposta, _CoresOpcao> _colors = {
  EstadoResposta.idle: (
    background: Cores.surface,
    border: Cores.outlineVariant,
    text: Cores.onSurface,
    badge: Cores.surfaceContainerLow,
    badgeText: Cores.primaryDark,
  ),
  EstadoResposta.selected: (
    background: Cores.secondaryContainer,
    border: Cores.primary,
    text: Cores.onSurface,
    badge: Cores.primary,
    badgeText: Cores.onPrimary,
  ),
  EstadoResposta.correct: (
    background: Cores.successContainer,
    border: Cores.primary,
    text: Cores.primaryDark,
    badge: Cores.primary,
    badgeText: Cores.onPrimary,
  ),
  EstadoResposta.wrong: (
    background: Cores.errorContainer,
    border: Cores.error,
    text: Cores.error,
    badge: Cores.error,
    badgeText: Cores.onPrimary,
  ),
};
