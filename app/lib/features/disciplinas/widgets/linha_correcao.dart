import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import '../domain/ronda.dart';

/// O `<p role="status">` por cima do botão: vazio até verificar; depois
/// diz se acertou ou qual era a certa. O leitor de ecrã anuncia-o.
class LinhaCorrecao extends StatelessWidget {
  const LinhaCorrecao({super.key, required this.ronda});

  final Ronda ronda;

  @override
  Widget build(BuildContext context) {
    final correcao = ronda.correcao;
    final certa = correcao?.certa ?? false;
    final texto = switch (correcao) {
      null => '',
      _ when certa => 'Certo!',
      _ => 'A certa é: ${ronda.atual.opcoes[correcao.indiceCerto]}',
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 20),
        margin: const EdgeInsets.only(bottom: 10),
        child: Text(
          texto,
          style: Letra.seccao.copyWith(
            fontSize: 14,
            color: certa ? Cor.verde : CorExtra.laranjaTexto,
          ),
        ),
      ),
    );
  }
}
