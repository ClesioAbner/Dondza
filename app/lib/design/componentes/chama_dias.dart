import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../cores_tema.dart';
import '../icones.dart';

/// A chama laranja com os dias seguidos (Home, Jogar): 36 de altura, cantos
/// de 18, fundo laranja-claro. O leitor de ecrã diz «7 dias seguidos».
class ChamaDias extends StatelessWidget {
  const ChamaDias(this.dias, {super.key});

  final int dias;

  /// O `aria-label` dos HTML: «7 dias seguidos» (ou «1 dia seguido»).
  static String rotuloDe(int dias) =>
      dias == 1 ? '1 dia seguido' : '$dias dias seguidos';

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: rotuloDe(dias),
      excludeSemantics: true,
      child: Container(
        height: 36,
        padding: const EdgeInsets.only(left: 10, right: 14),
        decoration: BoxDecoration(
          color: context.cores.laranjaFundo,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icone(Icones.chama, cor: Cor.laranja, tamanho: 20),
            const SizedBox(width: 4),
            Text(
              '$dias',
              style: context.letra.botao.copyWith(
                fontWeight: FontWeight.w800,
                color: context.cores.laranjaTexto,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
