import 'package:material_ui/material_ui.dart';

import '../../../app/aparencia.dart';
import '../../../core/widgets/componentes.dart';

/// Uma linha do K05: foto de 32 dp, nome e um círculo de 28 dp por ronda,
/// verde com visto (acertou) ou vermelho-claro com cruz (errou). Uma ronda
/// saltada fica cinzenta, sem ícone.
class PontosRondas extends StatelessWidget {
  const PontosRondas({
    super.key,
    required this.avatar,
    required this.name,
    required this.answers,
  });

  final Widget avatar;
  final String name;
  final List<bool?> answers;

  @override
  Widget build(BuildContext context) {
    final right = answers.where((a) => a ?? false).length;
    return Semantics(
      label: '$name: $right certas em ${answers.length}',
      excludeSemantics: true,
      child: Row(
        spacing: 10,
        children: [
          avatar,
          // 44 dp, mas encolhe se as 7 rondas não couberem (como no HTML).
          Flexible(
            child: SizedBox(
              width: 44,
              child: Text(
                name,
                softWrap: false,
                overflow: TextOverflow.visible,
                style: Tipografia.bodySmall.copyWith(
                  height: 1.2,
                  color: Cores.onSurface,
                ),
              ),
            ),
          ),
          Row(
            spacing: 6,
            children: [for (final a in answers) _Ponto(answer: a)],
          ),
        ],
      ),
    );
  }
}

class _Ponto extends StatelessWidget {
  const _Ponto({required this.answer});

  final bool? answer;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: switch (answer) {
          true => Cores.primary,
          false => Cores.errorContainer,
          null => Cores.surfaceContainerHigh,
        },
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: switch (answer) {
        true => const Icone(
          Icones.check,
          size: 14,
          color: Cores.onPrimary,
          strokeWidth: 3,
        ),
        false => const Icone(
          Icones.close,
          size: 12,
          color: Cores.error,
          strokeWidth: 3,
        ),
        null => null,
      },
    );
  }
}
