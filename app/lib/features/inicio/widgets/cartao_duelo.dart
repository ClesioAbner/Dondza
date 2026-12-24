import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/imagens.dart';
import '../../../design/design.dart';

/// Cartão verde-escuro «Duelo de bandeiras», com 4 bandeiras sobrepostas.
class CartaoDuelo extends StatelessWidget {
  const CartaoDuelo({super.key, required this.onTap});

  final VoidCallback onTap;

  static const _altura = 76.0;

  /// Moçambique, Brasil, Japão, África do Sul (a ordem do HTML).
  static const _bandeiras = ['mz', 'br', 'jp', 'za'];

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      rotulo: 'Duelo de bandeiras. 4 amigos, 8 rondas.',
      child: Container(
        // Altura mínima: com a letra grande do sistema o texto cresce.
        constraints: const BoxConstraints(minHeight: _altura),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: CorExtra.verdeNoite,
          borderRadius: BorderRadius.circular(Raio.cartaoEscuro),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Duelo de bandeiras',
                    style: Letra.botao.copyWith(color: CorExtra.branco),
                  ),
                  Text(
                    '4 amigos, 8 rondas',
                    style: Letra.pequena.copyWith(
                      fontWeight: FontWeight.w400,
                      color: CorExtra.verdeClaro,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            const _Bandeiras(_bandeiras),
          ],
        ),
      ),
    );
  }
}

/// Bandeiras de 40 × 30, cada uma 12 dp por cima da anterior.
class _Bandeiras extends StatelessWidget {
  const _Bandeiras(this.codigos);

  final List<String> codigos;

  static const _largura = 40.0;
  static const _altura = 30.0;
  static const _passo = _largura - 12;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _largura + _passo * (codigos.length - 1),
      height: _altura,
      child: Stack(
        children: [
          for (final (i, codigo) in codigos.indexed)
            Positioned(
              left: _passo * i,
              child: Container(
                width: _largura,
                height: _altura,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: Sombra.anelBranco,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: SvgPicture.asset(
                    Imagens.file('fl_$codigo.svg'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
