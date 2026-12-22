import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/dondo.dart';

/// Ecrã provisório das abas que ainda não existem nesta fase
/// (Estudo, Desafios, Liga e Perfil).
class EmBreveScreen extends StatelessWidget {
  const EmBreveScreen({super.key, required this.title});

  /// Nome da aba (ex.: «Estudo»).
  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(DzSpacing.screenPadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: DzSpacing.s,
              children: [
                const Dondo(DondoPose.ola, size: DzSizes.mascotHero),
                Text(title, style: DzText.headline),
                Text(
                  'Em breve',
                  style: DzText.body.copyWith(color: DzColors.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
