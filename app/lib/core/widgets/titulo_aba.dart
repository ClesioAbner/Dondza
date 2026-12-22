import 'package:flutter/widgets.dart';

import '../../app/aparencia.dart';
import 'botao_redondo.dart';
import 'icone.dart';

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
          BotaoRedondo(
            icon: icon,
            semanticLabel: semanticLabel,
            onPressed: onPressed,
          ),
        ],
      ),
    );
  }
}
