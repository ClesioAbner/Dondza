import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import '../../disciplinas/domain/pergunta_quiz.dart';
import 'grelha_opcoes.dart';

/// «De que país é?» (`10-batalha-de-bandeiras/1-bandeira`): a bandeira num
/// cartão branco, o aviso de que acertar dá a pergunta do carimbo e os
/// quatro países em 2 × 2.
class PerguntaBandeira extends StatelessWidget {
  const PerguntaBandeira({
    super.key,
    required this.pergunta,
    required this.estadoDe,
    required this.onEscolher,
  });

  final PerguntaQuiz pergunta;
  final EstadoOpcao Function(int opcao) estadoDe;

  /// `null` depois de verificar.
  final ValueChanged<int>? onEscolher;

  /// O título grande das perguntas do Duelo de bandeiras.
  static TextStyle titulo(BuildContext context) => context.letra.tituloAba
      .copyWith(fontSize: 30, height: 1.15, letterSpacing: -0.9);

  @override
  Widget build(BuildContext context) {
    final imagem = pergunta.imagem;
    return Column(
      key: ValueKey(pergunta.id),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: Text(pergunta.enunciado, style: titulo(context)),
        ).entrar(context),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
          decoration: BoxDecoration(
            color: context.cores.cartao,
            borderRadius: BorderRadius.circular(Raio.cartaoGrande),
            boxShadow: Sombra.cartao,
          ),
          child: imagem == null
              ? null
              : Semantics(
                  image: true,
                  label: 'A bandeira',
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(Raio.botaoPequeno),
                        boxShadow: Bandeira.contornoFino,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(Raio.botaoPequeno),
                        child: Imagem(imagem, ajuste: BoxFit.cover),
                      ),
                    ),
                  ),
                ),
        ).entrar(context, atraso: const Duration(milliseconds: 60)),
        const SizedBox(height: 16),
        Text(
          'Acerta e ganhas a pergunta do carimbo.',
          style: context.letra.corpo.copyWith(
            color: context.cores.textoSecundario,
          ),
        ),
        const SizedBox(height: 12),
        GrelhaOpcoes(
          pergunta: pergunta,
          estadoDe: estadoDe,
          onEscolher: onEscolher,
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
