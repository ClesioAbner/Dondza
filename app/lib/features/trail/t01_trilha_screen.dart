import 'package:flutter/widgets.dart';

import '../../core/nivel_trilha.dart';
import 'widgets/vista_trilha.dart';

/// T01 · Médio: nós em quadrado arredondado e o troféu do teste final.
class EcraTrilhaMedio extends StatelessWidget {
  const EcraTrilhaMedio({super.key});

  @override
  Widget build(BuildContext context) =>
      const VistaTrilha(level: NivelTrilha.medio);
}
