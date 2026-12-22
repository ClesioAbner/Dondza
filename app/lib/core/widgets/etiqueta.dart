import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import 'icone.dart';

/// Etiqueta pequena com ícone (A05: «Sequência», «Liga», «Amigos»):
/// 30 dp de altura, branca, borda `outlineVariant`, texto 12/500.
class Etiqueta extends StatelessWidget {
  const Etiqueta({
    super.key,
    required this.label,
    required this.icon,
    this.background = Cores.surface,
    this.foreground = Cores.primaryDark,
    this.iconColor = Cores.primary,
    this.border = Cores.outlineVariant,
  });

  final String label;
  final Icones icon;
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
          Icone(icon, size: 14, color: iconColor, strokeWidth: 2.2),
          Text(
            label,
            style: Tipografia.bodySmall.copyWith(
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
