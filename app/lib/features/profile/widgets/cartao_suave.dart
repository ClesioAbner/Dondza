import 'package:material_ui/material_ui.dart';

import '../../../app/aparencia.dart';

/// Cartão verde-claro (`surfaceContainerLow`) dos ecrãs de perfil:
/// raio 20 e 18 × 20 dp por dentro (E22, E25); o E29 usa raio 18.
class CartaoSuave extends StatelessWidget {
  const CartaoSuave({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
    this.radius = Raios.xl,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Cores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: child,
    );
  }
}
