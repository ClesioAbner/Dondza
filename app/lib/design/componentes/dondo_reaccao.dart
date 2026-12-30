import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../cores.dart';
import '../cores_tema.dart';
import '../movimento.dart';
import 'imagem.dart';

/// As poses fixas do Dondo 3D (`assets/img/dondo3d/dondo3d_<nome>.png`).
/// Não há outras: o movimento é só transformação do widget.
enum PoseDondo {
  boa,
  festa,
  le,
  ola,
  pensa,
  sono,
  ups;

  String get imagem => 'dondo3d/dondo3d_$name.png';

  /// A pose pelo nome do JSON (`"dondo": "ola"`); [boa] se não existe.
  static PoseDondo deNome(String? nome) => PoseDondo.values.firstWhere(
    (pose) => pose.name == nome,
    orElse: () => PoseDondo.boa,
  );
}

/// Quando o Dondo reage, e como (design → 0-reaccoes-do-dondo).
enum EstadoDondo {
  /// Entra na disciplina: acena duas vezes (roda ±4°).
  recebe(PoseDondo.ola, Duration(milliseconds: 1200)),

  /// Ao lado do quadro: um pequeno salto de 6.
  explica(PoseDondo.boa, Duration(milliseconds: 600)),

  /// Pergunta aberta: respira (escala de 1 a 1,02).
  espera(PoseDondo.pensa, Duration(milliseconds: 1500), repete: true),

  /// Acertou: salta 18 e caem papelinhos.
  festeja(PoseDondo.festa, Duration(milliseconds: 1100)),

  /// Errou a primeira vez: abana ±5 na horizontal.
  anima(PoseDondo.ups, Duration(milliseconds: 500)),

  /// Errou outra vez: desliza para o lado do quadro.
  ajuda(PoseDondo.le, Duration(milliseconds: 600)),

  /// 30 s sem tocar: cabeceia; acorda ao toque.
  adormece(PoseDondo.sono, Duration(milliseconds: 2000), repete: true);

  const EstadoDondo(this.pose, this.duracao, {this.repete = false});

  final PoseDondo pose;
  final Duration duracao;

  /// Vai e volta sem parar (respirar, cabecear); os outros fazem-se uma vez.
  final bool repete;
}

/// O Dondo a reagir: um só widget para todos os ecrãs do fluxo da
/// disciplina. Troca de pose em 220 ms; com o movimento reduzido fica
/// parado na pose do [estado].
class DondoReaccao extends StatefulWidget {
  const DondoReaccao(
    this.estado, {
    super.key,
    this.tamanho = 160,
    this.pose,
    this.adormecerApos = Movimento.adormecer,
  });

  final EstadoDondo estado;

  /// O lado da imagem (as poses são quadradas).
  final double tamanho;

  /// Outra pose para o mesmo movimento (na explicação vem do JSON).
  final PoseDondo? pose;

  /// Sem tocar no ecrã este tempo, adormece; `null` nunca adormece.
  final Duration? adormecerApos;

  /// Os graus do aceno, do abanar e do cabecear.
  static const _aceno = 4 * math.pi / 180;
  static const _cabeceio = 6 * math.pi / 180;
  static const _salto = 6.0;
  static const _saltoFesta = 18.0;
  static const _abanar = 5.0;
  static const _deslizar = 12.0;
  static const _respirar = 0.02;

  @override
  State<DondoReaccao> createState() => _DondoReaccaoState();
}

