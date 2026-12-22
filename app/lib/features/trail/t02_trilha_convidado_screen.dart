import 'package:flutter/widgets.dart';

import '../../core/trail_level.dart';
import 'widgets/trail_view.dart';

/// T02 · Iniciante: a trilha de quem joga sem perfil (nós redondos,
/// faixa «Sem perfil…» e o Dondo a acenar).
class TrilhaInicianteScreen extends StatelessWidget {
  const TrilhaInicianteScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const TrailView(level: TrailLevel.iniciante);
}
