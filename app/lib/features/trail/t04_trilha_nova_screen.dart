import 'package:flutter/widgets.dart';

import '../../core/nivel_trilha.dart';
import 'widgets/vista_trilha.dart';

/// T04 · Trilha nova: o nível Iniciante (logo depois de criar conta,
/// com o aviso «Perfil criado…»).
class EcraTrilhaNova extends StatelessWidget {
  const EcraTrilhaNova({super.key});

  @override
  Widget build(BuildContext context) =>
      const VistaTrilha(level: NivelTrilha.iniciante, withProfile: true);
}
