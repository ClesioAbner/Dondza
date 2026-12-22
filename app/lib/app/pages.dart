/// Transições entre ecrãs (`motion.duration.transition` = 300 ms).
library;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/motion.dart';
import 'tokens.dart';

/// Fade de 300 ms (150 ms com movimento reduzido).
CustomTransitionPage<void> fadePage(GoRouterState state, Widget child) {
  return CustomTransitionPage(
    key: state.pageKey,
    child: child,
    transitionDuration: DzMotion.transition,
    reverseTransitionDuration: DzMotion.transition,
    transitionsBuilder: (context, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: DzMotion.out),
      child: child,
    ),
  );
}

/// Sem transição: o ecrã seguinte anima-se a si próprio
/// (ex.: B10 → B11, o painel de feedback sobe sozinho).
NoTransitionPage<void> instantPage(GoRouterState state, Widget child) {
  return NoTransitionPage(key: state.pageKey, child: child);
}

/// Folha modal que sobe por cima do ecrã anterior (H42).
class SheetPage extends Page<void> {
  const SheetPage({super.key, required this.child});

  final Widget child;

  @override
  Route<void> createRoute(BuildContext context) {
    return ModalBottomSheetRoute(
      settings: this,
      builder: (_) => child,
      isScrollControlled: true,
      modalBarrierColor: DzColors.scrim,
      backgroundColor: DzColors.surface,
      showDragHandle: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    );
  }
}

/// Volta atrás se houver para onde; senão vai para [fallback].
extension PopOrGo on BuildContext {
  void popOrGo(String fallback) {
    if (canPop()) {
      pop();
    } else {
      go(fallback);
    }
  }

  /// Duração de uma transição, já com o movimento reduzido.
  Duration get transitionDuration =>
      reduceMotion ? DzMotion.reduced : DzMotion.transition;
}
