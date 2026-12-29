import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../domain/sala.dart';

/// «Quantos jogam?»: 2, 4, 6, 8 ou 10, lado a lado. Os números menores do
/// que as pessoas já sentadas ficam apagados; quem não manda na sala só vê
/// a escolha ([onEscolher] `null`).
class EscolhaLugares extends StatelessWidget {
  const EscolhaLugares({super.key, required this.sala, this.onEscolher});

  final Sala sala;
  final ValueChanged<int>? onEscolher;

  static const _entre = 8.0;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: const Text('Quantos jogam?', style: Letra.titulo),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final (i, n) in Sala.opcoesLugares.indexed) ...[
              if (i > 0) const SizedBox(width: _entre),
              Expanded(
                child: _Numero(
                  n,
                  escolhido: n == sala.lugares,
                  activo: sala.cabe(n),
                  onTap: onEscolher == null ? null : () => onEscolher!(n),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _Numero extends StatelessWidget {
  const _Numero(
    this.numero, {
    required this.escolhido,
    required this.activo,
    required this.onTap,
  });

  final int numero;
  final bool escolhido;

  /// Cabem lá as pessoas sentadas.
  final bool activo;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final podeTocar = activo && !escolhido && onTap != null;
    return Tocavel(
      onTap: podeTocar ? onTap : null,
      escolhido: escolhido,
      rotulo: '$numero lugares',
      child: Opacity(
        opacity: activo ? 1 : 0.4,
        child: Container(
          height: Altura.toque,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: escolhido ? Cor.verde : CorExtra.branco,
            borderRadius: BorderRadius.circular(Raio.campo),
            border: escolhido
                ? null
                : Border.all(color: CorExtra.contorno, width: 1.5),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$numero',
              style: Letra.titulo.copyWith(
                color: escolhido ? CorExtra.branco : Cor.texto,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
