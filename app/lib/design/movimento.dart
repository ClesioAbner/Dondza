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

  /// `.pop`: de 60 % a 100 % em 0,6 s, `cubic-bezier(.2,.9,.3,1.4)`.
  static const surgir = Duration(milliseconds: 600);
  static const escalaSurgir = 0.6;
  static const curvaRessalto = Cubic(0.2, 0.9, 0.3, 1.4);

  /// `.zoom`: de 108 % a 100 % em 1,6 s.
  static const zoom = Duration(milliseconds: 1600);
  static const escalaZoom = 1.08;

  /// `.spin`: uma volta em 1,4 s.
  static const rodar = Duration(milliseconds: 1400);

  /// A Capa troca de foto a cada 4 s, com 0,8 s de passagem (`@keyframes cv`
  /// de 20 s para 5 fotos).
  static const fotoCapa = Duration(seconds: 4);
  static const passagemFoto = Duration(milliseconds: 800);

  /// `.float`: sobe 8 dp e volta, em 3 s (1,5 s para cada lado).
  static const flutuar = Duration(milliseconds: 1500);
  static const subidaFlutuar = 8.0;

  /// `.sk`: o brilho do esqueleto passa em 1,3 s.
  static const brilho = Duration(milliseconds: 1300);

  /// `.halo`: o anel laranja do nó em curso alarga em 1,6 s.
  static const halo = Duration(milliseconds: 1600);

  /// `.walk`: cada passo da mascote demora 0,34 s.
  static const passo = Duration(milliseconds: 340);

  /// A mascote leva 1,6 s de um nó ao seguinte (T1: «A caminhar…»).
  static const caminhar = Duration(milliseconds: 1600);

  /// `.ring`: o anel do Progresso enche em 1,2 s, depois de 0,2 s.
  static const anel = Duration(milliseconds: 1200);
  static const atrasoAnel = Duration(milliseconds: 200);

  /// O círculo do interruptor a mudar de lado (os HTML são estáticos: o
  /// tempo do interruptor do Android).
  static const interruptor = Duration(milliseconds: 200);

  /// A aba do menu desliza para o separador escolhido.
  static const menu = Duration(milliseconds: 220);

  /// O Dondo troca de pose em 220 ms (`DondoReaccao`).
  static const pose = Duration(milliseconds: 220);

  /// Ao fim de 30 s sem tocar no ecrã, o Dondo adormece.
  static const adormecer = Duration(seconds: 30);

  /// O desenho do quadro escreve-se da esquerda para a direita em 900 ms.
  static const escreverQuadro = Duration(milliseconds: 900);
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

  /// `.pop`: cresce de 60 % e aparece, com um pequeno ressalto.
  Widget surgir(BuildContext context, {Duration atraso = Duration.zero}) {
    if (context.semMovimento) return this;
    return animate(delay: atraso)
        .fadeIn(duration: Movimento.surgir, curve: Movimento.curvaRessalto)
        .scaleXY(
          begin: Movimento.escalaSurgir,
          end: 1,
          duration: Movimento.surgir,
          curve: Movimento.curvaRessalto,
        );
  }

  /// `.zoom`: uma foto que se afasta devagar de 108 % para 100 %.
  Widget aproximar(BuildContext context) {
    if (context.semMovimento) return this;
    return animate().scaleXY(
      begin: Movimento.escalaZoom,
      end: 1,
      duration: Movimento.zoom,
      curve: Movimento.curva,
    );
  }

  /// `.spin`: roda sem parar (o anel do APreparar).
  Widget rodar(BuildContext context) {
    if (context.semMovimento) return this;
    return animate(onPlay: (controller) => controller.repeat())
        .rotate(begin: 0, end: 1, duration: Movimento.rodar);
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
