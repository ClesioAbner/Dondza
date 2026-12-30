import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import '../domain/pergunta_quiz.dart';
import 'foto_pergunta.dart';
import 'grelha_bandeiras.dart';
import 'imagem_pergunta.dart';

/// O meio de uma pergunta dos jogos (Q_xxx, Geo…, Duelo4): o nível, o
/// enunciado, a imagem (ou a fotografia de um lugar) e as opções (em
/// lista, ou a grelha de bandeiras).
class CorpoPergunta extends StatelessWidget {
  const CorpoPergunta({
    super.key,
    required this.pergunta,
    required this.estadoDe,
    required this.onEscolher,
    this.depoisDaImagem,
  });

  final PerguntaQuiz pergunta;
  final EstadoOpcao Function(int opcao) estadoDe;

  /// `null` depois de verificar.
  final ValueChanged<int>? onEscolher;

  /// Por baixo da imagem, antes das opções: a dica do Dondo (Volta ao
  /// mundo). Com ela, a fotografia encolhe.
  final Widget? depoisDaImagem;

  /// `font-size: 23px; line-height: 1.25; font-weight: 800;
  /// letter-spacing: -.02em`.
  static TextStyle estilo(BuildContext context) => context.letra.pergunta
      .copyWith(fontSize: 23, height: 1.25, letterSpacing: -0.46);

  @override
  Widget build(BuildContext context) {
    final nivel = pergunta.nivel;
    final escolher = onEscolher;
    return Column(
      // Uma pergunta nova entra de novo.
      key: ValueKey(pergunta.id),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 10),
        if (nivel != null)
          Text(
            nivel.texto.toUpperCase(),
            style: context.letra.rotulo.copyWith(letterSpacing: 0.72),
          ),
        const SizedBox(height: 6),
        Semantics(
          header: true,
          child: Text(pergunta.enunciado, style: estilo(context)),
        ).entrar(context),
        if (pergunta.imagem case final imagem?) ...[
          const SizedBox(height: 14),
          if (pergunta.forma == FormaPergunta.fotografia)
            FotoPergunta(
              foto: imagem,
              credito: pergunta.credito,
              altura: depoisDaImagem == null
                  ? FotoPergunta.alturaNormal
                  : FotoPergunta.alturaComDica,
            )
          else
            ImagemPergunta(imagem),
        ],
        ?depoisDaImagem,
        if (pergunta.forma == FormaPergunta.escolherImagem) ...[
          const SizedBox(height: 20),
          GrelhaBandeiras(
            pergunta: pergunta,
            estadoDe: estadoDe,
            onEscolher: escolher,
          ),
        ] else ...[
          const SizedBox(height: 16),
          for (final (i, opcao) in pergunta.opcoes.indexed) ...[
            if (i > 0) const SizedBox(height: 10),
            OpcaoResposta.compacta(
              texto: opcao,
              estado: estadoDe(i),
              onTap: escolher == null ? null : () => escolher(i),
            ),
          ],
        ],
      ],
    );
  }
}
