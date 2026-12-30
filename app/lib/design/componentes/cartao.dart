import 'package:flutter/widgets.dart';

import '../cores_tema.dart';
import '../medidas.dart';
import 'tocavel.dart';

/// Cartão branco do design novo: cantos de 20 e sombra suave.
class Cartao extends StatelessWidget {
  const Cartao({
    super.key,
    required this.child,
    this.onTap,
    this.rotulo,
    this.altura,
    this.padding = EdgeInsets.zero,
    this.sombra = Sombra.cartao,
  });

  final Widget child;

  /// Com ele o cartão inteiro é um botão.
  final VoidCallback? onTap;

  /// Texto para o leitor de ecrã, quando o cartão é um botão.
  final String? rotulo;

  final double? altura;
  final EdgeInsetsGeometry padding;

  /// A sombra da Home, ou [Sombra.suave] nos cartões do Perfil.
  final List<BoxShadow> sombra;

  @override
  Widget build(BuildContext context) {
    final cartao = Container(
      height: altura,
      padding: padding,
      decoration: BoxDecoration(
        color: context.cores.cartao,
        borderRadius: BorderRadius.circular(Raio.cartao),
        boxShadow: sombra,
      ),
      child: child,
    );
    if (onTap == null) return cartao;
    return Tocavel(onTap: onTap, rotulo: rotulo, child: cartao);
  }
}
