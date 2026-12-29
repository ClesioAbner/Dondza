import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../letra.dart';
import '../medidas.dart';
import 'imagem.dart';
import 'tocavel.dart';

/// Um caderno da pilha (`CadernoTile`, Início e Disciplinas): lombada verde
/// de 12, a imagem da disciplina, o nome e, à direita, o estado («3 de 5»,
/// «Começar»). Em baixo, duas linhas finas imitam as folhas.
///
/// Na pilha cada caderno sai um pouco para o lado ([desvio]), como se
/// estivessem empilhados à mão.
class CartaoCaderno extends StatelessWidget {
  const CartaoCaderno({
    super.key,
    required this.nome,
    required this.imagem,
    required this.onTap,
    this.estado,
    this.desvio = 0,
    this.tamanho = TamanhoCaderno.pilha,
    this.destaque = false,
    this.bandeira = false,
  });

  final String nome;

  /// O ficheiro em `assets/img/` (ex.: `disciplinas/disc_fisica.png`).
  final String imagem;
  final VoidCallback onTap;

  /// O texto da direita; `null` não mostra nada.
  final String? estado;

  /// Quanto sai para a direita (negativo: para a esquerda).
  final double desvio;

  /// 49 nas Disciplinas, 54 no Início e 58 no Jogar.
  final TamanhoCaderno tamanho;

  /// O estado a verde e mais forte: «Começar».
  final bool destaque;

  /// A [imagem] é uma bandeira: mais pequena, deitada e de cantos
  /// redondos, como no Duelo de bandeiras do Jogar.
  final bool bandeira;

  /// O espaço entre dois cadernos da pilha.
  static const intervalo = 2.0;

  /// O desvio de cada posição da pilha, sempre o mesmo.
  static const desvios = <double>[3, -4, 2, -2, 5, -3, 1, -5, 4, -1, 3, -3];

  static double desvioDe(int posicao) => desvios[posicao % desvios.length];

  static const _lombada = 12.0;

  /// Os cantos: pequenos do lado da lombada, redondos do outro.
  static const _cantos = BorderRadius.horizontal(
    left: Radius.circular(4),
    right: Radius.circular(12),
  );

  /// As duas linhas das folhas, contadas de baixo.
  static const _folhas = [3.5, 7.0];

  static const _nome = TextStyle(
    fontFamily: Letra.familia,
    fontSize: 17,
    fontWeight: FontWeight.w700,
    height: Letra.alturaNormal,
    letterSpacing: -0.2,
    color: Cor.texto,
  );

  @override
  Widget build(BuildContext context) {
    final estado = this.estado;
    return Transform.translate(
      offset: Offset(desvio, 0),
      child: Tocavel(
        onTap: onTap,
        rotulo: estado == null ? nome : '$nome, $estado',
        child: Container(
          constraints: BoxConstraints(minHeight: tamanho.altura),
          decoration: const BoxDecoration(
            color: CorExtra.branco,
            borderRadius: _cantos,
            boxShadow: Sombra.suave,
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              for (final baixo in _folhas)
                Positioned(
                  left: _lombada,
                  right: 0,
                  bottom: baixo,
                  child: const SizedBox(
                    height: 1,
                    child: ColoredBox(color: Cor.linha),
                  ),
                ),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(
                      width: _lombada,
                      child: ColoredBox(color: Cor.verde),
                    ),
                    const SizedBox(width: 15),
                    SizedBox(
                      width: tamanho.imagem,
                      child: Center(
                        child: bandeira
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: Imagem(
                                  imagem,
                                  largura: tamanho.imagem * 0.88,
                                  altura: tamanho.imagem * 0.6,
                                  ajuste: BoxFit.cover,
                                ),
                              )
                            : Imagem(
                                imagem,
                                largura: tamanho.imagem,
                                altura: tamanho.imagem,
                                reduzir: true,
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(nome, style: _nome),
                        ),
                      ),
                    ),
                    if (estado != null)
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Center(
                          child: Text(
                            estado,
                            style: Letra.corpo.copyWith(
                              fontSize: 16,
                              fontWeight: destaque
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: destaque ? Cor.verde : Cor.textoSecundario,
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(width: 16),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A altura de um caderno e o tamanho da sua imagem, conforme o ecrã.
enum TamanhoCaderno {
  pilha(49, 34),
  inicio(54, 38),
  jogar(58, 44);

  const TamanhoCaderno(this.altura, this.imagem);

  final double altura;
  final double imagem;
}
