import 'package:flutter/widgets.dart';

import '../../../core/widgets/widgets.dart';
import 'sample_section.dart';

/// Os dois painéis de feedback (B11 e B12).
class FeedbackSection extends StatelessWidget {
  const FeedbackSection({super.key});

  @override
  Widget build(BuildContext context) {
    void tap() {}
    return SampleSection(
      title: 'FEEDBACK',
      children: [
        FeedbackSheet(
          correct: true,
          title: 'Muito bem!',
          xpEarned: 10,
          explanation:
              'O Zambeze nasce na Zâmbia, atravessa a província de Tete e '
              'desagua no Índico, num delta perto de Chinde.',
          onContinue: tap,
        ),
        FeedbackSheet(
          correct: false,
          title: 'Quase. A certa é Zambeze.',
          explanation:
              'O Limpopo corre no sul, por Gaza. O que passa por Tete é o '
              'Zambeze, que desagua perto de Chinde.',
          onContinue: tap,
        ),
      ],
    );
  }
}
