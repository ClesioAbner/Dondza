/// Animações do design novo. O `tokens.json` do fluxo não tem movimento:
/// os valores são os `@keyframes` dos HTML (`.in`, `.grow`, `.float`).
///
/// Com o movimento reduzido do sistema, nada se mexe e o widget aparece
/// logo no estado final.
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';

abstract final class Movimento {
  /// `cubic-bezier(.2,.8,.2,1)`, a curva de todas as entradas.
  static const curva = Cubic(0.2, 0.8, 0.2, 1);

  /// `.in`: sobe 16 dp e aparece em 0,55 s.
  static const entrada = Duration(milliseconds: 550);
  static const subidaEntrada = 16.0;

  /// `.grow`: uma barra enche da esquerda em 1 s, depois de 0,2 s.
  static const encher = Duration(seconds: 1);
  static const atrasoEncher = Duration(milliseconds: 200);

  /// `.float`: sobe 8 dp e volta, em 3 s (1,5 s para cada lado).
  static const flutuar = Duration(milliseconds: 1500);
  static const subidaFlutuar = 8.0;
}

extension MovimentoContexto on BuildContext {
  /// `true` quando o sistema pede menos movimento.
  bool get semMovimento => MediaQuery.maybeDisableAnimationsOf(this) ?? false;
}

extension EfeitosMovimento on Widget {
  /// `.in`: aparece a subir, depois de [atraso] (o `--d` dos HTML).
  Widget entrar(BuildContext context, {Duration atraso = Duration.zero}) {
    if (context.semMovimento) return this;
    return animate(delay: atraso)
        .fadeIn(duration: Movimento.entrada, curve: Movimento.curva)
        .moveY(
          begin: Movimento.subidaEntrada,
          end: 0,
          duration: Movimento.entrada,
          curve: Movimento.curva,
        );
  }

  /// `.grow`: enche da esquerda para a direita.
  Widget encher(BuildContext context) {
    if (context.semMovimento) return this;
    return animate(delay: Movimento.atrasoEncher).scaleX(
      begin: 0,
      end: 1,
      alignment: Alignment.centerLeft,
      duration: Movimento.encher,
      curve: Movimento.curva,
    );
  }

  /// `.float`: flutua sem parar (a mascote).
  Widget flutuar(BuildContext context) {
    if (context.semMovimento) return this;
    return animate(onPlay: (controller) => controller.repeat(reverse: true))
        .moveY(
          begin: 0,
          end: -Movimento.subidaFlutuar,
          duration: Movimento.flutuar,
          curve: Curves.easeInOut,
        );
  }
}
