import 'package:flutter/widgets.dart';

import '../../../app/aparencia.dart';
import '../../../core/dondo.dart';
import '../../../core/widgets/componentes.dart';
import 'secao_amostra.dart';

/// Peças da lição: cabeçalho, Dondo com balão, opções e contadores.
class SecaoLicao extends StatelessWidget {
  const SecaoLicao({super.key});

  @override
  Widget build(BuildContext context) {
    void tap() {}
    return SecaoAmostra(
      title: 'LIÇÃO',
      children: [
        TopoLicao(
          progress: 0.4,
          lives: 4,
          onClose: tap,
          onHeartsTap: tap,
          animateLifeLoss: true,
        ),
        BalaoDondo.question(
          text: 'Que rio atravessa Tete e desagua no oceano Índico?',
          mascot: PoseDondo.pensa.inQuestion,
        ),
        BalaoDondo.hint(
          text: 'Por onde queres começar? Podes mudar a qualquer momento.',
          mascot: PoseDondo.boa.inHint,
        ),
        OpcaoResposta(letter: 'A', label: 'Zambeze', onTap: tap),
        OpcaoResposta(
          letter: 'B',
          label: 'Limpopo',
          state: EstadoResposta.selected,
          onTap: tap,
        ),
        const OpcaoResposta(
          letter: 'C',
          label: 'Save',
          state: EstadoResposta.correct,
        ),
        const OpcaoResposta(
          letter: 'D',
          label: 'Rovuma',
          state: EstadoResposta.wrong,
        ),
        Wrap(
          spacing: Espacos.l,
          children: [
            ContadorVidas(count: 5, onTap: tap),
            ContadorSequencia(days: 7, onTap: tap),
            const ContadorXp(xp: 1140),
          ],
        ),
        const Row(
          spacing: 10,
          children: [
            Expanded(
              child: BlocoEstatistica(
                label: 'XP TOTAL',
                icon: Icones.star,
                color: Cores.accent,
                iconStroke: 2.2,
                semanticValue: '40',
                value: ContagemAnimada(40),
              ),
            ),
            Expanded(
              child: BlocoEstatistica(
                label: 'PRECISÃO',
                icon: Icones.check,
                color: Cores.primary,
                iconStroke: 2.6,
                value: Text('80%'),
              ),
            ),
            Expanded(
              child: BlocoEstatistica(
                label: 'TEMPO',
                icon: Icones.clock,
                color: Cores.onSurface,
                value: Text('1:24'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
