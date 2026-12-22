import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/catalog/repositorio_temas.dart';
import '../../core/catalog/tema.dart';
import '../../core/dondo.dart';
import '../../core/progress/controlador_progresso.dart';
import '../../core/widgets/componentes.dart';
import '../lesson/fluxo_licao.dart';
import 'widgets/cartao_tema.dart';

/// J02 · Mudar de tema: abre-se a partir da trilha (o tema no topo) ou
/// das estatísticas. O botão começa uma lição do tema escolhido.
class EcraCategorias extends ConsumerWidget {
  const EcraCategorias({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogoTemasProvider).value;
    final selectedId = ref.watch(progressoProvider.select((p) => p.categoryId));
    // Um tema sem lições no banco (ex.: «Cultura geral») não marca nenhuma
    // disciplina: o botão espera pela escolha.
    final selected = catalog?.disciplineFor(selectedId);

    return Ecra(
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
                  child: BotaoIcone(
                    icon: Icones.back,
                    semanticLabel: 'Voltar',
                    onPressed: () => context.popOrGo(Rotas.trilha),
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
                BalaoDondo.hint(
                  text:
                      'Por onde queres começar? '
                      'Podes mudar a qualquer momento.',
                  mascot: PoseDondo.boa.inHint,
                ),
                const SizedBox(height: 18),
                if (catalog == null) const _GrelhaEsqueleto(),
                if (catalog != null) ...[
                  _GrelhaTemas(
                    categories: catalog.disciplines,
                    selectedId: selected?.id,
                    onSelect: ref
                        .read(progressoProvider.notifier)
                        .selectCategory,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    catalog.comingSoon,
                    style: Tipografia.bodySmall.copyWith(
                      height: 1.45,
                      color: Cores.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      action: Botao(
        label: selected == null ? 'Começar' : 'Começar com ${selected.name}',
        onPressed: selected == null
            ? null
            : () => FluxoLicao(context, ref).start(),
      ),
    );
  }
}

/// Grelha de 2 colunas com 12 dp entre cartões.
class _GrelhaTemas extends StatelessWidget {
  const _GrelhaTemas({
    required this.categories,
    required this.selectedId,
    required this.onSelect,
  });

  final List<Tema> categories;
  final String? selectedId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: Espacos.m,
      children: [
        for (var i = 0; i < categories.length; i += 2)
          Row(
            spacing: Espacos.m,
            children: [
              for (final category in categories.skip(i).take(2))
                Expanded(
                  child: CartaoTema(
                    category: category,
                    selected: category.id == selectedId,
                    onTap: () => onSelect(category.id),
                  ),
                ),
              // Numa linha só com um cartão, ele fica com meia largura.
              if (i + 1 == categories.length) const Spacer(),
            ],
          ),
      ],
    );
  }
}

/// A grelha 2 × 2 enquanto os temas carregam.
class _GrelhaEsqueleto extends StatelessWidget {
  const _GrelhaEsqueleto();

  @override
  Widget build(BuildContext context) {
    const tile = Expanded(child: BlocoEsqueleto(height: 156, radius: Raios.xl));
    return const Esqueleto(
      child: Column(
        spacing: Espacos.m,
        children: [
          Row(spacing: Espacos.m, children: [tile, tile]),
          Row(spacing: Espacos.m, children: [tile, tile]),
        ],
      ),
    );
  }
}
