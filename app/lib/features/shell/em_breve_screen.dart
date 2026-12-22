import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../core/dondo.dart';

/// Ecrã provisório das abas que ainda não existem nesta fase
/// (Estudo, Desafios, Liga e Perfil).
class EcraEmBreve extends StatelessWidget {
  const EcraEmBreve({super.key, required this.title});

  /// Nome da aba (ex.: «Estudo»).
  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(Espacos.screenPadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: Espacos.s,
              children: [
                const Dondo(PoseDondo.ola, size: Tamanhos.mascotHero),
                Text(title, style: Tipografia.headline),
                Text(
                  'Em breve',
                  style: Tipografia.body.copyWith(
                    color: Cores.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
