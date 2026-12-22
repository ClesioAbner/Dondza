import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../app/tokens.dart';
import '../assets.dart';
import '../trail_level.dart';
import 'dz_3d_box.dart';
import 'dz_icon.dart';
import 'dz_tappable.dart';
import 'trail_node_pulse.dart';

/// Estado de um nó da trilha.
enum TrailNodeState { done, current, locked, trophy }

/// Nó da trilha (T01–T03). A forma muda com o nível:
/// Iniciante = círculo, Médio = quadrado arredondado, Difícil = losango.
/// O nó atual é maior, tem anel e pulsa.
class TrailNode extends StatelessWidget {
  const TrailNode({
    super.key,
    required this.level,
    required this.state,
    this.isCurrent = false,
    this.onTap,
    this.semanticLabel,
  });

  final TrailLevel level;
  final TrailNodeState state;

  /// O troféu também pode ser o nó atual (teste final do nível).
  final bool isCurrent;
  final VoidCallback? onTap;
  final String? semanticLabel;

  bool get _diamond => level == TrailLevel.dificil;
  bool get _big => isCurrent || state == TrailNodeState.current;

  /// Lado do nó, como nos HTML.
  double get size => switch ((_diamond, _big)) {
    (false, false) => 66,
    (false, true) => 84,
    (true, false) => 56,
    (true, true) => 72,
  };

  double get _radius => switch (level) {
    TrailLevel.iniciante => size / 2,
    TrailLevel.medio => 24,
    TrailLevel.dificil => 16,
  };

  /// Espaço ocupado no ecrã (o losango rodado é mais largo).
  double get extent => _diamond ? size * math.sqrt2 : size;

  @override
  Widget build(BuildContext context) {
    final colors = _colorsFor(state, level);
    Widget node = Dz3DBox(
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
          ? DzColors.accent.withValues(alpha: 0.2)
          : DzColors.secondaryContainer;
      node = TrailNodePulse(
        radius: _radius,
        ringColor: ringColor,
        pulseColor: _diamond ? DzColors.accent : DzColors.primary,
        child: node,
      );
    }
    if (_diamond) node = Transform.rotate(angle: math.pi / 4, child: node);

    return SizedBox.square(
      dimension: extent,
      child: Center(
        child: DzTappable(
          onTap: onTap,
          semanticLabel: semanticLabel,
          child: node,
        ),
      ),
    );
  }

  /// Ícone ou imagem dentro do nó.
  Widget get _content {
    final iconSize = _diamond ? (_big ? 28.0 : 22.0) : (_big ? 35.0 : 27.0);
    final stroke = _diamond ? 2.6 : 2.8;
    return switch (state) {
      TrailNodeState.trophy => Image.asset(
        DzImages.trophy,
        width: _diamond ? 39 : 46,
        height: _diamond ? 39 : 46,
      ),
      TrailNodeState.locked => DzIcon(
        DzIcons.lock,
        size: iconSize,
        color: DzColors.outline,
        strokeWidth: stroke,
      ),
      _ => DzIcon(
        state == TrailNodeState.done ? DzIcons.check : DzIcons.star,
        size: iconSize,
        color: DzColors.onPrimary,
        strokeWidth: stroke,
      ),
    };
  }

  /// No losango, o conteúdo roda ao contrário para ficar direito.
  Widget _rotateBack(Widget child) =>
      _diamond ? Transform.rotate(angle: -math.pi / 4, child: child) : child;
}

/// (fundo, base 3D) de cada estado.
(Color, Color) _colorsFor(TrailNodeState state, TrailLevel level) {
  final hard = level == TrailLevel.dificil;
  return switch (state) {
    TrailNodeState.done || TrailNodeState.current =>
      hard
          ? (DzColors.accent, DzColors.accentDark)
          : (DzColors.primary, DzColors.primaryDark),
    TrailNodeState.locked => (
      DzColors.surfaceContainerHigh,
      DzColors.outlineVariant,
    ),
    TrailNodeState.trophy => (
      DzColors.accentContainer,
      DzColors.accentContainerHigh,
    ),
  };
}
