import 'package:flutter/widgets.dart';

import '../../app/aparencia.dart';
import 'icone.dart';
import 'tocavel.dart';

/// Topo das abas (E21 «Perfil», R01 «Liga»): título 32/600 e um botão
/// redondo de 44 dp, branco com borda `divider`, à direita.
class TituloAba extends StatelessWidget {
  const TituloAba({
    super.key,
    required this.title,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
  });

  final String title;
  final Icones icon;

  /// O `aria-label` do botão (ex.: «Definições»).
  final String semanticLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: Tamanhos.touchMin,
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: Tipografia.headline.copyWith(
                  fontSize: 32,
                  height: 1,
                  letterSpacing: -0.64,
                ),
              ),
            ),
          ),
          Tocavel(
            onTap: onPressed,
            semanticLabel: semanticLabel,
            child: Container(
              width: Tamanhos.touchMin,
              height: Tamanhos.touchMin,
              decoration: BoxDecoration(
                color: Cores.surface,
                shape: BoxShape.circle,
                border: Border.all(color: Cores.divider, width: 1.5),
              ),
              alignment: Alignment.center,
              child: Icone(icon, size: 22, color: Cores.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}
