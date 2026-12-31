import 'package:flutter/widgets.dart';

import '../../../design/design.dart';

/// A pílula branca da Volta ao mundo: «Mapa» no canto do topo, ou
/// «Passaporte» com a capa ao lado de «Resto do mundo».
class PilulaVolta extends StatelessWidget {
  const PilulaVolta(
    this.texto, {
    super.key,
    required this.onTap,
    this.passaporte = false,
  });

  final String texto;
  final VoidCallback onTap;

  /// Com a capa do passaporte à esquerda e o texto escuro.
  final bool passaporte;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      rotulo: texto,
      child: Container(
        constraints: const BoxConstraints(minHeight: Altura.toque),
        padding: EdgeInsets.fromLTRB(passaporte ? 10 : 18, 6, 18, 6),
        decoration: BoxDecoration(
          color: context.cores.cartao,
          borderRadius: BorderRadius.circular(Raio.cartao),
          boxShadow: Sombra.suave,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (passaporte) ...[
              const CapaPassaporte(lado: 26),
              const SizedBox(width: 10),
            ],
            Text(
              texto,
              style: context.letra.destaque.copyWith(
                fontSize: 17,
                color: passaporte ? context.cores.texto : context.cores.verde,
              ),
            ),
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
        color: context.cores.verdeCheio,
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
