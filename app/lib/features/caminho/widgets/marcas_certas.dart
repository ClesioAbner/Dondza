import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';

/// As 10 marcas do resultado de um passo, com o traço «passas com 7» entre
/// a 7.ª e a 8.ª. As [certas] primeiras ficam acesas.
class MarcasCertas extends StatelessWidget {
  const MarcasCertas({
    super.key,
    required this.certas,
    required this.total,
    required this.paraPassar,
    required this.acesa,
    required this.apagada,
    required this.texto,
  });

  final int certas;
  final int total;

  /// As certas que passam: o traço fica depois desta marca.
  final int paraPassar;

  /// A cor das marcas das certas.
  final Color acesa;

  /// A cor das outras.
  final Color apagada;

  /// A cor do traço e de «passas com 7».
  final Color texto;

  static const _altura = 10.0;
  static const _entre = 5.0;
  static const _traco = 20.0;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$certas certas em $total. Passas com $paraPassar.',
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, limites) {
            final largura = limites.maxWidth;
            final marca = (largura - _entre * (total - 1)) / total;
            // O traço fica no meio do espaço entre a 7.ª e a 8.ª marca.
            final x = paraPassar * marca + (paraPassar - 0.5) * _entre;
            return SizedBox(
              height: _traco + 26,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: (_traco - _altura) / 2,
                    child: Row(
                      children: [
                        for (var i = 0; i < total; i++) ...[
                          if (i > 0) const SizedBox(width: _entre),
                          Expanded(
                            child: Container(
                              height: _altura,
                              decoration: BoxDecoration(
                                color: i < certas ? acesa : apagada,
                                borderRadius: BorderRadius.circular(
                                  _altura / 2,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Positioned(
                    left: x - 1,
                    top: 0,
                    child: Container(width: 2, height: _traco, color: texto),
                  ),
                  Positioned(
                    left: x - 60,
                    width: 120,
                    top: _traco + 4,
                    child: Text(
                      'passas com $paraPassar',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: Letra.familia,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        height: Letra.alturaNormal,
                        color: texto,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
