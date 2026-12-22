import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/catalog/repositorio_temas.dart';
import '../../core/progress/controlador_progresso.dart';
import '../../core/widgets/componentes.dart';
import 'domain/resumo_perfil.dart';
import 'widgets/com_resumo.dart';
import 'widgets/linha_tema.dart';

/// Período escolhido no E23 (começa em «Sempre», como no design).
final periodoProvider = NotifierProvider<_ControladorPeriodo, Periodo>(
  _ControladorPeriodo.new,
);

class _ControladorPeriodo extends Notifier<Periodo> {
  @override
  Periodo build() => Periodo.sempre;

  void choose(Periodo period) => state = period;
}

/// E23 · Estatísticas: quanto acerta em cada tema na semana, no mês ou
/// sempre, e um convite a jogar o tema mais fraco (J02).
class EcraEstatisticas extends ConsumerWidget {
  const EcraEstatisticas({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(periodoProvider);
    final catalog = ref.watch(catalogoTemasProvider).value;
    return ComResumo(
      builder: (context, _, data) {
        final stats = data.stats[period]!;
        final weakest = stats.where((s) => s.weak).firstOrNull;
        String name(String id) => catalog?.byId(id).name ?? id;
        return EcraFormulario(
          title: 'Estatísticas',
          onBack: () => context.popOrGo(Rotas.perfil),
          children: [
            const SizedBox(height: 16),
            Segmentos<Periodo>(
              options: {for (final p in Periodo.values) p: p.label},
              selected: period,
              onChanged: ref.read(periodoProvider.notifier).choose,
            ),
            const SizedBox(height: 8),
            for (final stat in stats)
              LinhaTema(stat: stat, name: name(stat.category)),
            if (weakest != null) ...[
              const SizedBox(height: 18),
              _PontoFraco(
                name: name(weakest.category),
                onPlay: () {
                  ref
                      .read(progressoProvider.notifier)
                      .selectCategory(weakest.category);
                  context.push(Rotas.categorias);
                },
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Cartão laranja claro: «Física é o teu ponto fraco» e o botão «Jogar».
class _PontoFraco extends StatelessWidget {
  const _PontoFraco({required this.name, required this.onPlay});

  final String name;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: Cores.accentContainer,
        borderRadius: BorderRadius.circular(Raios.xl),
        border: Border.all(color: Cores.accentContainerHigh),
      ),
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    '$name é o teu ponto fraco',
                    style: Tipografia.body.copyWith(
                      height: 1.2,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    'Uma partida por dia sobe a média depressa.',
                    style: Tipografia.bodySmall.copyWith(
                      height: 1.2,
                      color: Cores.onAccentContainer,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Tocavel(
            onTap: onPlay,
            semanticLabel: 'Jogar $name',
            child: SizedBox(
              height: Tamanhos.touchMin,
              child: Center(
                child: Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Cores.primary,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'Jogar',
                    style: Tipografia.body.copyWith(
                      fontSize: 14,
                      height: 1.2,
                      fontWeight: FontWeight.w500,
                      color: Cores.onPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
