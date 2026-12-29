import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../icones.dart';
import '../letra.dart';
import '../medidas.dart';
import 'imagem.dart';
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
        color: CorExtra.branco,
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
                Text(titulo, style: Letra.seccao),
                if (detalhe != null) ...[
                  SizedBox(height: espacoDetalhe),
                  Text(detalhe, style: Letra.apoio),
                ],
              ],
            ),
          ),
          if (valor != null) ...[
            const SizedBox(width: 12),
            Text(valor, style: Letra.botao.copyWith(color: Cor.verdeEscuro)),
          ],
          if (seta) ...[
            const SizedBox(width: 8),
            Icone(
              Icones.seguinte,
              cor: Cor.textoSecundario,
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

/// Cartão de escolha com imagem, título e detalhe (Objectivo). A escolhida
/// tem contorno verde e um visto, para não depender só da cor.
class CartaoEscolha extends StatelessWidget {
  const CartaoEscolha({
    super.key,
    required this.imagem,
    required this.titulo,
    required this.detalhe,
    required this.escolhido,
    required this.onTap,
  });

  /// O ficheiro em `assets/img/`.
  final String imagem;
  final String titulo;
  final String detalhe;
  final bool escolhido;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      escolhido: escolhido,
      rotulo: '$titulo. $detalhe',
      child: Container(
        constraints: const BoxConstraints(minHeight: 92),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: CorExtra.branco,
          borderRadius: BorderRadius.circular(Raio.cartao),
          boxShadow: escolhido ? null : Sombra.suave,
        ),
        // O contorno é `inset` nos HTML: desenha-se por cima, sem empurrar
        // o conteúdo.
        foregroundDecoration: escolhido
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(Raio.cartao),
                border: Border.all(color: Cor.verde, width: 2.5),
              )
            : null,
        child: Row(
          children: [
            Imagem(imagem, largura: 56, altura: 56),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titulo, style: Letra.botao),
                  const SizedBox(height: 3),
                  Text(detalhe, style: Letra.apoio),
                ],
              ),
            ),
            if (escolhido) const _Visto(),
          ],
        ),
      ),
    );
  }
}

/// O visto verde de traço 3.
class _Visto extends StatelessWidget {
  const _Visto();

  @override
  Widget build(BuildContext context) {
    return const Icone(Icones.certo, cor: Cor.verde, tamanho: 22, espessura: 3);
  }
}
