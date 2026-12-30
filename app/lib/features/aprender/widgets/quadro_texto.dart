import 'dart:math';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../caminho/domain/passo.dart';

/// O quadro escrito a giz (`quadro_linhas`, design → 3-explicacao/passos):
/// vai dentro do [QuadroEscola], no lugar da imagem.
///
/// As linhas grandes são brancas (800) e as pequenas verde-claras (600),
/// alinhadas à esquerda; o `destaque` pinta-se a laranja-claro e o
/// `separador` é um traço tracejado. As linhas grandes têm todas o mesmo
/// tamanho, e as pequenas também: o maior que deixa caber a mais
/// comprida. Nunca se corta nem se passa para outra linha. Se as linhas não
/// cabem na altura, encolhe tudo.
class QuadroTexto extends StatelessWidget {
  const QuadroTexto(this.linhas, {super.key});

  final List<LinhaQuadro> linhas;

  /// Com os 6 de dentro do quadro, o texto fica a 26 da madeira.
  static const _margem = EdgeInsets.fromLTRB(20, 10, 16, 10);
  static const _entreLinhas = 10.0;
  static const _alturaSeparador = 24.0;

  static const _grande = TextStyle(
    fontFamily: Letra.familia,
    fontSize: 52,
    fontWeight: FontWeight.w800,
    height: 1.15,
    letterSpacing: -0.5,
    color: Cor.giz,
  );

  static const _pequeno = TextStyle(
    fontFamily: Letra.familia,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: CorExtra.gizVerde,
  );

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, limites) {
        final largura = max(0.0, limites.maxWidth - _margem.horizontal);
        final grande = _ajustar(_grande, grande: true, largura: largura);
        final pequeno = _ajustar(_pequeno, grande: false, largura: largura);
        return Padding(
          padding: _margem,
          child: Align(
            alignment: Alignment.centerLeft,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: largura,
                child: _Giz(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, linha) in linhas.indexed) ...[
                        if (i > 0) const SizedBox(height: _entreLinhas),
                        _linha(linha, linha.grande ? grande : pequeno),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// O [estilo] encolhido para a linha mais comprida do tamanho [grande]
  /// caber em [largura].
  TextStyle _ajustar(
    TextStyle estilo, {
    required bool grande,
    required double largura,
  }) {
    var maisComprida = 0.0;
    for (final linha in linhas) {
      if (linha.separador || linha.grande != grande) continue;
      final medida = TextPainter(
        text: TextSpan(text: linha.texto, style: estilo),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
      maisComprida = max(maisComprida, medida.width);
      medida.dispose();
    }
    if (maisComprida <= largura || maisComprida == 0) return estilo;
    return estilo.copyWith(fontSize: estilo.fontSize! * largura / maisComprida);
  }

  Widget _linha(LinhaQuadro linha, TextStyle estilo) {
    if (linha.separador) {
      return const SizedBox(
        height: _alturaSeparador,
        child: CustomPaint(painter: _Tracejado()),
      );
    }
    // O FittedBox só segura um arredondamento da medida.
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text.rich(
        _comDestaque(linha.texto, linha.destaque),
        style: estilo,
        maxLines: 1,
        softWrap: false,
        textScaler: TextScaler.noScaling,
      ),
    );
  }

  /// O [texto] com o [destaque] a laranja-claro. Se aparece mais de uma
  /// vez, é o último (em «√25 = 5», o resultado).
  static TextSpan _comDestaque(String texto, String? destaque) {
    final inicio = destaque == null || destaque.isEmpty
        ? -1
        : texto.lastIndexOf(destaque);
    if (inicio < 0) return TextSpan(text: texto);
    final fim = inicio + destaque!.length;
    return TextSpan(
      children: [
        TextSpan(text: texto.substring(0, inicio)),
        TextSpan(
          text: texto.substring(inicio, fim),
          style: const TextStyle(color: CorExtra.gizLaranja),
        ),
        TextSpan(text: texto.substring(fim)),
      ],
    );
  }
}

/// O traço tracejado a giz, a meio da altura.
class _Tracejado extends CustomPainter {
  const _Tracejado();

  static const _traco = 10.0;
  static const _intervalo = 6.0;
  static const _grossura = 3.0;

  @override
  void paint(Canvas canvas, Size size) {
    final tinta = Paint()
      ..color = CorExtra.gizVerde.withValues(alpha: 0.8)
      ..strokeWidth = _grossura
      ..strokeCap = StrokeCap.round;
    final y = size.height / 2;
    for (
      var x = _grossura / 2;
      x + _traco <= size.width;
      x += _traco + _intervalo
    ) {
      canvas.drawLine(Offset(x, y), Offset(x + _traco, y), tinta);
    }
  }

  @override
  bool shouldRepaint(_Tracejado oldDelegate) => false;
}

/// A textura do giz: pontinhos mais apagados por cima do que está
/// escrito, como no quadro com imagem.
class _Giz extends StatelessWidget {
  const _Giz({required this.child});

  final Widget child;

  /// Um ladrilho de 48 × 48, feito uma vez e repetido.
  static final ui.Image _ladrilho = _fazerLadrilho();
  static const _lado = 48;
  static const _pontos = 260;

  static ui.Image _fazerLadrilho() {
    final gravador = ui.PictureRecorder();
    final tela = Canvas(gravador);
    final lado = _lado.toDouble();
    tela.drawRect(
      Rect.fromLTWH(0, 0, lado, lado),
      Paint()..color = const Color(0xFFFFFFFF),
    );
    // Sempre os mesmos pontos: o quadro é igual em todo o lado.
    final sorte = Random(7);
    final apagado = Paint()
      ..blendMode = BlendMode.src
      ..color = const Color(0x66FFFFFF);
    for (var i = 0; i < _pontos; i++) {
      tela.drawCircle(
        Offset(sorte.nextDouble() * lado, sorte.nextDouble() * lado),
        0.5 + sorte.nextDouble() * 0.7,
        apagado,
      );
    }
    return gravador.endRecording().toImageSync(_lado, _lado);
  }

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (_) => ImageShader(
        _ladrilho,
        TileMode.repeated,
        TileMode.repeated,
        Matrix4.identity().storage,
      ),
      child: child,
    );
  }
}
