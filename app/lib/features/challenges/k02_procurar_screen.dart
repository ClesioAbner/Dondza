import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/account/controlador_conta.dart';
import '../../core/catalog/repositorio_temas.dart';
import '../../core/progress/controlador_progresso.dart';
import '../../core/widgets/componentes.dart';
import 'controlador_desafios.dart';
import 'data/repositorio_desafios.dart';
import 'fluxo_batalha.dart';
import 'widgets/radar_procura.dart';

/// K02 · À procura de adversário: o radar enquanto se procura; quando
/// aparece alguém, passa sozinho para o frente a frente (K03).
class EcraProcurar extends ConsumerStatefulWidget {
  const EcraProcurar({super.key});

  @override
  ConsumerState<EcraProcurar> createState() => _EstadoProcurar();
}

class _EstadoProcurar extends ConsumerState<EcraProcurar> {
  @override
  void initState() {
    super.initState();
    _search();
  }

  Future<void> _search() async {
    final id = await ref.read(repositorioDesafiosProvider).findOpponent();
    // Cancelou entretanto (saiu do ecrã).
    if (!mounted) return;
    await FluxoBatalha(context, ref).challenge(id, replace: true);
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(desafiosProvider).value;
    final grade = ref.watch(contaProvider.select((a) => a.profile?.grade));
    final categoryId = ref.watch(progressoProvider.select((p) => p.categoryId));
    final category = ref
        .watch(catalogoTemasProvider)
        .value
        ?.byId(categoryId)
        .name;
    return Ecra(
      action: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Botao(
            label: 'Cancelar',
            variant: TipoBotao.secondary,
            onPressed: () => context.go(Rotas.batalhas),
          ),
          SizedBox(
            height: 48,
            child: BotaoLigacao(
              label: 'Prefiro desafiar um amigo',
              onPressed: () => context.pushReplacement(Rotas.amigos),
              style: Tipografia.body.copyWith(
                fontWeight: FontWeight.w500,
                color: Cores.primary,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          TopoFormulario(onBack: () => context.popOrGo(Rotas.batalhas)),
          // O radar começa a 120 dp no HTML (112 aqui).
          const SizedBox(height: 58),
          RadarProcura(
            nearby: [
              if (data != null)
                for (final id in data.radar) data.person(id),
            ],
          ),
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                Semantics(
                  header: true,
                  liveRegion: true,
                  child: Text(
                    'À procura de adversário',
                    textAlign: TextAlign.center,
                    style: Tipografia.title.copyWith(
                      fontSize: 24,
                      letterSpacing: -0.24,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  [
                    [?grade, ?category].join(', '),
                    'Costuma levar 8 segundos.',
                  ].where((s) => s.isNotEmpty).join('. '),
                  textAlign: TextAlign.center,
                  style: Tipografia.body.copyWith(
                    height: 1.2,
                    color: Cores.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                if (data != null)
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      EtiquetaPlana('${data.rounds} perguntas'),
                      EtiquetaPlana('${data.secondsPerRound} s cada'),
                      const EtiquetaPlana('Por turnos'),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
