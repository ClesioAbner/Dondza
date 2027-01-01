import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../cores_tema.dart';
import '../movimento.dart';
import 'tocavel.dart';

/// Interruptor de 48 × 28 (Definições: «Notificações»). Ligado: verde com o
/// círculo branco à direita; desligado: cinzento com o círculo à esquerda.
/// O leitor de ecrã lê «Ligado» ou «Desligado», não só a cor.
class Interruptor extends StatelessWidget {
  const Interruptor({
    super.key,
    required this.ligado,
    required this.onChanged,
    required this.rotulo,
    this.sobreCartao = false,
  });

  /// Dentro de um cartão verde: o ligado é mais claro, para se ver.
  final bool sobreCartao;

  final bool ligado;

  /// `null` desliga o toque.
  final ValueChanged<bool>? onChanged;

  /// O que o interruptor liga (ex.: «Notificações»).
  final String rotulo;

  static const _largura = 48.0;
  static const _altura = 28.0;
  static const _margem = 3.0;
  static const _circulo = 22.0;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    return Semantics(
      toggled: ligado,
      child: Tocavel(
        onTap: onChanged == null ? null : () => onChanged(!ligado),
        rotulo: '$rotulo, ${ligado ? 'Ligado' : 'Desligado'}',
        // O alvo de toque tem 48 de altura; o desenho, 28.
        child: SizedBox(
          height: 48,
          child: Center(
            child: AnimatedContainer(
              duration: context.semMovimento
                  ? Duration.zero
                  : Movimento.interruptor,
              width: _largura,
              height: _altura,
              padding: const EdgeInsets.all(_margem),
              alignment: ligado ? Alignment.centerRight : Alignment.centerLeft,
              decoration: BoxDecoration(
                color: switch ((ligado, sobreCartao)) {
                  (true, true) => context.cores.interruptorCartao,
                  (true, false) => context.cores.verdeCheio,
                  (false, true) => CorExtra.brancoTrilho,
                  (false, false) => context.cores.contorno,
                },
                borderRadius: BorderRadius.circular(_altura / 2),
              ),
              child: const SizedBox.square(
                dimension: _circulo,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: CorExtra.branco,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
