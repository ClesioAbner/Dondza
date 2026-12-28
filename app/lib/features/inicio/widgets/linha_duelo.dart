import 'package:flutter/widgets.dart';

import '../../../design/design.dart';

/// A linha branca «Duelo de bandeiras» do Início, com 4 bandeiras lado a
/// lado.
class LinhaDuelo extends StatelessWidget {
  const LinhaDuelo({super.key, required this.onTap});

  final VoidCallback onTap;

  static const _altura = 54.0;

  /// Moçambique, Brasil, Japão, África do Sul.
  static const _bandeiras = ['mz', 'br', 'jp', 'za'];

  static const _titulo = TextStyle(
    fontFamily: Letra.familia,
    fontSize: 17,
    fontWeight: FontWeight.w800,
    height: Letra.alturaNormal,
    letterSpacing: -0.5,
    color: Cor.texto,
  );

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      rotulo: 'Duelo de bandeiras',
      child: Container(
        constraints: const BoxConstraints(minHeight: _altura),
        padding: const EdgeInsets.fromLTRB(20, 8, 18, 8),
        decoration: BoxDecoration(
          color: CorExtra.branco,
          borderRadius: BorderRadius.circular(Raio.cartaoEscuro),
          boxShadow: Sombra.cartao,
        ),
        child: Row(
          children: [
            const Expanded(child: Text('Duelo de bandeiras', style: _titulo)),
            const SizedBox(width: 6),
            for (final (i, codigo) in _bandeiras.indexed) ...[
              if (i > 0) const SizedBox(width: 4),
              Bandeira(
                codigo,
                largura: 36,
                altura: 27,
                raio: 4,
                anel: Bandeira.contornoFino,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
