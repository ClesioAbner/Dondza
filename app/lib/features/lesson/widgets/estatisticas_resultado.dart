import 'package:flutter/widgets.dart';

import '../../../app/aparencia.dart';
import '../../../core/widgets/componentes.dart';
import '../domain/sessao_licao.dart';

/// Os três cartões do B13: XP (a contar), precisão e tempo.
class EstatisticasResultado extends StatelessWidget {
  const EstatisticasResultado({super.key, required this.result});

  final ResultadoLicao result;

  @override
  Widget build(BuildContext context) {
    final time = formatDuration(result.duration);
    return Row(
      spacing: 10,
      children: [
        Expanded(
          child: BlocoEstatistica(
            label: 'XP TOTAL',
            icon: Icones.star,
            color: Cores.accent,
            iconStroke: 2.2,
            semanticValue: '${result.xp}',
            value: ContagemAnimada(result.xp),
          ),
        ),
        Expanded(
          child: BlocoEstatistica(
            label: 'PRECISÃO',
            icon: Icones.check,
            color: Cores.primary,
            iconStroke: 2.6,
            semanticValue: '${result.accuracy}%',
            value: Text('${result.accuracy}%'),
          ),
        ),
        Expanded(
          child: BlocoEstatistica(
            label: 'TEMPO',
            icon: Icones.clock,
            color: Cores.onSurface,
            semanticValue: time,
            value: Text(time),
          ),
        ),
      ],
    );
  }
}

/// `m:ss` (ex.: 1:24).
String formatDuration(Duration duration) {
  final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
  return '${duration.inMinutes}:$seconds';
}
