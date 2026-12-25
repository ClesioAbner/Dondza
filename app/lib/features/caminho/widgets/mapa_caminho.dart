import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../domain/caminho.dart';
import 'geometria_caminho.dart';
import 'no_caminho.dart';

/// O mapa de um nível do Caminho (T1–T3): a estrada branca com o
/// tracejado, a linha verde do que já se andou, os 6 nós e a mascote.
///
/// Com [vemDe], a mascote anda pela estrada desse nó até ao [mascote]
/// (T1: «A caminhar…») e no fim chama [onChegou]. Sem movimento (definição
/// do sistema), chega logo.
class MapaCaminho extends StatefulWidget {
  const MapaCaminho({
    super.key,
    required this.nos,
    required this.linhaAte,
    required this.onNo,
    this.mascote,
    this.vemDe,
    this.onChegou,
  });

  /// O estado de cada nó, do 1 ao ★.
  final List<EstadoNo> nos;

  /// Até que nó vai a linha verde (0: nenhuma).
  final int linhaAte;

  /// Onde está a mascote; `null` sem mascote (níveis que não são o actual).
  final int? mascote;

  /// De onde a mascote vem a andar.
  final int? vemDe;
  final VoidCallback? onChegou;

  /// Tocar num nó que se pode jogar.
  final ValueChanged<int> onNo;

  @override
  State<MapaCaminho> createState() => _EstadoMapa();
}

class _EstadoMapa extends State<MapaCaminho>
    with SingleTickerProviderStateMixin {
  late final _andar = AnimationController(
    vsync: this,
    duration: Movimento.caminhar,
  );
  var _comecou = false;

  bool get _aAndar => widget.vemDe != null && !_andar.isCompleted;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_comecou || widget.vemDe == null) return;
    _comecou = true;
    if (context.semMovimento) {
      _andar.value = 1;
      WidgetsBinding.instance.addPostFrameCallback((_) => _chegou());
    } else {
      _andar.forward().whenComplete(_chegou);
    }
  }

  void _chegou() {
    if (!mounted) return;
    setState(() {});
    widget.onChegou?.call();
  }

  @override
  void dispose() {
    _andar.dispose();
    super.dispose();
  }

  /// A distância já andada: com a mascote a andar, vai com ela.
  double _distancia() {
    final destino = GeometriaCaminho.distanciaAte(widget.linhaAte);
    final vemDe = widget.vemDe;
    if (vemDe == null) return destino;
    final inicio = GeometriaCaminho.distanciaAte(vemDe);
    return inicio +
        (destino - inicio) * Curves.easeInOut.transform(_andar.value);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _andar,
      builder: (context, _) {
        final distancia = _distancia();
        final mascote = widget.mascote;
        return SizedBox(
          width: GeometriaCaminho.largura,
          height: GeometriaCaminho.altura,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: CustomPaint(painter: _Estrada(distancia))),
              for (final (i, estado) in widget.nos.indexed) _no(i, estado),
              if (mascote != null)
                _Mascote(
                  pe: _aAndar
                      ? GeometriaCaminho.pontoEm(distancia)
                      : GeometriaCaminho.centro(mascote),
                  aAndar: _aAndar,
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _no(int i, EstadoNo estado) {
    // Enquanto a mascote anda, o nó de chegada ainda não acende.
    final visto = _aAndar && i == widget.mascote ? EstadoNo.bloqueado : estado;
    final podeJogar = !_aAndar && estado != EstadoNo.bloqueado;
    return Positioned.fromRect(
      rect: GeometriaCaminho.no(i),
      child: NoCaminho(
        no: i,
        estado: visto,
        onTap: podeJogar ? () => widget.onNo(i) : null,
      ),
    );
  }
}

/// A mascote em cima da estrada: flutua parada (`.float`) e dá passos a
/// andar (`.walk`).
class _Mascote extends StatelessWidget {
  const _Mascote({required this.pe, required this.aAndar});

  final Offset pe;
  final bool aAndar;

  /// `.walk`: a meio do passo sobe 10 e inclina 4°.
  static const _subidaPasso = 10.0;
  static const _inclinacaoPasso = -4 * 3.14159265 / 180;

  @override
  Widget build(BuildContext context) {
    Widget mascote = const Imagem(
      'masc_boa.png',
      largura: GeometriaCaminho.tamanhoMascote,
      altura: GeometriaCaminho.tamanhoMascote,
    );
    if (!context.semMovimento) {
      mascote = aAndar
          ? mascote
                .animate(
                  key: const ValueKey('passo'),
                  onPlay: (c) => c.repeat(reverse: true),
                )
                .custom(
                  duration: Movimento.passo ~/ 2,
                  curve: Curves.easeInOut,
                  builder: (_, t, filho) => Transform.translate(
                    offset: Offset(0, -_subidaPasso * t),
                    child: Transform.rotate(
                      angle: _inclinacaoPasso * t,
                      child: filho,
                    ),
                  ),
                )
          : mascote.flutuar(context);
    }
    return Positioned.fromRect(
      rect: GeometriaCaminho.mascoteEm(pe),
      child: IgnorePointer(child: mascote),
    );
  }
}

/// A estrada: branca e larga, com o tracejado cinzento e a linha verde do
/// que já se andou.
class _Estrada extends CustomPainter {
  const _Estrada(this.andado);

  /// Até onde vai a linha verde.
  final double andado;

  /// `stroke-dasharray="2 12"`: um traço de 2 a cada 14.
  static const _traco = 2.0;
  static const _passoTraco = 14.0;

  @override
  void paint(Canvas canvas, Size size) {
    final estrada = GeometriaCaminho.estrada;
    final redondo = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(
      estrada,
      Paint.from(redondo)
        ..color = CorExtra.branco
        ..strokeWidth = 30,
    );

    final medida = estrada.computeMetrics().first;
    final tracos = Path();
    for (var d = 0.0; d < medida.length; d += _passoTraco) {
      tracos.addPath(medida.extractPath(d, d + _traco), Offset.zero);
    }
    canvas.drawPath(
      tracos,
      Paint.from(redondo)
        ..color = CorExtra.contorno
        ..strokeWidth = 4,
    );

    if (andado > 0) {
      canvas.drawPath(
        GeometriaCaminho.ate(andado),
        Paint.from(redondo)
          ..color = Cor.verde
          ..strokeWidth = 8,
      );
    }
  }

  @override
  bool shouldRepaint(_Estrada antiga) => antiga.andado != andado;
}
