import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import '../domain/mapa_mocambique.dart';

/// As cores de uma província no mapa em relevo: a face, a espessura por
/// baixo e se leva o padrão de losangos (as conquistadas).
typedef EstiloProvincia = ({Color face, Color lado, bool padrao});

/// O mapa de Moçambique em relevo (`5-progresso`, e a Volta ao mundo só a
/// verde): a sombra do país, a espessura de cada província, a face, o
/// padrão e o contorno branco. [escala] passa as unidades do desenho para
/// dp; [espessura] já vem em dp.
void pintarRelevo(
  Canvas canvas,
  MapaMocambique mapa, {
  required double escala,
  required double espessura,
  required EstiloProvincia Function(String provincia) estilo,
}) {
  final provincias = mapa.provincias.entries.toList();

  canvas.save();
  canvas.scale(escala);
  final lado = espessura / escala;
  _sombra(canvas, provincias.map((e) => e.value), lado, escala);

  // A espessura primeiro, para não tapar as províncias vizinhas.
  for (final MapEntry(:key, :value) in provincias) {
    final paint = Paint()..color = estilo(key).lado;
    for (var passo = 1; passo <= 4; passo++) {
      canvas.drawPath(value.shift(Offset(0, lado * passo / 4)), paint);
    }
  }
  final contorno = Paint()
    ..color = CorExtra.branco
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.6 / escala
    ..strokeJoin = StrokeJoin.round;
  for (final MapEntry(:key, :value) in provincias) {
    final cores = estilo(key);
    canvas.drawPath(value, Paint()..color = cores.face);
    if (cores.padrao) _padrao(canvas, value);
    canvas.drawPath(value, contorno);
  }
  canvas.restore();
}

/// Uma sombra suave por baixo do país inteiro.
void _sombra(
  Canvas canvas,
  Iterable<Path> provincias,
  double lado,
  double escala,
) {
  final tudo = Path();
  for (final provincia in provincias) {
    tudo.addPath(provincia, Offset(0, lado + 4 / escala));
  }
  canvas.drawPath(
    tudo,
    Paint()
      ..color = CorExtra.sombraImagem
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 8 / escala),
  );
}

/// O lado de cada losango do padrão e a distância entre eles.
const _losango = 8.0;
const _passoPadrao = 22.0;

/// Losangos claros com um ponto entre eles, só dentro da província.
void _padrao(Canvas canvas, Path provincia) {
  final caixa = provincia.getBounds();
  final losango = Paint()..color = CorExtra.padrao;
  final ponto = Paint()..color = CorExtra.padraoPonto;
  canvas.save();
  canvas.clipPath(provincia);
  for (var y = caixa.top; y < caixa.bottom + _passoPadrao; y += _passoPadrao) {
    for (
      var x = caixa.left;
      x < caixa.right + _passoPadrao;
      x += _passoPadrao
    ) {
      canvas.drawPath(
        Path()
          ..moveTo(x, y - _losango)
          ..lineTo(x + _losango, y)
          ..lineTo(x, y + _losango)
          ..lineTo(x - _losango, y)
          ..close(),
        losango,
      );
      canvas.drawCircle(
        Offset(x + _passoPadrao / 2, y + _passoPadrao / 2),
        1.8,
        ponto,
      );
    }
  }
  canvas.restore();
}
