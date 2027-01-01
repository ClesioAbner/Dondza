import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';

/// Os números de Apagar a conta, dois a dois: «10 passos feitos».
class GrelhaNumeros extends StatelessWidget {
  const GrelhaNumeros(this.numeros, {super.key});

  /// O número e o que conta («passos feitos»).
  final List<(int, String)> numeros;

  static const _intervalo = 10.0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < numeros.length; i += 2) ...[
          if (i > 0) const SizedBox(height: _intervalo),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _Numero(numeros[i])),
                const SizedBox(width: _intervalo),
                Expanded(
                  child: i + 1 < numeros.length
                      ? _Numero(numeros[i + 1])
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Numero extends StatelessWidget {
  const _Numero(this.numero);

  final (int, String) numero;

  @override
  Widget build(BuildContext context) {
    final (valor, nome) = numero;
    final cores = context.cores;
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 16),
        decoration: BoxDecoration(
          color: cores.cartao,
          borderRadius: BorderRadius.circular(Raio.cartaoEscuro),
          border: Border.all(color: cores.contornoBloco),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$valor',
              style: context.letra.pergunta.copyWith(
                fontSize: 36,
                height: 1.15,
                fontWeight: FontWeight.w900,
                letterSpacing: -1.5,
              ),
            ),
            Text(nome, style: context.letra.corpo.copyWith(fontSize: 17)),
          ],
        ),
      ),
    );
  }
}
