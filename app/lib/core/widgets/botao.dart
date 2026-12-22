import 'package:flutter/widgets.dart';

import '../../app/aparencia.dart';
import 'caixa_3d.dart';
import 'tocavel.dart';

/// Variantes do [Botao] (HANDOFF §7).
enum TipoBotao {
  /// Verde, a ação principal.
  primary,

  /// Branco com borda `outline` de 1 dp (Google, Facebook).
  outlined,

  /// Branco com borda `outline` de 1 dp e texto verde (H43 «Cancelar»).
  secondary,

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
class Botao extends StatelessWidget {
  const Botao({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = TipoBotao.primary,
    this.leading,
  });

  final String label;

  /// `null` mostra o botão desativado.
  final VoidCallback? onPressed;
  final TipoBotao variant;

  /// Ícone antes do texto (ex.: logótipo do Google).
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final style = onPressed == null ? _disabled : _styles[variant]!;
    return Tocavel(
      onTap: onPressed,
      semanticLabel: label,
      child: Caixa3D(
        height: Tamanhos.button,
        radius: Tamanhos.button / 2,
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
              style: Tipografia.button.copyWith(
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
typedef _Estilo = ({
  Color background,
  Color foreground,
  Color? border,
  double borderWidth,
  Color? base,
  FontWeight weight,
});

const _disabled = (
  background: Cores.surfaceContainerHigh,
  foreground: Cores.outline,
  border: null,
  borderWidth: 0.0,
  base: null,
  weight: FontWeight.w500,
);

const Map<TipoBotao, _Estilo> _styles = {
  TipoBotao.primary: (
    background: Cores.primary,
    foreground: Cores.onPrimary,
    border: null,
    borderWidth: 0,
    base: null,
    weight: FontWeight.w500,
  ),
  TipoBotao.outlined: (
    background: Cores.surface,
    foreground: Cores.onSurface,
    border: Cores.outline,
    borderWidth: 1,
    base: null,
    weight: FontWeight.w500,
  ),
  TipoBotao.secondary: (
    background: Cores.surface,
    foreground: Cores.primary,
    border: Cores.outline,
    borderWidth: 1,
    base: null,
    weight: FontWeight.w500,
  ),
  TipoBotao.white: (
    background: Cores.surface,
    foreground: Cores.primaryDark,
    border: null,
    borderWidth: 0,
    base: null,
    weight: FontWeight.w600,
  ),
  TipoBotao.ghost: (
    background: Color(0x00000000),
    foreground: Cores.onPrimary,
    border: Color(0x66FFFFFF),
    borderWidth: 2,
    base: null,
    weight: FontWeight.w500,
  ),
  TipoBotao.danger: (
    background: Cores.error,
    foreground: Cores.onPrimary,
    border: null,
    borderWidth: 0,
    base: null,
    weight: FontWeight.w500,
  ),
  TipoBotao.accent: (
    background: Cores.accent,
    foreground: Cores.onPrimary,
    border: null,
    borderWidth: 0,
    base: Cores.accentDark,
    weight: FontWeight.w500,
  ),
};
