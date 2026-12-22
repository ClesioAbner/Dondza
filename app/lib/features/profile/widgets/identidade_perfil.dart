import 'package:material_ui/material_ui.dart';

import '../../../app/aparencia.dart';
import '../../../core/account/perfil.dart';
import '../../../core/imagens.dart';
import '../../../core/progress/nivel_xp.dart';
import '../../../core/widgets/componentes.dart';

/// E21: foto (72 dp, com o lápis para editar), nome, «@utilizador, classe»
/// e o selo da liga.
class IdentidadePerfil extends StatelessWidget {
  const IdentidadePerfil({
    super.key,
    required this.profile,
    required this.league,
    required this.onEdit,
  });

  final Perfil profile;
  final String league;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final handle = ['@${profile.handle}', ?profile.grade].join(', ');
    return Row(
      spacing: 16,
      children: [
        Avatar(
          size: 72,
          photo: switch (profile.photo) {
            final photo? => Imagens.photo(photo),
            null => null,
          },
          initials: profile.initials,
          badge: Icones.pencil,
          badgeLabel: 'Editar perfil',
          onBadge: onEdit,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                profile.name,
                style: Tipografia.title.copyWith(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 2),
              Text(
                handle,
                style: Tipografia.body.copyWith(
                  fontSize: 14,
                  height: 1.4,
                  color: Cores.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              Selo(league),
            ],
          ),
        ),
      ],
    );
  }
}

/// E21: «Nível 7 · 320 de 500 XP» e a barra de 6 dp.
class NivelPerfil extends StatelessWidget {
  const NivelPerfil({super.key, required this.xp});

  final int xp;

  @override
  Widget build(BuildContext context) {
    final level = NivelXp.of(xp);
    final small = Tipografia.bodySmall.copyWith(height: 1.2);
    return MergeSemantics(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Nível ${level.level}',
                style: small.copyWith(
                  fontWeight: FontWeight.w500,
                  color: Cores.primary,
                ),
              ),
              Text(
                '${level.xpInLevel} de ${NivelXp.porNivel} XP',
                style: small.copyWith(color: Cores.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 6),
          BarraProgresso(value: level.fraction, height: 6),
        ],
      ),
    );
  }
}
