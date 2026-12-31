import 'package:flutter/widgets.dart';

import '../cores_tema.dart';
import '../medidas.dart';
import '../movimento.dart';

/// Um ecrã (ou parte dele) a carregar. Diz «A carregar» ao leitor de ecrã e
/// dá às peças [Esqueleto] lá dentro um só brilho, que passa por todas ao
/// mesmo tempo (o `.sk` dos HTML). Sem movimento, as peças ficam paradas.
///
/// O que não depende dos dados (o topo, os títulos, os botões fixos) pode
/// ficar dentro da zona: continua a ler-se e a tocar-se.
class ZonaEsqueleto extends StatefulWidget {
  const ZonaEsqueleto({super.key, required this.child});

  final Widget child;

  @override
  State<ZonaEsqueleto> createState() => _EstadoZonaEsqueleto();
}

class _EstadoZonaEsqueleto extends State<ZonaEsqueleto>
    with SingleTickerProviderStateMixin {
  late final _brilho = AnimationController(
    vsync: this,
    duration: Movimento.brilho,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.semMovimento) {
      _brilho.stop();
    } else if (!_brilho.isAnimating) {
      _brilho.repeat();
    }
  }

  @override
  void dispose() {
    _brilho.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // O que fica a sério (a seta, o título) continua com o seu nó: não se
    // junta ao «A carregar».
    return Semantics(
      label: 'A carregar',
      container: true,
      explicitChildNodes: true,
      child: _Brilho(
        fase: context.semMovimento ? null : _brilho,
        child: widget.child,
      ),
    );
  }
}

/// Passa a fase do brilho às peças, sem as reconstruir a cada imagem: cada
/// uma ouve a fase sozinha.
class _Brilho extends InheritedWidget {
  const _Brilho({required this.fase, required super.child});

  /// `null`: parado.
  final Animation<double>? fase;

  @override
  bool updateShouldNotify(_Brilho antigo) => fase != antigo.fase;
}

/// Uma peça cinzenta no lugar do que ainda está a carregar: um texto, uma
/// imagem, um botão. Dentro de uma [ZonaEsqueleto], com o brilho a passar.
class Esqueleto extends StatelessWidget {
  const Esqueleto({
    super.key,
    this.largura,
    required this.altura,
    required this.raio,
    this.realce = false,
  });

  /// Uma linha de texto: cantos redondos de ponta a ponta.
  const Esqueleto.linha({super.key, this.largura, this.altura = 14})
    : raio = altura / 2,
      realce = false;

  /// Uma foto ou um avatar redondo.
  const Esqueleto.circulo(double lado, {super.key})
    : largura = lado,
      altura = lado,
      raio = lado / 2,
      realce = false;

  /// Um botão de largura toda (o [Botao] principal).
  const Esqueleto.botao({super.key})
    : largura = null,
      altura = Altura.botao,
      raio = Raio.botao,
      realce = false;

  /// A largura da [i]-ésima linha de uma lista: umas mais compridas do que
  /// outras, como os nomes a sério.
  static double larguraDe(int i) => _larguras[i % _larguras.length];
  static const _larguras = [150.0, 112.0, 168.0, 128.0, 96.0, 140.0];

  /// `null` ocupa a largura toda.
  final double? largura;
  final double altura;
  final double raio;

  /// Sobre um fundo quase da cor do esqueleto (o mar do mapa), a peça vai
  /// no tom do brilho para se ver.
  final bool realce;

  @override
  Widget build(BuildContext context) {
    final fase = context.dependOnInheritedWidgetOfExactType<_Brilho>()?.fase;
    final cores = context.cores;
    final forma = BorderRadius.circular(raio);
    final (base, brilho) = realce
        ? (cores.brilhoEsqueleto, cores.cartao)
        : (cores.esqueleto, cores.brilhoEsqueleto);
    if (fase == null) {
      return Container(
        width: largura,
        height: altura,
        decoration: BoxDecoration(borderRadius: forma, color: base),
      );
    }
    return AnimatedBuilder(
      animation: fase,
      builder: (context, _) => Container(
        width: largura,
        height: altura,
        decoration: BoxDecoration(
          borderRadius: forma,
          gradient: LinearGradient(
            // A imagem do gradiente tem o dobro da largura
            // (`background-size:200%`) e passa da esquerda para a direita.
            begin: Alignment.centerLeft,
            end: const Alignment(3, 0),
            colors: [base, brilho, base],
            stops: const [0.4, 0.5, 0.6],
            transform: _Deslizar(fase.value),
          ),
        ),
      ),
    );
  }
}

/// Leva o gradiente de uma largura à esquerda até uma à direita.
class _Deslizar extends GradientTransform {
  const _Deslizar(this.fase);

  final double fase;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * (2 * fase - 1), 0, 0);
}
