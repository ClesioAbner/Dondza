/// Transições entre ecrãs e o «voltar».
library;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../design/movimento.dart';

/// Aparece em 0,3 s; com o movimento reduzido do sistema, logo.
CustomTransitionPage<void> paginaSuave(GoRouterState state, Widget child) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionDuration: Movimento.transicao,
    reverseTransitionDuration: Movimento.transicao,
    transitionsBuilder: (context, animation, _, child) => context.semMovimento
        ? child
        : FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Movimento.curva),
            child: child,
          ),
  );
}

/// Sem transição: o ecrã seguinte anima-se a si próprio
/// (as abas, a Pergunta do Caminho).
NoTransitionPage<void> paginaSemTransicao(GoRouterState state, Widget child) {
  return NoTransitionPage(key: state.pageKey, child: child);
}

/// Volta atrás se houver para onde; senão vai para [destino].
extension VoltarOuIr on BuildContext {
  void voltarOuIr(String destino) {
    if (canPop()) {
      pop();
    } else {
      go(destino);
    }
  }
}
