import 'package:flutter/widgets.dart';

import 'widgets/question_view.dart';

/// B12 · Lição: resposta errada ("Quase").
///
/// A opção errada treme, perde-se uma vida, o Dondo inclina-se e sobe o painel vermelho com a explicação.
class ErradoScreen extends StatelessWidget {
  const ErradoScreen({super.key});

  @override
  Widget build(BuildContext context) => const QuestionView();
}
