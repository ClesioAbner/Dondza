import 'package:flutter/widgets.dart';

import '../../../design/design.dart';

/// O cartão de um documento (Estudar, Opcoes): o ícone de folha num
/// quadrado verde-claro, o nome, o detalhe por baixo e, à direita, a seta
/// (abre o documento) ou o visto (já lido).
class CartaoDocumento extends StatelessWidget {
  const CartaoDocumento({
    super.key,
    required this.titulo,
    required this.detalhe,
    this.onTap,
    this.lido = false,
  });

  final String titulo;
  final String detalhe;

  /// Com [onTap], é um botão com a seta.
  final VoidCallback? onTap;

  /// O visto verde de Opcoes.
  final bool lido;

  static const _alturaMinima = 72.0;

  @override
  Widget build(BuildContext context) {
    final cartao = Container(
      constraints: const BoxConstraints(minHeight: _alturaMinima),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: CorExtra.branco,
        borderRadius: BorderRadius.circular(Raio.cartao),
        boxShadow: Sombra.suave,
      ),
      child: Row(
        children: [
          const IconeDocumento(),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: Letra.seccao),
                const SizedBox(height: 2),
                Text(detalhe, style: Letra.apoio),
              ],
            ),
          ),
          if (onTap != null) ...[
            const SizedBox(width: 12),
            const Icone(Icones.seguinte, cor: Cor.textoSecundario, tamanho: 18),
          ] else if (lido) ...[
            const SizedBox(width: 12),
            const Icone(
              Icones.certo,
              cor: Cor.verde,
              tamanho: 22,
              espessura: 3,
            ),
          ],
        ],
      ),
    );
    if (onTap == null) {
      return Semantics(
        container: true,
        label: lido ? 'Lido' : null,
        child: cartao,
      );
    }
    return Tocavel(onTap: onTap, rotulo: '$titulo. $detalhe', child: cartao);
  }
}

/// A folha verde num quadrado de 42, cantos de 14.
class IconeDocumento extends StatelessWidget {
  const IconeDocumento({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Cor.superficie,
        borderRadius: BorderRadius.circular(Raio.botaoCartao),
      ),
      child: const Icone(Icones.estudar, cor: Cor.verde, tamanho: 22),
    );
  }
}
