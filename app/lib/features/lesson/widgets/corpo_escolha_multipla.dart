import 'package:flutter/widgets.dart';

import '../../../core/widgets/componentes.dart';
import '../domain/sessao_licao.dart';
import 'estado_resposta_de.dart';

/// Opções A, B, C, D da escolha múltipla (B10, B11, B12).
class CorpoEscolhaMultipla extends StatelessWidget {
  const CorpoEscolhaMultipla({
    super.key,
    required this.session,
    required this.onSelect,
  });

  final SessaoLicao session;
  final ValueChanged<int> onSelect;

  static const _letters = 'ABCDEF';

  @override
  Widget build(BuildContext context) {
    final options = session.question.options;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < options.length; i++)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: OpcaoResposta(
              letter: _letters[i],
              label: options[i],
              state: answerStateOf(session, i),
              // Só a escolhida anima (a certa revelada fica quieta).
              animate: session.selected == i,
              onTap: session.answered ? null : () => onSelect(i),
            ),
          ),
      ],
    );
  }
}
