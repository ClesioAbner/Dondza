import 'package:flutter/widgets.dart';

import '../../core/nivel_trilha.dart';
import 'widgets/vista_trilha.dart';

/// T04 · Trilha nova: o Iniciante de quem já tem perfil (sem a faixa do
/// convidado; logo depois de o criar, o aviso «Perfil criado…»).
class EcraTrilhaNova extends StatelessWidget {
  const EcraTrilhaNova({super.key});

  @override
  Widget build(BuildContext context) =>
      const VistaTrilha(level: NivelTrilha.iniciante, withProfile: true);
}
