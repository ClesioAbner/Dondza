import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/account/controlador_conta.dart';
import '../../design/design.dart';
import '../perfil/widgets/foto_perfil.dart';

/// As 5 abas do fluxo (Início, Estudar, Jogar, Progresso, Perfil): o ecrã
/// da aba e o [MenuDondza] em baixo. Cada aba guarda a sua pilha de ecrãs.
class EstruturaAbas extends ConsumerWidget {
  const EstruturaAbas({super.key, required this.navegacao});

  final StatefulNavigationShell navegacao;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perfil = ref.watch(contaProvider.select((conta) => conta.profile));
    return Scaffold(
      backgroundColor: Cor.fundo,
      body: navegacao,
      bottomNavigationBar: MenuDondza(
        atual: Aba.values[navegacao.currentIndex],
        foto: perfil == null
            ? const SizedBox.shrink()
            : FotoPerfil(
                perfil: perfil,
                tamanho: MenuDondza.tamanhoFoto,
                anel: 0,
                corAnel: Colors.transparent,
              ),
        onEscolher: (aba) => navegacao.goBranch(
          aba.index,
          // Tocar na aba em que já se está volta ao início dela.
          initialLocation: aba.index == navegacao.currentIndex,
        ),
      ),
    );
  }
}
