import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../design/design.dart';

/// A régua da Nova sessão: uma marca por pergunta, de 1 a [maximo], com o
/// número nas de 5 em 5 e no fim. A pega laranja mostra o [valor]; muda-se
/// arrastando ou tocando, com uma vibração leve em cada passo.
///
/// Para o leitor de ecrã é um cursor: sobe e desce de um em um.
class Regua extends StatelessWidget {
  const Regua({
    super.key,
    required this.valor,
    required this.maximo,
    required this.onMudar,
  });

  final int valor;
  final int maximo;
  final ValueChanged<int> onMudar;

  /// O que a pega sobe acima do cartão.
  static const _pega = 20.0;

  /// A distância das marcas de 1 e do [maximo] às bordas do cartão.
  static const _margem = 18.0;

  /// A marca pequena e a grande (de 5 em 5 e a do fim).
  static const _marcaPequena = 13.0;
  static const _marcaGrande = 26.0;

  /// Onde começa o número, abaixo do topo do cartão, e o espaço por baixo.
  static const _topoNumero = 34.0;
  static const _fundo = 22.0;

  static TextStyle _estiloNumero(CoresDondza cores) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 15,
    fontWeight: FontWeight.w800,
    height: 1.2,
    color: cores.textoSecundario,
  );

  /// Os números por baixo da régua: de 5 em 5 e o [maximo]; um 5 colado
  /// ao fim sai, para não se encavalitarem. Até 5, todos.
  static List<int> numeros(int maximo) {
    if (maximo <= 5) return [for (var i = 1; i <= maximo; i++) i];
    return [
      for (var i = 5; i < maximo; i += 5)
        if (maximo - i >= 3) i,
      maximo,
    ];
  }

  void _mudar(int novo) {
    final certo = novo.clamp(1, maximo);
    if (certo == valor) return;
    unawaited(HapticFeedback.selectionClick());
    onMudar(certo);
  }

  /// O valor no ponto [x] da régua com [largura].
  int _valorEm(double x, double largura) {
    if (maximo == 1) return 1;
    final util = largura - 2 * _margem;
    return ((x - _margem) / util * (maximo - 1)).round() + 1;
  }

  void _tocarEm(BuildContext context, Offset ponto) {
    final largura = context.size?.width;
    if (largura != null) _mudar(_valorEm(ponto.dx, largura));
  }

  @override
  Widget build(BuildContext context) {
    final escala = MediaQuery.textScalerOf(context);
    final alturaNumero =
        escala.scale(_estiloNumero(context.cores).fontSize!) * 1.2;
    final altura = _pega + _topoNumero + alturaNumero + _fundo;
    final duracao = context.semMovimento
        ? Duration.zero
        : const Duration(milliseconds: 160);

    return Semantics(
      slider: true,
      label: 'Quantas perguntas',
      value: '$valor',
      increasedValue: valor < maximo ? '${valor + 1}' : null,
      decreasedValue: valor > 1 ? '${valor - 1}' : null,
      onIncrease: valor < maximo ? () => _mudar(valor + 1) : null,
      onDecrease: valor > 1 ? () => _mudar(valor - 1) : null,
      child: Builder(
        builder: (context) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => _tocarEm(context, d.localPosition),
          onHorizontalDragStart: (d) => _tocarEm(context, d.localPosition),
          onHorizontalDragUpdate: (d) => _tocarEm(context, d.localPosition),
          child: SizedBox(
            height: altura,
            width: double.infinity,
            child: Stack(
              children: [
                Positioned.fill(
                  top: _pega,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: context.cores.cartao,
                      borderRadius: BorderRadius.circular(Raio.cartaoFoto),
                      boxShadow: Sombra.cartao,
                    ),
                  ),
                ),
                Positioned.fill(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: valor.toDouble()),
                    duration: duracao,
                    curve: Movimento.curva,
                    builder: (_, posicao, _) => CustomPaint(
                      painter: _PinturaRegua(
                        cores: context.cores,
                        posicao: posicao,
                        valor: valor,
                        maximo: maximo,
                        escala: escala,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PinturaRegua extends CustomPainter {
  const _PinturaRegua({
    required this.cores,
    required this.posicao,
    required this.valor,
    required this.maximo,
    required this.escala,
  });

  /// As cores do tema (claro ou escuro).
  final CoresDondza cores;

  /// Onde está a pega (a meio caminho, enquanto desliza).
  final double posicao;
  final int valor;
  final int maximo;
  final TextScaler escala;

  double _x(double i, Size size) {
    if (maximo == 1) return size.width / 2;
    final util = size.width - 2 * Regua._margem;
    return Regua._margem + (i - 1) / (maximo - 1) * util;
  }

  @override
  void paint(Canvas canvas, Size size) {
    const topo = Regua._pega;
    final numeros = Regua.numeros(maximo).toSet();
    final pincel = Paint()..strokeCap = StrokeCap.round;

    // As marcas.
    for (var i = 1; i <= maximo; i++) {
      final grande = i % 5 == 0 || i == maximo;
      final x = _x(i.toDouble(), size);
      pincel
        ..color = grande ? cores.texto : CorExtra.marcaRegua
        ..strokeWidth = grande ? 2.5 : 2;
      canvas.drawLine(
        Offset(x, topo),
        Offset(x, topo + (grande ? Regua._marcaGrande : Regua._marcaPequena)),
        pincel,
      );
    }

    // Os números; o escolhido a escuro.
    for (final n in numeros) {
      final texto = TextPainter(
        text: TextSpan(
          text: '$n',
          style: Regua._estiloNumero(cores)
              .copyWith(color: n == valor ? cores.texto : null),
        ),
        textDirection: TextDirection.ltr,
        textScaler: escala,
      )..layout();
      texto.paint(
        canvas,
        Offset(
          _x(n.toDouble(), size) - texto.width / 2,
          topo + Regua._topoNumero,
        ),
      );
    }

    // A pega: o traço até ao número e a cabeça com três riscas.
    final x = _x(posicao, size);
    canvas.drawLine(
      Offset(x, 20),
      Offset(x, topo + Regua._topoNumero - 4),
      pincel
        ..color = Cor.laranja
        ..strokeWidth = 4,
    );
    final cabeca = Path()
      ..addRRect(
        RRect.fromLTRBR(x - 14, 0, x + 14, 24, const Radius.circular(9)),
      )
      ..moveTo(x - 9, 20)
      ..lineTo(x, 31)
      ..lineTo(x + 9, 20)
      ..close();
    canvas.drawPath(cabeca, Paint()..color = Cor.laranja);
    pincel
      ..color = CorExtra.branco
      ..strokeWidth = 2.2;
    for (final dx in const [-5.0, 0.0, 5.0]) {
      canvas.drawLine(Offset(x + dx, 7), Offset(x + dx, 16), pincel);
    }
  }

  @override
  bool shouldRepaint(_PinturaRegua antes) =>
      antes.cores != cores ||
      antes.posicao != posicao ||
      antes.valor != valor ||
      antes.maximo != maximo ||
      antes.escala != escala;
}
