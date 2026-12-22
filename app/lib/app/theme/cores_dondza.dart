/// Cores da Dondza que não cabem no `ColorScheme` do Material.
///
/// O laranja não é cor do tema (HANDOFF, secção 5): vive aqui, junto com o
/// sucesso e o verde-escuro das bases 3D.
library;

import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

@immutable
class CoresDondza extends ThemeExtension<CoresDondza> {
  const CoresDondza({
    required this.primaryDark,
    required this.accent,
    required this.accentContainer,
    required this.onAccentContainer,
    required this.success,
    required this.successContainer,
  });

  /// A app só tem tema claro.
  static const light = CoresDondza(
    primaryDark: Cores.primaryDark,
    accent: Cores.accent,
    accentContainer: Cores.accentContainer,
    onAccentContainer: Cores.onAccentContainer,
    success: Cores.success,
    successContainer: Cores.successContainer,
  );

  final Color primaryDark;
  final Color accent;
  final Color accentContainer;
  final Color onAccentContainer;
  final Color success;
  final Color successContainer;

  @override
  CoresDondza copyWith({
    Color? primaryDark,
    Color? accent,
    Color? accentContainer,
    Color? onAccentContainer,
    Color? success,
    Color? successContainer,
  }) {
    return CoresDondza(
      primaryDark: primaryDark ?? this.primaryDark,
      accent: accent ?? this.accent,
      accentContainer: accentContainer ?? this.accentContainer,
      onAccentContainer: onAccentContainer ?? this.onAccentContainer,
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
    );
  }

  @override
  CoresDondza lerp(CoresDondza? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return CoresDondza(
      primaryDark: mix(primaryDark, other.primaryDark),
      accent: mix(accent, other.accent),
      accentContainer: mix(accentContainer, other.accentContainer),
      onAccentContainer: mix(onAccentContainer, other.onAccentContainer),
      success: mix(success, other.success),
      successContainer: mix(successContainer, other.successContainer),
    );
  }
}

/// `context.dzColors` em qualquer widget.
extension CoresDondzaContexto on BuildContext {
  CoresDondza get dzColors =>
      Theme.of(this).extension<CoresDondza>() ?? CoresDondza.light;
}
