import 'package:flutter/widgets.dart';

import '../../app/aparencia.dart';
import 'icone.dart';
import 'tocavel.dart';

/// Variantes do [BotaoPequeno].
enum TipoBotaoPequeno {
  /// Verde (K01 «Jogar»).
  primary,

  /// Verde-claro `secondaryContainer` (K07 «Desafiar»).
  tonal,

  /// Só texto verde, com ícone (K01 «Revanche»).
  text,
}

/// Botão de 36 dp ao fundo das linhas de lista, texto 14/500. O alvo de
/// toque tem 44 dp de altura.
class BotaoPequeno extends StatelessWidget {
  const BotaoPequeno({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = TipoBotaoPequeno.primary,
    this.icon,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final TipoBotaoPequeno variant;

  /// Ícone de 16 dp antes do texto.
  final Icones? icon;

  /// Por omissão o [label] (ex.: «Jogar contra o Beto» é mais claro).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (variant) {
      TipoBotaoPequeno.primary => (Cores.primary, Cores.onPrimary),
      TipoBotaoPequeno.tonal => (
        Cores.secondaryContainer,
        Cores.onSecondaryContainer,
      ),
      TipoBotaoPequeno.text => (null, Cores.primary),
    };
    return Tocavel(
      onTap: onPressed,
      semanticLabel: semanticLabel ?? label,
      child: SizedBox(
        height: Tamanhos.touchMin,
        child: Center(
          child: Container(
            height: 36,
            padding: EdgeInsets.symmetric(
              horizontal: background == null ? 0 : 16,
            ),
            decoration: background == null
                ? null
                : BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(18),
                  ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                if (icon case final icon?)
                  Icone(icon, size: 16, color: foreground),
                Text(
                  label,
                  style: Tipografia.button.copyWith(
                    fontSize: 14,
                    height: 1.2,
                    letterSpacing: 0,
                    color: foreground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
