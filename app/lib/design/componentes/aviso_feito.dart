import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../cores_tema.dart';
import '../icones.dart';

/// O aviso escuro de uma coisa feita («Treino guardado: +20 XP», JogarOk):
/// 52 de altura, cantos de 16, o visto verde-claro e o texto branco ao
/// centro. O leitor de ecrã lê-o logo (`role="status"`).
///
/// Sem [visto], é o aviso de uma coisa que ainda não se pode fazer
/// («Ainda não. Passa primeiro o passo 3.», no caminho).
class AvisoFeito extends StatelessWidget {
  const AvisoFeito(this.texto, {super.key, this.visto = true});

  final String texto;
  final bool visto;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        // Altura mínima: com a letra grande do sistema o texto cresce.
        constraints: BoxConstraints(minHeight: visto ? 52 : 42),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: // No escuro, o verde da noite: a cor do texto seria clara.
          context.escuro
              ? CorExtra.verdeNoite
              : context.cores.texto,
          borderRadius: BorderRadius.circular(visto ? 16 : 12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (visto) ...const [
              Icone(
                Icones.certo,
                cor: CorExtra.certoNoite,
                tamanho: 20,
                espessura: 3,
              ),
              SizedBox(width: 10),
            ],
            Flexible(
              child: Text(
                texto,
                textAlign: TextAlign.center,
                style: context.letra.botao.copyWith(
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
