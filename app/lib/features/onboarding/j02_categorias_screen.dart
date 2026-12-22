import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/pages.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/catalog/category.dart';
import '../../core/catalog/category_repository.dart';
import '../../core/dondo.dart';
import '../../core/progress/progress_controller.dart';
import '../../core/widgets/widgets.dart';
import '../lesson/lesson_flow.dart';
import 'widgets/category_card.dart';

/// J02 · Categoria: o Dondo pergunta por onde começar e o convidado
/// escolhe um dos quatro temas. O botão começa a primeira lição.
class CategoriaScreen extends ConsumerWidget {
  const CategoriaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(categoryCatalogProvider).value;
    final selectedId = ref.watch(progressProvider.select((p) => p.categoryId));
    final selected = catalog?.byId(selectedId);

    return DzScreen(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Como no HTML, o conteúdo começa a 52 dp e a seta (a 10 dp do
          // topo) passa-lhe 2 dp por cima.
          SizedBox(
            height: 52,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 10,
                  top: 10,
                  child: DzIconButton(
                    icon: DzIcons.back,
                    semanticLabel: 'Voltar',
                    onPressed: () => context.popOrGo(AppRoutes.entrada),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DondoBubble.hint(
                  text:
                      'Por onde queres começar? '
                      'Podes mudar a qualquer momento.',
                  mascot: DondoPose.boa.inHint,
                ),
                const SizedBox(height: 18),
                if (catalog != null) ...[
                  _CategoryGrid(
                    categories: catalog.categories,
                    selectedId: selected!.id,
                    onSelect: ref
                        .read(progressProvider.notifier)
                        .selectCategory,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    catalog.comingSoon,
                    style: DzText.bodySmall.copyWith(
                      height: 1.45,
                      color: DzColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      action: DzButton(
        label: selected == null ? 'Começar' : 'Começar com ${selected.name}',
        onPressed: selected == null
            ? null
            : () => LessonFlow(context, ref).start(),
      ),
    );
  }
}

/// Grelha de 2 colunas com 12 dp entre cartões.
class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({
    required this.categories,
    required this.selectedId,
    required this.onSelect,
  });

  final List<Category> categories;
  final String selectedId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: DzSpacing.m,
      children: [
        for (var i = 0; i < categories.length; i += 2)
          Row(
            spacing: DzSpacing.m,
            children: [
              for (final category in categories.skip(i).take(2))
                Expanded(
                  child: CategoryCard(
                    category: category,
                    selected: category.id == selectedId,
                    onTap: () => onSelect(category.id),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
