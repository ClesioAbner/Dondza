import 'package:flutter/widgets.dart';

import 'widgets/question_view.dart';

/// B10 · Lição: pergunta de escolha múltipla.
///
/// Quatro opções (A–D) e «Verificar». O estado vem da lição em curso.
class PerguntaScreen extends StatelessWidget {
  const PerguntaScreen({super.key});

  @override
  Widget build(BuildContext context) => const QuestionView();
}
