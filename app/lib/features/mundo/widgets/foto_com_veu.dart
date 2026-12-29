import 'package:flutter/widgets.dart';

import '../../../design/design.dart';

/// Uma fotografia de cantos redondos com o véu escuro por cima, para o
/// texto branco se ler: os cartões da Volta ao mundo (Moçambique, os
/// continentes e o cartão das Disciplinas).
class FotoComVeu extends StatelessWidget {
  const FotoComVeu({
    super.key,
    required this.foto,
    required this.child,
    this.altura,
    this.raio = Raio.cartaoGrande,
    this.veuEmCima = false,
    this.padding = const EdgeInsets.all(20),
  });

  /// O caminho em `assets/img/` ([Lugar.foto], [Etapa.capa]).
  final String foto;
  final Widget child;
  final double? altura;
  final double raio;

  /// O véu também no cimo (o cartão de Moçambique tem o título em cima e o
  /// botão em baixo); sem ele, só em baixo.
  final bool veuEmCima;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: altura,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(raio),
        boxShadow: Sombra.cartao,
      ),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          Positioned.fill(
            child: Imagem(foto, ajuste: BoxFit.cover, reduzir: true),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: veuEmCima
                      ? [
                          CorExtra.veuFoto[1],
                          CorExtra.veuFoto[2],
                          CorExtra.veuFoto[2],
                          CorExtra.veuFoto[0],
                        ]
                      : [CorExtra.veuFoto[2], CorExtra.veuFoto[1]],
                  stops: veuEmCima ? const [0, 0.35, 0.55, 1] : const [0.35, 1],
                ),
              ),
            ),
          ),
          Padding(padding: padding, child: child),
        ],
      ),
    );
  }
}
