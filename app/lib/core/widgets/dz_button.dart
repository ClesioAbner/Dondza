import 'package:flutter/widgets.dart';

import '../../app/theme.dart';
import 'dz_3d_box.dart';
import 'dz_tappable.dart';

/// Variantes do [DzButton] (HANDOFF §7).
enum DzButtonVariant {
  /// Verde, a ação principal.
  primary,

  /// Branco com borda `outline` de 1 dp (Google, Facebook).
  outlined,

  /// Branco com texto verde-escuro, para fundos escuros (A06).
  white,

  /// Transparente com borda branca a 40 %, para fundos escuros (A06).
  ghost,

  /// Vermelho (continuar depois de errar).
  danger,

  /// Laranja com base 3D, só no nível Difícil (X02).
  accent,
}

/// Botão em pílula de 56 dp, texto 16/500.
class DzButton extends StatelessWidget {
  const DzButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = DzButtonVariant.primary,
    this.leading,
  });

  final String label;

  /// `null` mostra o botão desativado.
  final VoidCallback? onPressed;
  final DzButtonVariant variant;

  /// Ícone antes do texto (ex.: logótipo do Google).
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final style = onPressed == null ? _disabled : _styles[variant]!;
    return DzTappable(
      onTap: onPressed,
      semanticLabel: label,
      child: Dz3DBox(
        height: DzSizes.button,
        radius: DzSizes.button / 2,
        color: style.background,
        borderColor: style.border,
        borderWidth: style.borderWidth,
        baseColor: style.base,
        depth: 5,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 12,
          children: [
            ?leading,
            Text(
              label,
              style: DzText.button.copyWith(
                color: style.foreground,
                fontWeight: style.weight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cores de uma variante.
typedef _Style = ({
  Color background,
  Color foreground,
  Color? border,
  double borderWidth,
  Color? base,
  FontWeight weight,
});

const _disabled = (
  background: DzColors.surfaceContainerHigh,
  foreground: DzColors.outline,
  border: null,
  borderWidth: 0.0,
  base: null,
  weight: FontWeight.w500,
);

const Map<DzButtonVariant, _Style> _styles = {
  DzButtonVariant.primary: (
    background: DzColors.primary,
    foreground: DzColors.onPrimary,
    border: null,
    borderWidth: 0,
    base: null,
    weight: FontWeight.w500,
  ),
  DzButtonVariant.outlined: (
    background: DzColors.surface,
    foreground: DzColors.onSurface,
    border: DzColors.outline,
    borderWidth: 1,
    base: null,
    weight: FontWeight.w500,
  ),
  DzButtonVariant.white: (
    background: DzColors.surface,
    foreground: DzColors.primaryDark,
    border: null,
    borderWidth: 0,
    base: null,
    weight: FontWeight.w600,
  ),
  DzButtonVariant.ghost: (
    background: Color(0x00000000),
    foreground: DzColors.onPrimary,
    border: Color(0x66FFFFFF),
    borderWidth: 2,
    base: null,
    weight: FontWeight.w500,
  ),
  DzButtonVariant.danger: (
    background: DzColors.error,
    foreground: DzColors.onPrimary,
    border: null,
    borderWidth: 0,
    base: null,
    weight: FontWeight.w500,
  ),
  DzButtonVariant.accent: (
    background: DzColors.accent,
    foreground: DzColors.onPrimary,
    border: null,
    borderWidth: 0,
    base: DzColors.accentDark,
    weight: FontWeight.w500,
  ),
};
