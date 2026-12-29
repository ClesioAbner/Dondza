import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../letra.dart';
import '../medidas.dart';
import 'imagem.dart';

/// O ícone da Dondza: o Dondo a acenar num quadrado laranja de cantos
/// redondos, o mesmo do ícone da app (`marca/preparar_marca.ps1`).
class IconeDondza extends StatelessWidget {
  const IconeDondza({super.key, this.tamanho = 46});

  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Dondza',
      image: true,
      child: DecoratedBox(
        decoration: const BoxDecoration(boxShadow: Sombra.suave),
        child: ClipRRect(
          // Os cantos do ícone adaptativo do Android: cerca de 22 %.
          borderRadius: BorderRadius.circular(tamanho * 0.22),
          child: Imagem(
            'marca/icone_dondza.png',
            largura: tamanho,
            altura: tamanho,
            reduzir: true,
          ),
        ),
      ),
    );
  }
}

/// A palavra «Dondza»: Nunito 800, apertada (-0,04 em).
class PalavraDondza extends StatelessWidget {
  const PalavraDondza({
    super.key,
    this.tamanho = 38,
    this.cor = CorExtra.branco,
  });

  final double tamanho;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Text(
        'Dondza',
        maxLines: 1,
        // O logo não cresce com a letra do telemóvel: é um desenho.
        textScaler: TextScaler.noScaling,
        style: Letra.titulo.copyWith(
          fontSize: tamanho,
          height: 1,
          letterSpacing: -0.04 * tamanho,
          color: cor,
        ),
      ),
    );
  }
}
