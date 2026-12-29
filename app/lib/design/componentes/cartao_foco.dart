import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../letra.dart';
import '../medidas.dart';
import 'botao.dart';
import 'dondo_reaccao.dart';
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
  });

  final String titulo;

  /// A frase por baixo do título («10 perguntas contra alguém…»).
  final String? texto;
  final String botao;
  final VoidCallback onTap;
  final PoseDondo pose;

  /// 234 em Jogar, 224 no Início.
  final double altura;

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
    return Container(
      height: altura,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Cor.verdeEscuro,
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
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: _faixa,
            child: ColoredBox(color: Cor.verdeEscuro),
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
                    style: Letra.titulo.copyWith(
                      fontSize: 30,
                      height: 1.08,
                      color: CorExtra.branco,
                    ),
                  ),
                ),
                if (texto != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    texto,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: Letra.corpo.copyWith(
                      fontSize: 15,
                      color: CorExtra.branco.withValues(alpha: 0.88),
                    ),
                  ),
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
