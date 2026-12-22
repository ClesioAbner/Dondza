import 'package:flutter/widgets.dart';

import '../../app/aparencia.dart';
import 'icone.dart';

/// Cartão de estatística do B13 (XP, precisão, tempo): cabeçalho de 28 dp
/// na cor do cartão e o valor 22/500 com um ícone de 20 dp.
class BlocoEstatistica extends StatelessWidget {
  const BlocoEstatistica({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.value,
    this.iconStroke = 2,
    this.semanticValue,
  });

  final String label;
  final Icones icon;
  final Color color;

  /// Normalmente um [Text] ou um número animado.
  final Widget value;
  final double iconStroke;

  /// Valor final para o leitor de ecrã (o [value] pode estar a animar).
  final String? semanticValue;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(Raios.l);
    return Semantics(
      label: '$label: ${semanticValue ?? ''}',
      excludeSemantics: semanticValue != null,
      child: Container(
        foregroundDecoration: BoxDecoration(
          borderRadius: shape,
          border: Border.all(color: color, width: 2),
        ),
        decoration: BoxDecoration(borderRadius: shape),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Container(
              height: 28,
              color: color,
              alignment: Alignment.center,
              child: Text(
                label,
                style: Tipografia.label.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.88,
                  color: Cores.onPrimary,
                ),
              ),
            ),
            SizedBox(
              height: 64,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 6,
                children: [
                  Icone(icon, size: 20, color: color, strokeWidth: iconStroke),
                  DefaultTextStyle(
                    style: Tipografia.title.copyWith(
                      fontWeight: FontWeight.w500,
                      color: color,
                    ),
                    child: value,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
