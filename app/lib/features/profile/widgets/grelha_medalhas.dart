import 'package:material_ui/material_ui.dart';

import '../../../app/aparencia.dart';
import '../../../core/widgets/componentes.dart';
import '../domain/resumo_perfil.dart';

/// Grelha de 3 colunas (18 dp entre linhas, 10 entre colunas) com as
/// [medals] do E22.
class GrelhaMedalhas extends StatelessWidget {
  const GrelhaMedalhas({super.key, required this.medals});

  final List<Medalha> medals;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 18,
      children: [
        for (var i = 0; i < medals.length; i += 3)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              for (var j = i; j < i + 3; j++)
                Expanded(
                  child: j < medals.length
                      ? _Medalha(medals[j])
                      : const SizedBox.shrink(),
                ),
            ],
          ),
      ],
    );
  }
}

/// Círculo de 72 dp e o nome. Conquistada: laranja claro com o ícone;
/// por conquistar: só o contorno e um cadeado (não depende só da cor).
class _Medalha extends StatelessWidget {
  const _Medalha(this.medal);

  final Medalha medal;

  @override
  Widget build(BuildContext context) {
    final earned = medal.earned;
    return Semantics(
      label: '${medal.name}, ${earned ? 'conquistada' : 'por conquistar'}',
      excludeSemantics: true,
      child: Column(
        spacing: 8,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: earned ? Cores.accentContainer : null,
              shape: BoxShape.circle,
              border: earned
                  ? Border.all(color: Cores.accentContainerHigh)
                  : Border.all(color: Cores.divider, width: 2),
            ),
            alignment: Alignment.center,
            child: _icon(),
          ),
          Text(
            medal.name,
            textAlign: TextAlign.center,
            style: Tipografia.bodySmall.copyWith(
              height: 1.2,
              fontWeight: FontWeight.w500,
              color: earned ? Cores.onSurface : Cores.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _icon() {
    if (!medal.earned) {
      return const Icone(Icones.lock, color: Cores.onSurfaceVariant);
    }
    if (medal.icon == 'logo') {
      return const LogoDondza(
        size: 40,
        background: null,
        letterColor: Cores.accent,
        barColor: Cores.accent,
      );
    }
    return Icone(
      Icones.values.byName(medal.icon),
      size: 28,
      color: Cores.accent,
    );
  }
}
