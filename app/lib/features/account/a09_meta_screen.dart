import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/pages.dart';
import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/account/account_controller.dart';
import '../../core/account/daily_goal.dart';
import '../../core/dondo.dart';
import '../../core/widgets/widgets.dart';
import 'sign_up_draft.dart';

/// A09 · Criar perfil, passo 3 de 3: a meta diária. «Continuar» cria o
/// perfil e abre o H38.
class MetaDiariaScreen extends ConsumerWidget {
  const MetaDiariaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goal = ref.watch(signUpDraftProvider.select((d) => d.goal));
    void create() {
      final draft = ref.read(signUpDraftProvider);
      ref.read(accountProvider.notifier).create(draft.toProfile());
      ref.read(signUpDraftProvider.notifier).reset();
      context.go(AppRoutes.perfilCriado);
    }

    return DzFormScreen(
      step: 3,
      title: null,
      lead: const _Question(),
      onBack: () => context.popOrGo(AppRoutes.criarPerfil),
      actionLabel: 'Continuar',
      onAction: create,
      children: [
        const SizedBox(height: 8),
        for (final option in DailyGoal.values) ...[
          DzChoiceCard(
            selected: option == goal,
            semanticLabel: '${option.label} por dia, ${option.title}',
            onTap: () => ref.read(signUpDraftProvider.notifier).setGoal(option),
            child: _GoalTexts(goal: option),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 2),
        Text(
          'Podes mudar a meta nas Definições.',
          style: DzText.bodySmall.copyWith(color: DzColors.onSurfaceVariant),
        ),
      ],
    );
  }
}

/// O Dondo a pensar com a pergunta num balão.
class _Question extends StatelessWidget {
  const _Question();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 6,
        children: [
          const Dondo(DondoPose.pensa, size: 96),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 20),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(DzRadius.l),
                border: Border.all(color: DzColors.outlineVariant, width: 2),
              ),
              child: Semantics(
                header: true,
                child: Text(
                  'Quanto tempo queres jogar por dia?',
                  style: DzText.bodyLarge.copyWith(height: 1.35),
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
class _GoalTexts extends StatelessWidget {
  const _GoalTexts({required this.goal});

  final DailyGoal goal;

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
            style: DzText.title.copyWith(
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
              Text(goal.title, style: DzText.bodyLarge.copyWith(height: 1.3)),
              Text(
                goal.detail,
                style: DzText.bodySmall.copyWith(
                  fontSize: 12,
                  color: DzColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
