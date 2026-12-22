import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import 'dz_icon.dart';

/// Etiqueta pequena com ícone (A03: «Sequência», «Liga», «Amigos»):
/// 30 dp de altura, branca, borda `outlineVariant`, texto 12/500.
class DzPill extends StatelessWidget {
  const DzPill({
    super.key,
    required this.label,
    required this.icon,
    this.background = DzColors.surface,
    this.foreground = DzColors.primaryDark,
    this.iconColor = DzColors.primary,
    this.border = DzColors.outlineVariant,
  });

  final String label;
  final DzIcons icon;
  final Color background;
  final Color foreground;
  final Color iconColor;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 11),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: border ?? background),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          DzIcon(icon, size: 14, color: iconColor, strokeWidth: 2.2),
          Text(
            label,
            style: DzText.bodySmall.copyWith(
              fontSize: 12,
              height: 1.2,
              fontWeight: FontWeight.w500,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}
