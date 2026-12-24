import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';

/// As 5 abas do fluxo novo (Início, Estudar, Jogar, Progresso, Perfil):
/// o ecrã da aba e a [BarraNavegacao] em baixo, por cima da barra de gestos
/// do sistema. Cada aba guarda a sua pilha de ecrãs.
class EstruturaAbas extends StatelessWidget {
  const EstruturaAbas({super.key, required this.navegacao});

  final StatefulNavigationShell navegacao;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Cor.fundo,
      body: navegacao,
      bottomNavigationBar: SafeArea(
        top: false,
        child: BarraNavegacao(
          atual: Aba.values[navegacao.currentIndex],
          onEscolher: (aba) => navegacao.goBranch(
            aba.index,
            // Tocar na aba em que já se está volta ao início dela.
            initialLocation: aba.index == navegacao.currentIndex,
          ),
        ),
      ),
    );
  }
}
