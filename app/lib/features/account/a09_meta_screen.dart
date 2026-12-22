import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/account/controlador_conta.dart';
import '../../core/account/meta_diaria.dart';
import '../../core/dondo.dart';
import '../../core/widgets/componentes.dart';
import 'a04_nome_screen.dart';
import 'rascunho_conta.dart';

/// A09 · Conta nova, último passo: a meta diária. «Continuar» cria a
/// conta e abre o H38.
class EcraMetaDiaria extends ConsumerWidget {
  const EcraMetaDiaria({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goal = ref.watch(rascunhoContaProvider.select((d) => d.goal));
    void create() {
      final draft = ref.read(rascunhoContaProvider);
      ref.read(contaProvider.notifier).create(draft.toProfile());
      ref.read(rascunhoContaProvider.notifier).reset();
      context.go(Rotas.perfilCriado);
    }

    return EcraFormulario(
      step: EcraNome.steps,
      steps: EcraNome.steps,
      title: null,
      lead: const _Pergunta(),
      onBack: () => context.popOrGo(Rotas.entrar),
      actionLabel: 'Continuar',
      onAction: create,
      children: [
        const SizedBox(height: 8),
        for (final option in MetaDiaria.values) ...[
          CartaoEscolha(
            selected: option == goal,
            semanticLabel: '${option.label} por dia, ${option.title}',
            onTap: () =>
                ref.read(rascunhoContaProvider.notifier).setGoal(option),
            child: _TextosMeta(goal: option),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 2),
        Text(
          'Podes mudar a meta nas Definições.',
          style: Tipografia.bodySmall.copyWith(color: Cores.onSurfaceVariant),
        ),
      ],
    );
  }
}

/// O Dondo a pensar com a pergunta num balão.
class _Pergunta extends StatelessWidget {
  const _Pergunta();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 6,
        children: [
          const Dondo(PoseDondo.pensa, size: 96),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 20),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Raios.l),
                border: Border.all(color: Cores.outlineVariant, width: 2),
              ),
              child: Semantics(
                header: true,
                child: Text(
                  'Quanto tempo queres jogar por dia?',
                  style: Tipografia.bodyLarge.copyWith(height: 1.35),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// «10 min» (76 dp), título e explicação.
class _TextosMeta extends StatelessWidget {
  const _TextosMeta({required this.goal});

  final MetaDiaria goal;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 14,
      children: [
        SizedBox(
          width: 76,
          child: Text(
            goal.label,
            softWrap: false,
            style: Tipografia.title.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                goal.title,
                style: Tipografia.bodyLarge.copyWith(height: 1.3),
              ),
              Text(
                goal.detail,
                style: Tipografia.bodySmall.copyWith(
                  fontSize: 12,
                  color: Cores.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
