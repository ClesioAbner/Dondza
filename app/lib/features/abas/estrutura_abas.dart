import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/conta/controlador_conta.dart';
import '../../design/design.dart';
import '../perfil/widgets/foto_perfil.dart';
import 'rolagem_abas.dart';

/// Os 5 separadores (Início, Estudar, Progresso, Perfil e Jogar): o ecrã
/// do separador e, por cima, o [MenuDondza] flutuante. O conteúdo passa
/// por trás do menu; um degradê da cor do fundo esconde-o por baixo (sem
/// vidro nem `BackdropFilter`, que prendem nos telemóveis fracos).
///
/// Cada separador guarda a sua pilha e a posição da lista; tocar no que já
/// está aberto volta ao topo. O botão voltar do Android, noutro separador,
/// vai para o Início; no Início, sai da app. Com o teclado aberto, o menu
/// esconde-se.
class EstruturaAbas extends ConsumerWidget {
  const EstruturaAbas({super.key, required this.navegacao});

  final StatefulNavigationShell navegacao;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perfil = ref.watch(contaProvider.select((conta) => conta.perfil));
    final atual = Aba.values[navegacao.currentIndex];
    final teclado = MediaQuery.viewInsetsOf(context).bottom > 0;
    final distancia = MenuDondza.distancia(context);
    final fundo = context.cores.fundo;

    return PopScope(
      canPop: atual == Aba.inicio,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) _escolher(context, ref, Aba.inicio);
      },
      child: Scaffold(
        backgroundColor: fundo,
        body: Stack(
          children: [
            Positioned.fill(child: navegacao),
            if (!teclado) ...[
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                // Com a navegação por três botões, o degradê sobe com o menu.
                height: MenuDondza.alturaDegrade + distancia - 24,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [fundo.withValues(alpha: 0), fundo],
                        stops: const [0, .55],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: MenuDondza.margem,
                right: MenuDondza.margem,
                bottom: distancia,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: MenuDondza.larguraMaxima,
                    ),
                    child: RepaintBoundary(
                      child: MenuDondza(
                        atual: atual,
                        foto: perfil == null
                            ? const SizedBox.shrink()
                            : FotoPerfil(
                                perfil: perfil,
                                tamanho: MenuDondza.tamanhoIcone,
                              ),
                        onEscolher: (aba) => _escolher(context, ref, aba),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Abre o separador; o que já está aberto volta ao início e ao topo.
  void _escolher(BuildContext context, WidgetRef ref, Aba aba) {
    final mesmo = aba.index == navegacao.currentIndex;
    navegacao.goBranch(aba.index, initialLocation: mesmo);
    if (mesmo) voltarAoTopo(ref, aba, semMovimento: context.semMovimento);
  }
}
