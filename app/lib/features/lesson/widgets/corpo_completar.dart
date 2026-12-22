import 'package:flutter/widgets.dart';

import '../../../app/aparencia.dart';
import '../../../core/widgets/componentes.dart';
import '../domain/pergunta.dart';
import '../domain/sessao_licao.dart';
import 'estado_resposta_de.dart';
import 'fichas_palavras.dart';

/// Completar a frase (B15): a frase com o espaço e as palavras por baixo.
class CorpoCompletar extends StatelessWidget {
  const CorpoCompletar({
    super.key,
    required this.session,
    required this.onSelect,
    required this.onClear,
  });

  final SessaoLicao session;
  final ValueChanged<int> onSelect;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final question = session.question;
    final parts = (question.sentence ?? Pergunta.blank).split(Pergunta.blank);
    final selected = session.selected;
    final style = Tipografia.title.copyWith(
      fontWeight: FontWeight.w500,
      height: 1.6,
      color: Cores.onSurface,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
          decoration: BoxDecoration(
            color: Cores.surfaceContainerLow,
            borderRadius: BorderRadius.circular(Raios.xl),
          ),
          child: Text.rich(
            TextSpan(
              style: style,
              children: [
                TextSpan(text: parts.first),
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Lacuna(
                    word: selected == null ? null : question.options[selected],
                    state: selected == null
                        ? EstadoResposta.idle
                        : answerStateOf(session, selected),
                    onTap: session.answered || selected == null
                        ? null
                        : onClear,
                  ),
                ),
                TextSpan(text: parts.length > 1 ? parts[1] : ''),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        FichasPalavras(
          words: question.options,
          used: selected,
          onTap: session.answered ? null : onSelect,
        ),
      ],
    );
  }
}
