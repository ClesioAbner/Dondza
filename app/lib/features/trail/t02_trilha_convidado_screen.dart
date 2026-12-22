import 'package:flutter/widgets.dart';

import '../../core/nivel_trilha.dart';
import 'widgets/vista_trilha.dart';

/// T02 · Iniciante: a trilha de quem joga sem perfil (nós redondos,
/// faixa «Sem perfil…» e o Dondo a acenar).
class EcraTrilhaIniciante extends StatelessWidget {
  const EcraTrilhaIniciante({super.key});

  @override
  Widget build(BuildContext context) =>
      const VistaTrilha(level: NivelTrilha.iniciante);
}
