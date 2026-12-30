import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';

import '../../../design/design.dart';

/// A caixa verde-clara com a imagem da pergunta (bandeira, mapa ou
/// monumento): 176 de altura e a imagem a 150, com sombra.
class ImagemPergunta extends StatelessWidget {
  const ImagemPergunta(this.ficheiro, {super.key});

  final String ficheiro;

  static const _altura = 176.0;
  static const _alturaImagem = 150.0;
  static const _larguraMaxima = 240.0;

  @override
  Widget build(BuildContext context) {
    final imagem = Imagem(ficheiro, altura: _alturaImagem);
    return Semantics(
      image: true,
      label: 'Imagem da pergunta',
      child: Container(
        height: _altura,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.cores.superficie,
          borderRadius: BorderRadius.circular(Raio.cartaoFoto),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: _larguraMaxima,
            maxHeight: _alturaImagem,
          ),
          child: _SombraDaForma(child: imagem),
        ),
      ),
    );
  }
}

/// `filter: drop-shadow(0 4px 8px #1F2A2226)`: a sombra segue a forma da
/// imagem (o contorno do mapa), não o rectângulo. É uma cópia da imagem,
/// pintada da cor da sombra, desfocada e 4 dp mais abaixo.
class _SombraDaForma extends StatelessWidget {
  const _SombraDaForma({required this.child});

  final Widget child;

  /// O raio de 8 do CSS é o dobro do sigma do desfoque.
  static const _sigma = 4.0;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Transform.translate(
          offset: const Offset(0, 4),
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: _sigma, sigmaY: _sigma),
            child: ColorFiltered(
              colorFilter: const ColorFilter.mode(
                CorExtra.sombraImagem,
                BlendMode.srcIn,
              ),
              child: child,
            ),
          ),
        ),
        child,
      ],
    );
  }
}
