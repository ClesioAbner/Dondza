import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../cores_tema.dart';
import '../medidas.dart';
import 'tocavel.dart';

/// Um botão de escolha (Opcoes: «Escolha múltipla», «10»): 52 de altura,
/// cantos de 16, branco, ou verde com letra branca quando está escolhido.
/// O leitor de ecrã diz se está escolhido.
class BotaoEscolha extends StatelessWidget {
  const BotaoEscolha(
    this.texto, {
    super.key,
    required this.escolhido,
    required this.onTap,
  }) : _pequeno = false;

  /// O mais pequeno das folhas e de Batalhas e CriarSala («Matemática»,
  /// «5», «15 s»): 48 de altura, cantos de 14 e letra de 14.
  const BotaoEscolha.pequeno(
    this.texto, {
    super.key,
    required this.escolhido,
    required this.onTap,
  }) : _pequeno = true;

  final String texto;
  final bool escolhido;
  final VoidCallback onTap;
  final bool _pequeno;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      escolhido: escolhido,
      child: Container(
        constraints: BoxConstraints(
          minHeight: _pequeno ? Altura.toque : Altura.campo,
        ),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: escolhido ? context.cores.verdeCheio : context.cores.cartao,
          borderRadius: BorderRadius.circular(
            _pequeno ? Raio.botaoCartao : Raio.campo,
          ),
        ),
        child: Text(
          texto,
          textAlign: TextAlign.center,
          style: context.letra.seccao.copyWith(
            fontSize: _pequeno ? 14 : null,
            color: escolhido ? CorExtra.branco : context.cores.texto,
          ),
        ),
      ),
    );
  }
}

/// Uma escolha de uma linha de [BotaoEscolha.pequeno]s: o valor e o texto.
typedef OpcaoEscolha<T> = ({T valor, String texto});

/// O título pequeno («Disciplina», «Perguntas») e, por baixo, os botões
/// lado a lado, com 8 entre eles (Praticar, Batalhas, CriarSala).
class LinhaEscolhas<T> extends StatelessWidget {
  const LinhaEscolhas({
    super.key,
    required this.titulo,
    required this.opcoes,
    required this.escolhida,
    required this.onEscolher,
  });

  final String titulo;
  final List<OpcaoEscolha<T>> opcoes;
  final T escolhida;
  final ValueChanged<T> onEscolher;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            titulo,
            style: context.letra.contador.copyWith(
              color: context.cores.textoSecundario,
            ),
          ),
        ),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, opcao) in opcoes.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: BotaoEscolha.pequeno(
                    opcao.texto,
                    escolhido: opcao.valor == escolhida,
                    onTap: () => onEscolher(opcao.valor),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
