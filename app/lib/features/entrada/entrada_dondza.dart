import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';

/// A entrada da app (`entrada/entrada-dondza.mp4`): no laranja do arranque
/// nativo, as letras do nome sobem uma a uma de trás de uma linha e o ecrã
/// seguinte abre-se por dentro do «o».
///
/// Fica por cima da app, no arranque a frio (nunca ao voltar do fundo).
/// [child] é a app já no ecrã certo (Capa ou Início): só se monta quando o
/// trabalho do arranque ([preparar]) acabar, e corre ao mesmo tempo que a
/// animação; a entrada só espera se ele demorar mais do que ela. Nunca fica
/// presa: ao fim de [limite] segue e o ecrã seguinte trata do erro.
///
/// Com [rapida] (quem já tem sessão), o nome aparece inteiro e o Início
/// abre-se em cerca de meio segundo. Com as animações desligadas, salta
/// logo para o ecrã seguinte.
class EntradaDondza extends StatefulWidget {
  const EntradaDondza({
    super.key,
    required this.preparar,
    required this.child,
    this.rapida = false,
  });

  /// O trabalho do arranque (por exemplo, `precacheImage` da Capa).
  final Future<void> Function(BuildContext context) preparar;

  final Widget child;
  final bool rapida;

  static const limite = Duration(seconds: 8);

  /// Quando as letras acabam de subir (a versão completa).
  static const letras = Duration(milliseconds: 1250);

  @override
  State<EntradaDondza> createState() => _EstadoEntrada();
}

class _EstadoEntrada extends State<EntradaDondza>
    with TickerProviderStateMixin {
  static const _pasta = 'assets/img/marca';

  // A caixa dos SVG das letras e o centro do buraco do «o», nas unidades
  // do desenho.
  static const _caixa = Size(3226.4, 695);
  static const _centroDoO = Offset(894.6, 435.5);
  static const _raioDoO = 84.0;

  late final _entra = AnimationController(
    vsync: this,
    duration: EntradaDondza.letras,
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
    unawaited(_correr(semAnimacao: context.semMovimento));
  }

  Future<void> _correr({required bool semAnimacao}) async {
    // Um erro no arranque é tratado pelo ecrã seguinte, não aqui.
    var estaPronto = false;
    final pronto = widget
        .preparar(context)
        .timeout(EntradaDondza.limite)
        .then<void>((_) {}, onError: (Object _) {})
        .whenComplete(() => estaPronto = true);

    if (!semAnimacao) {
      await Future.wait([for (var i = 1; i <= 6; i++) _carregarLetra(i)]);
      if (!mounted) return;
      if (widget.rapida) {
        _entra.value = 1;
        await Future<void>.delayed(const Duration(milliseconds: 150));
      } else {
        await _entra.forward().orCancel.catchError((Object _) {});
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
      Future<void>.delayed(
        Duration(milliseconds: widget.rapida ? 100 : 200),
        () {
          if (mounted) _assenta.forward();
        },
      ),
    );
    await _abre.forward().orCancel.catchError((Object _) {});
    if (mounted) setState(() => _acabou = true);
  }

  Future<void> _carregarLetra(int i) async {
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
    final cena = Stack(
      fit: StackFit.expand,
      children: [
        if (_mostraSeguinte)
          ScaleTransition(
            alignment: const Alignment(-.1, -.28),
            scale: Tween(begin: 1.08, end: 1.0).animate(
              CurvedAnimation(parent: _assenta, curve: Curves.easeOutExpo),
            ),
            child: widget.child,
          ),
        if (!_acabou)
          Semantics(
            label: 'Dondza, a abrir',
            child: ExcludeSemantics(child: AbsorbPointer(child: _cena())),
          ),
      ],
    );
    if (_acabou) return cena;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ColoredBox(color: Cor.laranja, child: cena),
    );
  }

  Widget _cena() {
    return LayoutBuilder(
      builder: (context, limites) {
        final ecra = limites.biggest;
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
                      cor: Cor.laranja,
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
                        origin:
                            _centroDoO * k - Offset(largura / 2, altura / 2),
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
                          color: CorExtra.branco,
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

  /// Cada letra sobe em 700 ms, 45 ms depois da anterior (dos 60 aos 985).
  Widget _letra(int i, double altura) {
    final inicio = 60.0 + i * 45;
    final ms = _entra.value * EntradaDondza.letras.inMilliseconds;
    final t = _troco(ms, inicio, inicio + 700);
    return Transform.translate(
      offset: Offset(0, (1 - Curves.easeOutExpo.transform(t)) * (altura + 4)),
      child: SvgPicture.asset('$_pasta/letra-${i + 1}.svg', fit: BoxFit.fill),
    );
  }

  static double _troco(double v, double a, double b) =>
      ((v - a) / (b - a)).clamp(0.0, 1.0);
}

/// O ecrã todo laranja com um buraco redondo.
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
  bool shouldRepaint(_Abertura antigo) =>
      antigo.raio != raio || antigo.centro != centro || antigo.cor != cor;
}
