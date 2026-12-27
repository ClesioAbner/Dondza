import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import '../domain/ronda.dart';

/// O `<p role="status">` por cima do botão: vazio até verificar; depois
/// diz se acertou ou qual era a certa. O leitor de ecrã anuncia-o.
class LinhaCorrecao extends StatelessWidget {
  const LinhaCorrecao({super.key, required this.texto, required this.certa});

  /// A linha de uma ronda do quiz.
  LinhaCorrecao.daRonda(Ronda ronda, {Key? key})
    : this.de(
        opcoes: ronda.atual.opcoes,
        indiceCerto: ronda.correcao?.indiceCerto,
        certa: ronda.correcao?.certa ?? false,
        key: key,
      );

  /// Antes de verificar ([indiceCerto] `null`), vazia; depois, «Certo!» ou
  /// «A certa é: …».
  LinhaCorrecao.de({
    required List<String> opcoes,
    required int? indiceCerto,
    required this.certa,
    super.key,
  }) : texto = switch (indiceCerto) {
         null => '',
         _ when certa => 'Certo!',
         final i => 'A certa é: ${opcoes[i]}',
       };

  final String texto;
  final bool certa;

  @override
  Widget build(BuildContext context) {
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
