import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../domain/caminho.dart';
import 'geometria_caminho.dart';
import 'no_caminho.dart';

/// O mapa de um nível do caminho (`2-caminho`): a estrada branca com o
/// tracejado, a linha verde até ao passo em curso, os 5 passos com o nome
/// do lado de dentro da curva, a estrela e o Dondo do lado de fora.
///
/// Com [vemDe], o Dondo anda pela estrada desse passo até ao [dondo] em
/// 1,2 s (`3-a-andar`) e no fim chama [onChegou]. Sem animações, chega
/// logo.
class MapaCaminho extends StatefulWidget {
  const MapaCaminho({
    super.key,
    required this.passos,
    required this.assuntos,
    required this.estrelaFeita,
    required this.linhaAte,
    required this.onNo,
    this.dondo,
    this.vemDe,
    this.onChegou,
    this.marcado,
  });

  /// O estado dos passos 1 a 5.
  final List<EstadoNo> passos;

  /// O nome de cada passo (vazio se ainda não está escrito).
  final List<String> assuntos;

  /// O nível está feito: a estrela acende.
  final bool estrelaFeita;

  /// Até que nó vai a linha verde (0: nenhuma; 5: a estrela).
  final int linhaAte;

  /// Onde está o Dondo (0–5); `null` sem Dondo (outro nível).
  final int? dondo;

  /// De onde o Dondo vem a andar.
  final int? vemDe;
  final VoidCallback? onChegou;

  /// O passo fechado em que se tocou (com o anel).
  final int? marcado;

  /// Tocar num nó (0–4 os passos, 5 a estrela), aberto ou fechado: o ecrã
  /// decide o que fazer.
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

  double get _t => Curves.easeInOut.transform(_andar.value);

  /// A distância já andada: com o Dondo a andar, a linha vai com ele.
  double _distancia() {
    final destino = GeometriaCaminho.distanciaAte(widget.linhaAte);
    final vemDe = widget.vemDe;
    if (vemDe == null) return destino;
    final inicio = GeometriaCaminho.distanciaAte(vemDe);
    return inicio + (destino - inicio) * _t;
  }

  /// O centro do Dondo: ao lado do passo, ou na estrada a passar de um lado
  /// para o outro enquanto anda.
  Offset _centroDondo(int no, double distancia) {
    final vemDe = widget.vemDe;
    if (!_aAndar || vemDe == null) return GeometriaCaminho.dondo(no);
    Offset lado(int i) =>
        GeometriaCaminho.dondo(i) - GeometriaCaminho.centro(i);
    return GeometriaCaminho.pontoEm(distancia) +
        Offset.lerp(lado(vemDe), lado(no), _t)!;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _andar,
      builder: (context, _) {
        final distancia = _distancia();
        final dondo = widget.dondo;
        return SizedBox(
          width: GeometriaCaminho.largura,
          height: GeometriaCaminho.altura,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomPaint(painter: _Estrada(distancia, context.cores)),
              ),
              for (final (i, estado) in widget.passos.indexed) ...[
                _nome(i, estado),
                _no(i, estado),
              ],
              _no(
                GeometriaCaminho.estrela,
                widget.estrelaFeita ? EstadoNo.feito : EstadoNo.bloqueado,
              ),
              if (dondo != null)
                _Dondo(
                  centro: _centroDondo(dondo, distancia),
                  pose: _pose(dondo),
                  aAndar: _aAndar,
                ),
            ],
          ),
        );
      },
    );
  }

  /// Acena no passo 1, festeja na estrela e explica nos outros.
  PoseDondo _pose(int no) => switch (no) {
    _ when _aAndar => PoseDondo.boa,
    0 => PoseDondo.ola,
    GeometriaCaminho.estrela => PoseDondo.festa,
    _ => PoseDondo.boa,
  };

  Widget _nome(int i, EstadoNo estado) {
    final assunto = widget.assuntos.elementAtOrNull(i) ?? '';
    final esquerda = GeometriaCaminho.aEsquerda(i);
    return Positioned.fromRect(
      rect: GeometriaCaminho.nome(i),
      // O nome já vai no rótulo da bolinha.
      child: ExcludeSemantics(
        child: Align(
          alignment: esquerda ? Alignment.centerLeft : Alignment.centerRight,
          child: Text(
            assunto,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: esquerda ? TextAlign.left : TextAlign.right,
            style: context.letra.corpo.copyWith(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: estado == EstadoNo.bloqueado
                  ? context.cores.textoApagado
                  : context.cores.texto,
            ),
          ),
        ),
      ),
    );
  }

  Widget _no(int i, EstadoNo estado) {
    // Enquanto o Dondo anda, o passo de chegada ainda não acende.
    final visto = _aAndar && i == widget.dondo ? EstadoNo.bloqueado : estado;
    final estrela = i == GeometriaCaminho.estrela;
    return Positioned.fromRect(
      rect: GeometriaCaminho.no(i),
      child: NoCaminho(
        numero: estrela ? null : i + 1,
        estado: visto,
        assunto: estrela ? '' : widget.assuntos.elementAtOrNull(i) ?? '',
        marcada: widget.marcado == i,
        onTap: _aAndar ? null : () => widget.onNo(i),
      ),
    );
  }
}

/// O Dondo ao lado do passo: flutua parado e dá passos a andar.
class _Dondo extends StatelessWidget {
  const _Dondo({
    required this.centro,
    required this.pose,
    required this.aAndar,
  });

  final Offset centro;
  final PoseDondo pose;
  final bool aAndar;

  /// A meio de cada passo sobe 10 e inclina 4°.
  static const _subidaPasso = 10.0;
  static const _inclinacaoPasso = -4 * 3.14159265 / 180;

  @override
  Widget build(BuildContext context) {
    Widget dondo = Imagem(
      pose.imagem,
      largura: GeometriaCaminho.tamanhoDondo,
      altura: GeometriaCaminho.tamanhoDondo,
    );
    if (!context.semMovimento) {
      dondo = aAndar
          ? dondo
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
          : dondo.flutuar(context);
    }
    return Positioned.fromRect(
      rect: GeometriaCaminho.dondoEm(centro),
      child: IgnorePointer(child: ExcludeSemantics(child: dondo)),
    );
  }
}

/// A estrada: branca e larga, com o tracejado cinzento e a linha verde do
/// que já se andou.
class _Estrada extends CustomPainter {
  const _Estrada(this.andado, this.cores);

  /// Até onde vai a linha verde.
  final double andado;

  /// A estrada é da cor dos cartões, com os traços do contorno.
  final CoresDondza cores;

  /// Um traço de 2 a cada 14.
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
        ..color = cores.cartao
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
        ..color = cores.contorno
        ..strokeWidth = 4,
    );

    if (andado > 0) {
      canvas.drawPath(
        GeometriaCaminho.ate(andado),
        Paint.from(redondo)
          ..color = Cor.verde
          ..strokeWidth = 10,
      );
    }
  }

  @override
  bool shouldRepaint(_Estrada antiga) =>
      antiga.andado != andado || antiga.cores != cores;
}
