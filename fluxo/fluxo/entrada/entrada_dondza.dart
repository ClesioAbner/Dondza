import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Entrada da app: o nome sobe letra a letra e o ecrã seguinte abre-se por
/// dentro do "o".
///
/// [pronto] é o trabalho real do arranque (ler a sessão, `precacheImage` da
/// fotografia da Capa). Corre ao mesmo tempo que a animação: a entrada só
/// espera se ele demorar mais do que ela.
class EntradaDondza extends StatefulWidget {
  const EntradaDondza({
    super.key,
    required this.pronto,
    required this.seguinte,
    this.rapida = false,
  });

  final Future<void> pronto;

  /// Capa ou Início. Só é chamado depois de [pronto] terminar.
  final WidgetBuilder seguinte;

  /// Para quem já tem sessão: o nome aparece inteiro e a abertura é curta
  /// (cerca de meio segundo). Tem de se saber antes do primeiro fotograma, por
  /// isso lê uma marca local simples em `main`, não a sessão completa.
  final bool rapida;

  @override
  State<EntradaDondza> createState() => _EntradaDondzaState();
}

class _EntradaDondzaState extends State<EntradaDondza>
    with TickerProviderStateMixin {
  static const _laranja = Color(0xFFEA580C); // igual ao arranque nativo
  static const _pasta = 'assets/logo'; // ajustar à pasta do projecto
  static const _limite = Duration(seconds: 8);
  static const _msEntra = 1250.0;

  // Caixa dos SVG e o centro do buraco do "o", nas unidades do desenho.
  static const _caixa = Size(3226.4, 695);
  static const _centroDoO = Offset(894.6, 435.5);
  static const _raioDoO = 84.0;

  late final _entra = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1250),
  );
  late final _abre = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.rapida ? 400 : 700),
  );
  late final _assenta = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.rapida ? 500 : 1050),
  );

  bool _comecou = false;
  bool _mostraSeguinte = false;
  bool _acabou = false;
  bool _demora = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_comecou) return;
    _comecou = true;
    unawaited(_corre(semAnimacao: MediaQuery.disableAnimationsOf(context)));
  }

  Future<void> _corre({required bool semAnimacao}) async {
    // Um erro ao ler a sessão é tratado pelo ecrã seguinte, não aqui.
    var estaPronto = false;
    final pronto = widget.pronto
        .timeout(_limite)
        .then<void>((_) {}, onError: (_, __) {})
        .whenComplete(() => estaPronto = true);

    if (!semAnimacao) {
      await Future.wait([for (var i = 1; i <= 6; i++) _carregaLetra(i)]);
      if (!mounted) return;
      if (widget.rapida) {
        _entra.value = 1;
        await Future<void>.delayed(const Duration(milliseconds: 150));
      } else {
        await _entra.forward().orCancel.catchError((_) {});
      }
      if (!mounted) return;
    }

    if (!estaPronto) setState(() => _demora = true);
    await pronto;
    if (!mounted) return;

    if (semAnimacao) {
      setState(() => _mostraSeguinte = _acabou = true);
      return;
    }

    // Monta o ecrã seguinte tapado e deixa-o desenhar uma vez, para o custo
    // da primeira construção não cair no meio da animação.
    setState(() {
      _demora = false;
      _mostraSeguinte = true;
    });
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;

    unawaited(
      Future<void>.delayed(Duration(milliseconds: widget.rapida ? 100 : 200), () {
        if (mounted) _assenta.forward();
      }),
    );
    await _abre.forward().orCancel.catchError((_) {});
    if (mounted) setState(() => _acabou = true);
  }

  Future<void> _carregaLetra(int i) async {
    final loader = SvgAssetLoader('$_pasta/letra-$i.svg');
    await svg.cache.putIfAbsent(
      loader.cacheKey(null),
      () => loader.loadBytes(null),
    );
  }

  @override
  void dispose() {
    _entra.dispose();
    _abre.dispose();
    _assenta.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _laranja,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_mostraSeguinte)
            ScaleTransition(
              key: const ValueKey('seguinte'),
              alignment: const Alignment(-.1, -.28),
              scale: Tween(begin: 1.08, end: 1.0).animate(
                CurvedAnimation(parent: _assenta, curve: Curves.easeOutExpo),
              ),
              child: Builder(builder: widget.seguinte),
            ),
          if (!_acabou)
            Semantics(
              label: 'Dondza, a abrir',
              child: ExcludeSemantics(
                child: AbsorbPointer(child: _cena()),
              ),
            ),
        ],
      ),
    );
  }

  Widget _cena() {
    return LayoutBuilder(
      builder: (context, c) {
        final ecra = c.biggest;
        final largura = math.min(ecra.width * .672, 360.0);
        final k = largura / _caixa.width;
        final altura = _caixa.height * k;
        final canto = Offset(
          (ecra.width - largura) / 2,
          ecra.height * .46 - altura / 2,
        );
        final o = canto + _centroDoO * k;
        final foco = Offset(ecra.width * .45, ecra.height * .36);
        final raio = _raioDoO * k;
        final longe = Offset(
          math.max(foco.dx, ecra.width - foco.dx),
          math.max(foco.dy, ecra.height - foco.dy),
        ).distance;
        final zoomFinal = longe * 1.04 / raio;

        return AnimatedBuilder(
          animation: Listenable.merge([_entra, _abre]),
          builder: (context, _) {
            final s = _abre.value;
            final q = Curves.easeInOutCubic.transform(s);
            // Exponencial: a velocidade do zoom parece constante ao olho.
            final zoom = math.exp(math.log(zoomFinal) * q);
            final centro = Offset.lerp(o, foco, q)!;
            final opacidade = 1 - _troco(s, .3, .58);

            return Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _Abertura(
                      cor: _laranja,
                      centro: centro,
                      raio: s == 0 ? 0 : raio * zoom * math.min(1, s * 6),
                    ),
                  ),
                ),
                if (opacidade > 0)
                  Positioned(
                    left: canto.dx,
                    top: canto.dy,
                    width: largura,
                    height: altura,
                    child: Transform.translate(
                      offset: centro - o,
                      child: Transform.scale(
                        scale: zoom,
                        origin: _centroDoO * k -
                            Offset(largura / 2, altura / 2),
                        child: Opacity(
                          opacity: opacidade,
                          child: ClipRect(
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                for (var i = 0; i < 6; i++) _letra(i, altura),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (_demora)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: ecra.height * .86,
                    child: const Center(
                      child: SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _letra(int i, double altura) {
    final inicio = 60.0 + i * 45;
    final t = _troco(_entra.value * _msEntra, inicio, inicio + 700);
    return Transform.translate(
      offset: Offset(0, (1 - Curves.easeOutExpo.transform(t)) * (altura + 4)),
      child: SvgPicture.asset('$_pasta/letra-${i + 1}.svg', fit: BoxFit.fill),
    );
  }

  static double _troco(double v, double a, double b) =>
      ((v - a) / (b - a)).clamp(0.0, 1.0);
}

/// Ecrã todo laranja com um buraco redondo.
class _Abertura extends CustomPainter {
  const _Abertura({
    required this.cor,
    required this.centro,
    required this.raio,
  });

  final Color cor;
  final Offset centro;
  final double raio;

  @override
  void paint(Canvas canvas, Size size) {
    final folha = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size);
    if (raio > 0) {
      folha.addOval(Rect.fromCircle(center: centro, radius: raio));
    }
    canvas.drawPath(folha, Paint()..color = cor);
  }

  @override
  bool shouldRepaint(_Abertura a) =>
      a.raio != raio || a.centro != centro || a.cor != cor;
}
