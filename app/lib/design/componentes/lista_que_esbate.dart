import 'package:flutter/widgets.dart';

/// Uma lista que faz scroll por baixo de um botão: os últimos 26 px
/// esbatem-se, para se perceber que há mais por baixo. Quando tudo cabe,
/// esses 26 px são a margem vazia do fim da lista e não se nota nada.
class ListaQueEsbate extends StatelessWidget {
  const ListaQueEsbate({super.key, required this.child});

  final Widget child;

  static const esbatido = 26.0;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (limites) {
        final fim = limites.height <= 0
            ? 1.0
            : 1 - (esbatido / limites.height).clamp(0.0, 1.0);
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [
            Color(0xFF000000),
            Color(0xFF000000),
            Color(0x00000000),
          ],
          stops: [0, fim, 1],
        ).createShader(limites);
      },
      child: child,
    );
  }
}
