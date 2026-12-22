import 'package:flutter/widgets.dart';

import '../../../app/aparencia.dart';
import '../../../core/relogio.dart';
import '../../../core/widgets/componentes.dart';

/// Os 7 dias da semana (segunda a domingo) no X01. Os dias jogados têm um
/// círculo laranja com visto; os outros ficam vazios.
class CartaoSemana extends StatelessWidget {
  const CartaoSemana({super.key, required this.today, required this.playedOn});

  final DateTime today;

  /// Se houve lição nesse dia.
  final bool Function(DateTime day) playedOn;

  static const _letters = ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'];
  static const _names = [
    'segunda',
    'terça',
    'quarta',
    'quinta',
    'sexta',
    'sábado',
    'domingo',
  ];

  @override
  Widget build(BuildContext context) {
    final monday = dayOf(today).subtract(Duration(days: today.weekday - 1));
    return Container(
      // 16 × 18 no HTML, menos a borda de 2 dp (lá é uma sombra inset).
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Raios.xl),
        border: Border.all(color: Cores.outlineVariant, width: 2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var i = 0; i < 7; i++)
            _Dia(
              letter: _letters[i],
              name: _names[i],
              played: playedOn(monday.add(Duration(days: i))),
            ),
        ],
      ),
    );
  }
}

/// Letra 12 e círculo de 36 dp.
class _Dia extends StatelessWidget {
  const _Dia({required this.letter, required this.name, required this.played});

  final String letter;
  final String name;
  final bool played;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        label: played ? '$name, jogado' : '$name, sem lição',
        excludeSemantics: true,
        child: Column(
          spacing: 6,
          children: [
            Text(
              letter,
              style: Tipografia.bodySmall.copyWith(
                fontSize: 12,
                height: 1.2,
                color: Cores.onSurfaceVariant,
              ),
            ),
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: played ? Cores.accent : Cores.surfaceContainer,
                shape: BoxShape.circle,
              ),
              child: played
                  ? const Icone(
                      Icones.check,
                      size: 18,
                      strokeWidth: 3,
                      color: Cores.onPrimary,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
