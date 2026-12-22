import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/aparencia.dart';
import '../../../app/rotas.dart';
import '../../../core/catalog/repositorio_temas.dart';
import '../../../core/progress/controlador_progresso.dart';
import '../../../core/relogio.dart';
import '../../../core/widgets/componentes.dart';

/// Topo da trilha: o tema escolhido (abre o J02) e os contadores de
/// sequência, XP e vidas.
class TopoTrilha extends ConsumerWidget {
  const TopoTrilha({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressoProvider);
    final now = ref.watch(relogioProvider)();

    return Row(
      spacing: 10,
      children: [
        // O tema encolhe (com «…») se faltar espaço, ex.: letra grande.
        const Expanded(
          child: Align(alignment: Alignment.centerLeft, child: _ChipTema()),
        ),
        ContadorSequencia(
          days: progress.streak.current(now),
          onTap: () => context.push(Rotas.sequencia),
        ),
        ContadorXp(xp: progress.xp),
        ContadorVidas(
          count: progress.lives.count,
          onTap: () => context.push(Rotas.semVidas),
        ),
      ],
    );
  }
}

/// Pílula com o ícone e o nome do tema e a seta para baixo.
class _ChipTema extends ConsumerWidget {
  const _ChipTema();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = ref.watch(progressoProvider.select((p) => p.categoryId));
    final category = ref.watch(catalogoTemasProvider).value?.byId(id);
    if (category == null) return const SizedBox(height: 40);

    return Tocavel(
      onTap: () => context.push(Rotas.categorias),
      semanticLabel: 'Tema: ${category.name}. Mudar',
      child: Container(
        height: 40,
        padding: const EdgeInsets.only(left: 6, right: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Cores.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            Image.asset(
              category.icon,
              width: 28,
              height: 28,
              excludeFromSemantics: true,
            ),
            Flexible(
              child: Text(
                category.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Tipografia.body.copyWith(
                  fontSize: 14,
                  height: 1.2,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Icone(
              Icones.chevronDown,
              size: 16,
              color: Cores.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
