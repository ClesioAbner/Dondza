import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';

/// A posição da lista de cada separador. A lista principal de cada um dos
/// cinco ecrãs usa-a sem saber (é o `PrimaryScrollController`), e o menu
/// leva-a ao topo quando se toca no separador que já está aberto.
final rolagemAbaProvider = Provider.family<ScrollController, Aba>((ref, _) {
  final controlador = ScrollController();
  ref.onDispose(controlador.dispose);
  return controlador;
});

/// Dá ao ecrã de um separador a sua [rolagemAbaProvider].
class RolagemDaAba extends ConsumerWidget {
  const RolagemDaAba({super.key, required this.aba, required this.child});

  final Aba aba;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) => PrimaryScrollController(
    controller: ref.watch(rolagemAbaProvider(aba)),
    child: child,
  );
}

/// Leva a lista do separador ao topo (logo, com as animações desligadas).
void voltarAoTopo(WidgetRef ref, Aba aba, {required bool semMovimento}) {
  final controlador = ref.read(rolagemAbaProvider(aba));
  for (final posicao in controlador.positions) {
    if (semMovimento) {
      posicao.jumpTo(0);
    } else {
      posicao.animateTo(
        0,
        duration: Movimento.transicao,
        curve: Movimento.curvaMenu,
      );
    }
  }
}
