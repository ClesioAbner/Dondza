import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../cores_tema.dart';
import '../medidas.dart';

/// As respostas em traços: um traço por pergunta, verde as certas, laranja
/// as falhadas e cinzento o que falta (até [total]). Com mais de
/// [maximoTracos] perguntas, uma barra só com as mesmas partes.
///
/// É só desenho: quem o usa diz os números por escrito («6 certas»), para
/// o estado nunca ficar só na cor.
class TracosRespostas extends StatelessWidget {
  const TracosRespostas({
    super.key,
    required this.certas,
    required this.falhadas,
    required this.total,
    this.altura = 12,
    this.intervalo = 5,
  });

  final int certas;
  final int falhadas;

  /// Quantos traços ao todo (a meta, ou as respostas se passaram dela).
  final int total;
  final double altura;
  final double intervalo;

  static const maximoTracos = 10;

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;
    final total = this.total < certas + falhadas
        ? certas + falhadas
        : this.total;
    final partes = <(int, Color)>[
      (certas, cores.verde),
      (falhadas, Cor.laranja),
      (total - certas - falhadas, cores.apagado),
    ];
    if (total > maximoTracos) {
      return ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Raio.pilula),
          child: Row(
            children: [
              for (final (n, cor) in partes)
                if (n > 0)
                  Expanded(
                    flex: n,
                    child: ColoredBox(
                      color: cor,
                      child: SizedBox(height: altura),
                    ),
                  ),
            ],
          ),
        ),
      );
    }
    final tracos = [for (final (n, cor) in partes) ...List.filled(n, cor)];
    return ExcludeSemantics(
      child: Row(
        children: [
          for (final (i, cor) in tracos.indexed) ...[
            if (i > 0) SizedBox(width: intervalo),
            Expanded(
              child: _Traco(cor: cor, altura: altura),
            ),
          ],
        ],
      ),
    );
  }
}

class _Traco extends StatelessWidget {
  const _Traco({required this.cor, required this.altura});

  final Color cor;
  final double altura;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: altura,
      decoration: BoxDecoration(
        color: cor,
        borderRadius: BorderRadius.circular(Raio.pilula),
      ),
    );
  }
}
