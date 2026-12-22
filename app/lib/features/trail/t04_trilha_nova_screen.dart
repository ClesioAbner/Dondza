import 'package:flutter/widgets.dart';

import '../../core/trail_level.dart';
import 'widgets/trail_view.dart';

/// T04 · Trilha nova: o Iniciante de quem já tem perfil (sem a faixa do
/// convidado; logo depois de o criar, o aviso «Perfil criado…»).
class TrilhaNovaScreen extends StatelessWidget {
  const TrilhaNovaScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const TrailView(level: TrailLevel.iniciante, withProfile: true);
}
