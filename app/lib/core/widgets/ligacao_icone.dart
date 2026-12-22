import 'package:flutter/widgets.dart';

import '../../app/aparencia.dart';
import 'icone.dart';
import 'tocavel.dart';

/// Ligação com ícone de 20 dp e texto 15/500 (E27 «Terminar sessão»,
/// «Apagar conta»; H43 «Descarregar os meus dados primeiro»).
class LigacaoIcone extends StatelessWidget {
  const LigacaoIcone({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color = Cores.primary,
    this.height = Tamanhos.touchMin,
  });

  final Icones icon;
  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onPressed,
      semanticLabel: label,
      child: SizedBox(
        height: height,
        child: Row(
          spacing: 10,
          children: [
            Icone(icon, size: 20, color: color),
            Text(
              label,
              style: Tipografia.body.copyWith(
                height: 1.2,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
