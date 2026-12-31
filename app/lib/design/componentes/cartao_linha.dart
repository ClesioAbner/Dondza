import 'package:flutter/widgets.dart';

import '../cores_tema.dart';
import '../icones.dart';
import '../medidas.dart';
import 'esqueleto.dart';
import 'tocavel.dart';

/// Cartão branco de uma linha: título à esquerda e valor a verde à direita
/// («Classe 10.ª», «Meta diária 10 perguntas»). Com [onTap] é um botão.
class CartaoLinha extends StatelessWidget {
  const CartaoLinha({
    super.key,
    required this.titulo,
    this.valor,
    this.detalhe,
    this.onTap,
    this.alturaMinima = 52,
    this.seta = false,
    this.inicio,
    this.tamanhoSeta = 20,
    this.fim,
    this.espacoDetalhe = 0,
    this.aCarregar = false,
  });

  final String titulo;
  final String? valor;

  /// Texto pequeno por baixo do título.
  final String? detalhe;
  final VoidCallback? onTap;
  final double alturaMinima;

  /// A seta «›» à direita.
  final bool seta;

  /// Um ícone ou imagem à esquerda.
  final Widget? inicio;

  /// O tamanho da seta: 20, ou 18 nas listas do estudo (Estudar, Reportar).
  final double tamanhoSeta;

  /// Um widget à direita, no lugar da seta (o interruptor das Definições).
  final Widget? fim;

  /// Entre o título e o detalhe: o `margin-top:2px` dos HTML. Os ecrãs das
  /// etapas 1 a 5 ainda usam 0 (as capturas deles foram aprovadas assim).
  final double espacoDetalhe;

  /// O [detalhe] ainda não chegou: uma linha cinzenta no lugar dele.
  final bool aCarregar;

  @override
  Widget build(BuildContext context) {
    final valor = this.valor;
    final detalhe = this.detalhe;
    final inicio = this.inicio;
    final fim = this.fim;
    final cartao = Container(
      constraints: BoxConstraints(minHeight: alturaMinima),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: context.cores.cartao,
        borderRadius: BorderRadius.circular(Raio.cartao),
        boxShadow: Sombra.suave,
      ),
      child: Row(
        children: [
          if (inicio != null) ...[inicio, const SizedBox(width: 12)],
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: context.letra.seccao),
                if (detalhe != null) ...[
                  SizedBox(height: espacoDetalhe),
                  Text(detalhe, style: context.letra.apoio),
                ] else if (aCarregar) ...[
                  SizedBox(height: espacoDetalhe + 6),
                  const Esqueleto.linha(largura: 90, altura: 12),
                ],
              ],
            ),
          ),
          if (valor != null) ...[
            const SizedBox(width: 12),
            Text(
              valor,
              style: context.letra.botao.copyWith(
                color: context.cores.verdeEscuro,
              ),
            ),
          ],
          if (seta) ...[
            const SizedBox(width: 8),
            Icone(
              Icones.seguinte,
              cor: context.cores.textoSecundario,
              tamanho: tamanhoSeta,
            ),
          ],
          if (fim != null) ...[const SizedBox(width: 12), fim],
        ],
      ),
    );
    if (onTap == null) return cartao;
    return Tocavel(
      onTap: onTap,
      rotulo: [titulo, ?valor].join(', '),
      child: cartao,
    );
  }
}

/// O [CartaoLinha] a carregar: o mesmo cartão, com a imagem (sem [inicio],
/// nenhuma), o título, o [detalhe] e o [fim] em cinzento.
class EsqueletoCartaoLinha extends StatelessWidget {
  const EsqueletoCartaoLinha({
    super.key,
    this.alturaMinima = 64,
    this.inicio = 40,
    this.detalhe = true,
    this.fim = false,
    this.larguraTitulo = 140,
  });

  final double alturaMinima;

  /// O lado da imagem à esquerda; `0`, sem imagem.
  final double inicio;
  final bool detalhe;

  /// Com o texto curto à direita («Muito bem»).
  final bool fim;
  final double larguraTitulo;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: alturaMinima),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: context.cores.cartao,
        borderRadius: BorderRadius.circular(Raio.cartao),
        boxShadow: Sombra.suave,
      ),
      child: Row(
        children: [
          if (inicio > 0) ...[
            Esqueleto(largura: inicio, altura: inicio, raio: 10),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Esqueleto.linha(largura: larguraTitulo, altura: 16),
                if (detalhe) ...[
                  const SizedBox(height: 8),
                  const Esqueleto.linha(largura: 90, altura: 12),
                ],
              ],
            ),
          ),
          if (fim) ...[
            const SizedBox(width: 12),
            const Esqueleto.linha(largura: 64, altura: 12),
          ],
        ],
      ),
    );
  }
}
