import 'package:flutter/widgets.dart';

import '../../app/aparencia.dart';
import 'icone.dart';

/// Caixa de 36 dp com raio 11 e fundo `surfaceContainerLow`, à esquerda das
/// linhas de lista (E21, E24, E27, H38). Por omissão desenha um ícone de
/// 18 dp verde-escuro; [child] troca-o (ex.: o logótipo do Google).
class CaixaIcone extends StatelessWidget {
  const CaixaIcone({super.key, this.icon, this.child})
    : assert(icon != null || child != null, 'Falta o ícone.');

  final Icones? icon;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: Cores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(11),
      ),
      alignment: Alignment.center,
      child:
          child ??
          Icone(icon!, size: 18, color: Cores.primaryDark, strokeWidth: 1.9),
    );
  }
}
