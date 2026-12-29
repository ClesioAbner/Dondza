import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import '../../disciplinas/domain/pergunta_quiz.dart';

/// As opções em 2 × 2, com o texto ao centro (Duelo de bandeiras). As duas
/// de cada linha ficam com a mesma altura, mesmo que uma tenha duas linhas.
class GrelhaOpcoes extends StatelessWidget {
  const GrelhaOpcoes({
    super.key,
    required this.pergunta,
    required this.estadoDe,
    required this.onEscolher,
  });

  final PerguntaQuiz pergunta;
  final EstadoOpcao Function(int opcao) estadoDe;

  /// `null` depois de verificar.
  final ValueChanged<int>? onEscolher;

  static const _espaco = 12.0;
  static const _altura = 66.0;

  @override
  Widget build(BuildContext context) {
    final opcoes = pergunta.opcoes;
    final escolher = onEscolher;
    return Column(
      children: [
        for (var linha = 0; linha < opcoes.length; linha += 2) ...[
          if (linha > 0) const SizedBox(height: _espaco),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = linha; i < linha + 2; i++) ...[
                  if (i > linha) const SizedBox(width: _espaco),
                  Expanded(
                    child: i < opcoes.length
                        ? ConstrainedBox(
                            constraints: const BoxConstraints(
                              minHeight: _altura,
                            ),
                            child: OpcaoResposta.compacta(
                              texto: opcoes[i],
                              estado: estadoDe(i),
                              centrada: true,
                              onTap: escolher == null
                                  ? null
                                  : () => escolher(i),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}
