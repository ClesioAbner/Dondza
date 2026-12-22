import 'package:flutter/widgets.dart';

import '../../../core/widgets/componentes.dart';
import 'secao_amostra.dart';

/// Os dois painéis de feedback (B11 e B12).
class SecaoResposta extends StatelessWidget {
  const SecaoResposta({super.key});

  @override
  Widget build(BuildContext context) {
    void tap() {}
    return SecaoAmostra(
      title: 'FEEDBACK',
      children: [
        PainelResposta(
          correct: true,
          title: 'Muito bem!',
          xpEarned: 10,
          explanation:
              'O Zambeze nasce na Zâmbia, atravessa a província de Tete e '
              'desagua no Índico, num delta perto de Chinde.',
          onContinue: tap,
        ),
        PainelResposta(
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
