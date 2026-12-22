import 'package:flutter/widgets.dart';

import 'widgets/question_view.dart';

/// B11 · Lição: resposta certa.
///
/// A opção certa ganha um anel verde, o Dondo salta e sobe o painel verde com o XP ganho.
class CertoScreen extends StatelessWidget {
  const CertoScreen({super.key});

  @override
  Widget build(BuildContext context) => const QuestionView();
}
