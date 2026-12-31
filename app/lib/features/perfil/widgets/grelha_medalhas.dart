import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import '../domain/numeros_perfil.dart';

/// Cinzento: tira a cor da imagem de uma medalha que ainda falta (aqui e
/// no Perfil).
const semCorMedalha = ColorFilter.matrix([
  0.33, 0.33, 0.33, 0, 0, //
  0.33, 0.33, 0.33, 0, 0, //
  0.33, 0.33, 0.33, 0, 0, //
  0, 0, 0, 0.5, 0, //
]);

/// As medalhas em três colunas, num cartão branco (Medalhas). As que faltam
/// ficam desbotadas, com o cadeado e o que é preciso fazer: o estado nunca
/// se vê só pela cor.
class GrelhaMedalhas extends StatelessWidget {
  const GrelhaMedalhas(this.medalhas, {super.key});

  final List<Medalha> medalhas;

  static const _colunas = 3;
  static const _espaco = 8.0;

  @override
  Widget build(BuildContext context) {
    return Cartao(
      sombra: Sombra.suave,
      padding: const EdgeInsets.fromLTRB(10, 16, 10, 8),
      child: Column(
        children: [
          for (var i = 0; i < medalhas.length; i += _colunas)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var c = 0; c < _colunas; c++) ...[
                    if (c > 0) const SizedBox(width: _espaco),
                    Expanded(
                      child: i + c < medalhas.length
                          ? _Medalha(medalhas[i + c])
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// A imagem de 56, o nome e, se falta, o cadeado e «Joga 30 dias seguidos».
class _Medalha extends StatelessWidget {
  const _Medalha(this.medalha);

  final Medalha medalha;

  static const _imagem = 56.0;
  static const _cadeado = 22.0;

  @override
  Widget build(BuildContext context) {
    final ganha = medalha.ganha;
    final imagem = Imagem(medalha.imagem, largura: _imagem, altura: _imagem);
    return Semantics(
      label: ganha
          ? '${medalha.nome}, ganha'
          : '${medalha.nome}, por ganhar: ${medalha.como}',
      excludeSemantics: true,
      child: Column(
        children: [
          SizedBox.square(
            dimension: _imagem,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                if (ganha)
                  imagem
                else
                  ColorFiltered(colorFilter: semCorMedalha, child: imagem),
                if (!ganha)
                  Positioned(
                    right: -4,
                    bottom: -4,
                    child: Container(
                      width: _cadeado,
                      height: _cadeado,
                      decoration: BoxDecoration(
                        color: context.cores.cartao,
                        shape: BoxShape.circle,
                        boxShadow: Sombra.suave,
                      ),
                      alignment: Alignment.center,
                      child: Icone(
                        Icones.cadeado,
                        cor: context.cores.textoSecundario,
                        tamanho: 13,
                        espessura: 2.4,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            medalha.nome,
            textAlign: TextAlign.center,
            style: context.letra.botao.copyWith(
              fontSize: 15,
              color: ganha
                  ? context.cores.texto
                  : context.cores.textoSecundario,
            ),
          ),
          if (!ganha) ...[
            const SizedBox(height: 2),
            Text(
              medalha.como,
              textAlign: TextAlign.center,
              style: context.letra.pequena.copyWith(height: 1.3),
            ),
          ],
        ],
      ),
    );
  }
}

/// A [GrelhaMedalhas] a carregar: o mesmo cartão, com [linhas] linhas de
/// três medalhas (a imagem e o nome) em cinzento.
class EsqueletoGrelhaMedalhas extends StatelessWidget {
  const EsqueletoGrelhaMedalhas({super.key, this.linhas = 2});

  final int linhas;

  @override
  Widget build(BuildContext context) {
    return Cartao(
      sombra: Sombra.suave,
      padding: const EdgeInsets.fromLTRB(10, 16, 10, 8),
      child: Column(
        children: [
          for (var i = 0; i < linhas; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  for (var c = 0; c < GrelhaMedalhas._colunas; c++) ...[
                    if (c > 0) const SizedBox(width: GrelhaMedalhas._espaco),
                    const Expanded(
                      child: Column(
                        children: [
                          Esqueleto.circulo(_Medalha._imagem),
                          SizedBox(height: 10),
                          Esqueleto.linha(largura: 60, altura: 12),
                          SizedBox(height: 6),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
