import 'package:flutter/widgets.dart';

import '../../../design/design.dart';

/// O `<p role="status">` por cima do botão: vazio até verificar; depois
/// diz se acertou ou qual era a certa. O leitor de ecrã anuncia-o.
class LinhaCorrecao extends StatelessWidget {
  const LinhaCorrecao({super.key, required this.texto, required this.certa});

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
          style: context.letra.seccao.copyWith(
            fontSize: 14,
            color: certa ? context.cores.verde : context.cores.laranjaTexto,
          ),
        ),
      ),
    );
  }
}
