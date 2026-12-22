import 'package:flutter/widgets.dart';

import '../../core/nivel_trilha.dart';
import 'widgets/vista_trilha.dart';

/// T03 · Difícil: nós em losango laranja e 2× XP em todas as lições.
class EcraTrilhaDificil extends StatelessWidget {
  const EcraTrilhaDificil({super.key});

  @override
  Widget build(BuildContext context) =>
      const VistaTrilha(level: NivelTrilha.dificil);
}
