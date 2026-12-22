import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../app/tokens.dart';
import '../imagens.dart';
import '../nivel_trilha.dart';
import 'caixa_3d.dart';
import 'icone.dart';
import 'pulso_no.dart';
import 'tocavel.dart';

/// Estado de um nó da trilha.
enum EstadoNo { done, current, locked, trophy }

/// Nó da trilha (T01–T03). A forma muda com o nível:
/// Iniciante = círculo, Médio = quadrado arredondado, Difícil = losango.
/// O nó atual é maior, tem anel e pulsa.
class NoTrilha extends StatelessWidget {
  const NoTrilha({
    super.key,
    required this.level,
    required this.state,
    this.isCurrent = false,
    this.onTap,
    this.semanticLabel,
  });

  final NivelTrilha level;
  final EstadoNo state;

  /// O troféu também pode ser o nó atual (teste final do nível).
  final bool isCurrent;
  final VoidCallback? onTap;
  final String? semanticLabel;

  bool get _diamond => level == NivelTrilha.dificil;
  bool get _big => isCurrent || state == EstadoNo.current;

  /// Lado do nó, como nos HTML.
  double get size => switch ((_diamond, _big)) {
    (false, false) => 66,
    (false, true) => 84,
    (true, false) => 56,
    (true, true) => 72,
  };

  double get _radius => switch (level) {
    NivelTrilha.iniciante => size / 2,
    NivelTrilha.medio => 24,
    NivelTrilha.dificil => 16,
  };

  /// Espaço ocupado no ecrã (o losango rodado é mais largo).
  double get extent => _diamond ? size * math.sqrt2 : size;

  @override
  Widget build(BuildContext context) {
    final colors = _colorsFor(state, level);
    Widget node = Caixa3D(
      width: size,
      height: size,
      radius: _radius,
      color: colors.$1,
      baseColor: colors.$2,
      depth: 6,
      child: Center(child: _rotateBack(_content)),
    );

    if (_big) {
      final ringColor = _diamond
          ? Cores.accent.withValues(alpha: 0.2)
          : Cores.secondaryContainer;
      node = PulsoNo(
        radius: _radius,
        ringColor: ringColor,
        pulseColor: _diamond ? Cores.accent : Cores.primary,
        child: node,
      );
    }
    if (_diamond) node = Transform.rotate(angle: math.pi / 4, child: node);

    return SizedBox.square(
      dimension: extent,
      child: Center(
        child: Tocavel(onTap: onTap, semanticLabel: semanticLabel, child: node),
      ),
    );
  }

  /// Ícone ou imagem dentro do nó.
  Widget get _content {
    final iconSize = _diamond ? (_big ? 28.0 : 22.0) : (_big ? 35.0 : 27.0);
    final stroke = _diamond ? 2.6 : 2.8;
    return switch (state) {
      EstadoNo.trophy => Image.asset(
        Imagens.trophy,
        width: _diamond ? 39 : 46,
        height: _diamond ? 39 : 46,
      ),
      EstadoNo.locked => Icone(
        Icones.lock,
        size: iconSize,
        color: Cores.outline,
        strokeWidth: stroke,
      ),
      _ => Icone(
        state == EstadoNo.done ? Icones.check : Icones.star,
        size: iconSize,
        color: Cores.onPrimary,
        strokeWidth: stroke,
      ),
    };
  }

  /// No losango, o conteúdo roda ao contrário para ficar direito.
  Widget _rotateBack(Widget child) =>
      _diamond ? Transform.rotate(angle: -math.pi / 4, child: child) : child;
}

/// (fundo, base 3D) de cada estado.
(Color, Color) _colorsFor(EstadoNo state, NivelTrilha level) {
  final hard = level == NivelTrilha.dificil;
  return switch (state) {
    EstadoNo.done || EstadoNo.current =>
      hard
          ? (Cores.accent, Cores.accentDark)
          : (Cores.primary, Cores.primaryDark),
    EstadoNo.locked => (Cores.surfaceContainerHigh, Cores.outlineVariant),
    EstadoNo.trophy => (Cores.accentContainer, Cores.accentContainerHigh),
  };
}
