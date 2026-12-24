import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../design/design.dart';

/// Moldura dos ecrãs com abas do fluxo novo: fundo, conteúdo e a
/// [BarraNavegacao] em baixo, por cima da barra de gestos do sistema.
///
/// Na etapa 2 passa a ser o `builder` do `StatefulShellRoute`. Até lá, as
/// abas que o fluxo novo ainda não tem abrem os ecrãs antigos.
class EstruturaAbas extends StatelessWidget {
  const EstruturaAbas({super.key, required this.atual, required this.child});

  final Aba atual;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Cor.fundo,
      body: child,
      bottomNavigationBar: SafeArea(
        top: false,
        child: BarraNavegacao(
          atual: atual,
          onEscolher: (aba) => _abrir(context, aba),
        ),
      ),
    );
  }

  void _abrir(BuildContext context, Aba aba) {
    if (aba == atual) return;
    final rota = switch (aba) {
      Aba.inicio => Rotas.inicio,
      Aba.estudar => Rotas.estudo,
      Aba.jogar => Rotas.desafios,
      Aba.progresso => Rotas.estatisticas,
      Aba.perfil => Rotas.perfil,
    };
    context.push(rota);
  }
}
