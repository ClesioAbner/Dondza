import 'package:flutter/widgets.dart';

import '../../../design/design.dart';

/// O passaporte no canto da Volta ao mundo: a capa verde com o globo e o
/// total de carimbos. Abre o passaporte.
class PilulaPassaporte extends StatelessWidget {
  const PilulaPassaporte({
    super.key,
    required this.carimbos,
    required this.onTap,
  });

  final int carimbos;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      rotulo: 'Passaporte, $carimbos carimbos',
      child: Container(
        height: Altura.toque,
        padding: const EdgeInsets.fromLTRB(10, 0, 14, 0),
        decoration: BoxDecoration(
          color: CorExtra.branco,
          borderRadius: BorderRadius.circular(Raio.cartao),
          boxShadow: Sombra.suave,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CapaPassaporte(),
            const SizedBox(width: 10),
            Text('$carimbos', style: Letra.destaque.copyWith(fontSize: 18)),
          ],
        ),
      ),
    );
  }
}

/// A capa do passaporte: um quadrado verde com o globo e a fita laranja.
class CapaPassaporte extends StatelessWidget {
  const CapaPassaporte({super.key, this.lado = 30});

  final double lado;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: lado,
      height: lado,
      decoration: BoxDecoration(
        color: Cor.verde,
        borderRadius: BorderRadius.circular(lado / 5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icone(Icones.globo, cor: CorExtra.branco, tamanho: lado * 0.55),
          SizedBox(height: lado * 0.06),
          Container(
            width: lado * 0.4,
            height: lado * 0.07,
            decoration: BoxDecoration(
              color: Cor.laranja,
              borderRadius: BorderRadius.circular(Raio.pilula),
            ),
          ),
        ],
      ),
    );
  }
}
