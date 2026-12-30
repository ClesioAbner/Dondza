import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../cores_tema.dart';
import '../icones.dart';

/// O aviso vermelho por baixo do campo, com o círculo «!»: o erro nunca
/// fica só na cor do contorno.
class AvisoErro extends StatelessWidget {
  const AvisoErro(this.texto, {super.key});

  final String texto;

  /// Sem rede, em qualquer passo: o que foi escrito fica.
  static const semInternet = 'Sem internet. Tenta outra vez.';

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 1),
              child: Icone(Icones.aviso, cor: Cor.perigo, tamanho: 20),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                texto,
                style: context.letra.corpo.copyWith(
                  fontSize: 16,
                  height: 1.3,
                  color: Cor.perigo,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
