import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../icones.dart';
import '../letra.dart';

/// O aviso escuro de uma coisa feita («Treino guardado · +20 XP», JogarOk):
/// 52 de altura, cantos de 16, o visto verde-claro e o texto branco ao
/// centro. O leitor de ecrã lê-o logo (`role="status"`).
class AvisoFeito extends StatelessWidget {
  const AvisoFeito(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        // Altura mínima: com a letra grande do sistema o texto cresce.
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Cor.texto,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icone(
              Icones.certo,
              cor: CorExtra.certoNoite,
              tamanho: 20,
              espessura: 3,
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                texto,
                textAlign: TextAlign.center,
                style: Letra.botao.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: CorExtra.branco,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
