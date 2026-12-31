import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../cores_tema.dart';
import '../medidas.dart';
import 'botao.dart';
import 'dondo_reaccao.dart';
import 'esqueleto.dart';
import 'imagem.dart';

/// O cartão verde do que se faz a seguir (Jogar: «Batalha rápida»): fundo
/// liso, cantos de 26 e sem sombra. O Dondo fica atrás do botão, cortado
/// pela cintura por uma faixa da cor do cartão com 72 de altura. O botão
/// branco ocupa a largura toda e é o único botão cheio do ecrã.
class CartaoFoco extends StatelessWidget {
  const CartaoFoco({
    super.key,
    required this.titulo,
    required this.botao,
    required this.onTap,
    this.texto,
    this.pose = PoseDondo.festa,
    this.altura = 234,
    this.progresso,
  });

  final String titulo;

  /// A frase por baixo do título («10 perguntas contra alguém…»).
  final String? texto;
  final String botao;
  final VoidCallback onTap;
  final PoseDondo pose;

  /// 234 em Jogar, 224 no Início.
  final double altura;

  /// No Início: a barra dos passos já passados no nível, de 0 a 1.
  final double? progresso;

  /// A faixa de baixo, onde fica o botão.
  static const _faixa = 72.0;
  static const _margem = 16.0;

  /// O Dondo: 196 de lado (a imagem tem margem à volta), 8 do topo e 4
  /// da direita.
  static const _dondo = 196.0;
  static const _topoDondo = 8.0;
  static const _direitaDondo = 4.0;

  /// O texto não passa por baixo do Dondo.
  static const _larguraTexto = 170.0;

  @override
  Widget build(BuildContext context) {
    final texto = this.texto;
    final progresso = this.progresso;
    return Container(
      height: altura,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: context.cores.cartaoVerde,
        borderRadius: BorderRadius.circular(Raio.foco),
      ),
      child: Stack(
        children: [
          Positioned(
            top: _topoDondo,
            right: _direitaDondo,
            child: ExcludeSemantics(
              child: Imagem(pose.imagem, largura: _dondo, altura: _dondo),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: _faixa,
            child: ColoredBox(color: context.cores.cartaoVerde),
          ),
          Positioned(
            left: 22,
            top: 24,
            width: _larguraTexto,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    titulo,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.letra.titulo.copyWith(
                      fontSize: 30,
                      height: 1.08,
                      color: CorExtra.branco,
                    ),
                  ),
                ),
                if (texto != null) ...[
                  SizedBox(height: progresso == null ? 10 : 4),
                  Text(
                    texto,
                    maxLines: progresso == null ? 3 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.letra.corpo.copyWith(
                      fontSize: 15,
                      color: CorExtra.branco.withValues(alpha: 0.88),
                    ),
                  ),
                ],
                if (progresso != null) ...[
                  const SizedBox(height: 14),
                  _Barra(progresso),
                ],
              ],
            ),
          ),
          Positioned(
            left: _margem,
            right: _margem,
            bottom: _margem,
            child: Botao.branco(botao, onTap: onTap),
          ),
        ],
      ),
    );
  }
}

/// A barra fina dos passos do nível: branca sobre branco apagado.
class _Barra extends StatelessWidget {
  const _Barra(this.valor);

  final double valor;

  static const _altura = 6.0;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_altura / 2),
        child: SizedBox(
          height: _altura,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: CorExtra.branco.withValues(alpha: 0.22)),
              FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: valor.clamp(0, 1),
                child: const ColoredBox(color: CorExtra.branco),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// O [CartaoFoco] a carregar: um cartão claro do mesmo tamanho, com o
/// título, a frase, a barra (com [progresso]), o Dondo e o botão em
/// cinzento.
class EsqueletoCartaoFoco extends StatelessWidget {
  const EsqueletoCartaoFoco({
    super.key,
    this.altura = 234,
    this.progresso = false,
  });

  final double altura;
  final bool progresso;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: altura,
      decoration: BoxDecoration(
        color: context.cores.cartao,
        borderRadius: BorderRadius.circular(Raio.foco),
        border: Border.all(color: context.cores.contornoBloco),
      ),
      child: Stack(
        children: [
          const Positioned(
            top: 22,
            right: 30,
            child: Esqueleto(largura: 120, altura: 104, raio: 52),
          ),
          Positioned(
            left: 22,
            top: 24,
            width: CartaoFoco._larguraTexto,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Esqueleto.linha(largura: 150, altura: 28),
                const SizedBox(height: 10),
                const Esqueleto.linha(largura: 104),
                if (progresso) ...[
                  const SizedBox(height: 16),
                  const Esqueleto.linha(altura: 6),
                ],
              ],
            ),
          ),
          const Positioned(
            left: CartaoFoco._margem,
            right: CartaoFoco._margem,
            bottom: CartaoFoco._margem,
            child: Esqueleto.botao(),
          ),
        ],
      ),
    );
  }
}