class _DondoReaccaoState extends State<DondoReaccao>
    with SingleTickerProviderStateMixin {
  late final _movimento = AnimationController(vsync: this);
  Timer? _sono;
  bool _aDormir = false;

  EstadoDondo get _estado => _aDormir ? EstadoDondo.adormece : widget.estado;

  @override
  void initState() {
    super.initState();
    GestureBinding.instance.pointerRouter.addGlobalRoute(_tocou);
    _contarSono();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _mexer();
  }

  @override
  void didUpdateWidget(DondoReaccao antes) {
    super.didUpdateWidget(antes);
    if (antes.estado != widget.estado) {
      _aDormir = false;
      _contarSono();
      _mexer();
    }
  }

  @override
  void dispose() {
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_tocou);
    _sono?.cancel();
    _movimento.dispose();
    super.dispose();
  }

  /// Um toque em qualquer sítio do ecrã acorda-o e volta a contar.
  void _tocou(PointerEvent evento) {
    if (evento is! PointerDownEvent) return;
    if (_aDormir) {
      setState(() => _aDormir = false);
      _mexer();
    }
    _contarSono();
  }

  void _contarSono() {
    _sono?.cancel();
    final apos = widget.adormecerApos;
    if (apos == null) return;
    _sono = Timer(apos, () {
      if (!mounted) return;
      setState(() => _aDormir = true);
      _mexer();
    });
  }

  /// Começa o movimento do estado, ou pára no fim com o movimento reduzido.
  void _mexer() {
    final estado = _estado;
    _movimento.duration = estado.duracao;
    if (context.semMovimento) {
      // Parado: em repouso, ou já ao lado do quadro quando ajuda.
      _movimento.value = estado == EstadoDondo.ajuda ? 1 : 0;
    } else if (estado.repete) {
      _movimento.repeat(reverse: true);
    } else {
      _movimento.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final estado = _estado;
    final pose = _aDormir ? estado.pose : widget.pose ?? estado.pose;
    final lado = widget.tamanho;
    final imagem = AnimatedSwitcher(
      duration: context.semMovimento ? Duration.zero : Movimento.pose,
      child: Imagem(
        pose.imagem,
        key: ValueKey(pose),
        largura: lado,
        altura: lado,
        reduzir: true,
      ),
    );
    return SizedBox.square(
      dimension: lado,
      child: AnimatedBuilder(
        animation: _movimento,
        child: imagem,
        builder: (context, imagem) {
          final t = _movimento.value;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Transform(
                alignment: Alignment.bottomCenter,
                transform: _transformacao(estado, t),
                child: imagem,
              ),
              if (estado == EstadoDondo.festeja && _movimento.isAnimating)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(painter: _Papelinhos(t)),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Matrix4 _transformacao(EstadoDondo estado, double t) {
    final suave = Curves.easeInOut.transform(t);
    final arco = math.sin(math.pi * t);
    return switch (estado) {
      EstadoDondo.recebe => Matrix4.rotationZ(
        DondoReaccao._aceno * math.sin(4 * math.pi * t),
      ),
      EstadoDondo.explica => Matrix4.translationValues(
        0,
        -DondoReaccao._salto * arco,
        0,
      ),
      EstadoDondo.espera => Matrix4.diagonal3Values(
        1 + DondoReaccao._respirar * suave,
        1 + DondoReaccao._respirar * suave,
        1,
      ),
      EstadoDondo.festeja => Matrix4.translationValues(
        0,
        -DondoReaccao._saltoFesta * arco,
        0,
      ),
      EstadoDondo.anima => Matrix4.translationValues(
        DondoReaccao._abanar * math.sin(4 * math.pi * t),
        0,
        0,
      ),
      EstadoDondo.ajuda => Matrix4.translationValues(
        -DondoReaccao._deslizar * Curves.easeOut.transform(t),
        0,
        0,
      ),
      EstadoDondo.adormece => Matrix4.rotationZ(DondoReaccao._cabeceio * suave),
    };
  }
}

/// Os papelinhos que caem quando o Dondo festeja. Sempre os mesmos sítios,
/// para o desenho ser igual em todos os ecrãs (e nos testes).
class _Papelinhos extends CustomPainter {
  _Papelinhos(this.progresso);

  final double progresso;

  /// Iguais nos dois temas: papel colorido.
  static final _cores = [
    Cor.laranja,
    Cor.verde,
    CoresDondza.claro.menta,
    Cor.verdeEscuro,
  ];
  static const _quantos = 14;
  static const _papel = Size(7, 4);

  @override
  void paint(Canvas canvas, Size size) {
    final tinta = Paint();
    final opacidade = (1 - progresso).clamp(0.0, 1.0);
    for (var i = 0; i < _quantos; i++) {
      // Espalhados pela largura, cada um com o seu atraso e a sua volta.
      final x = size.width * ((i * 0.37 + 0.11) % 1);
      final atraso = (i % 5) * 0.06;
      final queda = ((progresso - atraso) / (1 - atraso)).clamp(0.0, 1.0);
      final y = -_papel.height + queda * size.height * 0.8;
      tinta.color = _cores[i % _cores.length].withValues(alpha: opacidade);
      canvas
        ..save()
        ..translate(x, y)
        ..rotate((i.isEven ? 1 : -1) * queda * math.pi * 2)
        ..drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: _papel.width,
            height: _papel.height,
          ),
          tinta,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_Papelinhos antes) => antes.progresso != progresso;
}
