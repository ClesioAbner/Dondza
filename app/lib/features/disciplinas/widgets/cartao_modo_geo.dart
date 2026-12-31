import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../design/design.dart';

/// Cartão de um jogo de Geografia (D_geo): a arte em cima, o nome e o
/// detalhe em baixo. Sem [detalhe] (ainda a carregar), uma linha cinzenta.
class CartaoModoGeo extends StatelessWidget {
  const CartaoModoGeo({
    super.key,
    required this.titulo,
    required this.detalhe,
    required this.arte,
    required this.onTap,
  });

  final String titulo;
  final String? detalhe;
  final Widget arte;
  final VoidCallback onTap;

  static const _altura = 176.0;
  static const _alturaArte = 92.0;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      rotulo: [titulo, ?detalhe].join('. '),
      // Altura mínima: com a letra grande, o texto cresce sem transbordar.
      child: Container(
        constraints: const BoxConstraints(minHeight: _altura),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: context.cores.cartao,
          borderRadius: BorderRadius.circular(Raio.cartaoFoto),
          boxShadow: Sombra.cartao,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              height: _alturaArte,
              width: double.infinity,
              child: Center(child: arte),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: context.letra.seccao.copyWith(fontSize: 14),
                ),
                if (detalhe case final detalhe?)
                  Text(detalhe, style: context.letra.legenda)
                else
                  const Padding(
                    padding: EdgeInsets.only(top: 5),
                    child: Esqueleto.linha(largura: 64, altura: 11),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Angola, Moçambique e Brasil em leque (Que bandeira é?).
class ArteBandeirasEmpilhadas extends StatelessWidget {
  const ArteBandeirasEmpilhadas({super.key});

  static const _bandeiras = [('ao', -10.0), ('mz', 0.0), ('br', 10.0)];
  static const _largura = 64.0;
  static const _altura = 48.0;

  /// `margin-left: -34px`.
  static const _passo = _largura - 34;

  static const _sombra = [
    BoxShadow(color: CorExtra.branco, spreadRadius: 3),
    BoxShadow(
      color: CorExtra.sombraBandeira,
      offset: Offset(0, 4),
      blurRadius: 10,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _largura + _passo * (_bandeiras.length - 1),
      height: _altura,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final (i, (codigo, graus)) in _bandeiras.indexed)
            Positioned(
              left: _passo * i,
              child: Transform.rotate(
                angle: graus * math.pi / 180,
                child: Bandeira(
                  codigo,
                  largura: _largura,
                  altura: _altura,
                  raio: 8,
                  anel: _sombra,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Japão, Quénia, Portugal e Índia numa grelha de 2 (Toca na certa).
class ArteGrelhaBandeiras extends StatelessWidget {
  const ArteGrelhaBandeiras({super.key});

  static const _bandeiras = [
    ['jp', 'ke'],
    ['pt', 'in'],
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, linha) in _bandeiras.indexed) ...[
          if (i > 0) const SizedBox(height: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (j, codigo) in linha.indexed) ...[
                if (j > 0) const SizedBox(width: 6),
                Bandeira(
                  codigo,
                  largura: 52,
                  altura: 39,
                  anel: Bandeira.contornoFino,
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}
