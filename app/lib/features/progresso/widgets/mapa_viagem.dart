import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import '../domain/mapa_mocambique.dart';
import '../domain/viagem.dart';

/// O mapa da viagem (`5-progresso`): as províncias em relevo (conquistadas
/// a verde com padrão, a actual a laranja, as outras por abrir), o caminho
/// de Maputo a Pemba (branco no que está feito, pontilhado no que falta),
/// os nomes das cidades e o Dondo na cidade actual.
///
/// O desenho fica numa [RepaintBoundary]: só se repinta quando o XP muda.
class MapaViagem extends StatelessWidget {
  const MapaViagem({
    super.key,
    required this.mapa,
    required this.viagem,
    this.escala = 1,
  });

  final MapaMocambique mapa;
  final Viagem viagem;

  /// Unidades do desenho para dp: 1 dá um mapa de 279×452.
  final double escala;

  /// A espessura em baixo de cada província.
  static const espessura = 8.0;

  Size get tamanho =>
      Size(mapa.largura * escala, mapa.altura * escala + espessura);

  @override
  Widget build(BuildContext context) {
    final actual = viagem.actual;
    final ponto = _ponto(actual.cidade);
    return Semantics(
      image: true,
      label: viagem.descricao,
      child: ExcludeSemantics(
        child: SizedBox.fromSize(
          size: tamanho,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _PintorViagem(
                      mapa: mapa,
                      viagem: viagem,
                      escala: escala,
                    ),
                  ),
                ),
              ),
              for (final paragem in viagem.rota)
                // A cidade actual não leva nome: está ao lado, em grande.
                if (paragem != actual || viagem.completa)
                  _Nome(paragem.cidade, ponto: _ponto(paragem.cidade)),
              if (ponto != null)
                Positioned(
                  left: ponto.dx - _dondo / 2 + 8,
                  top: ponto.dy - _dondo + 6,
                  child: const DondoReaccao(
                    EstadoDondo.recebe,
                    tamanho: _dondo,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static const _dondo = 96.0;

  Offset? _ponto(String cidade) {
    final ponto = mapa.cidades[cidade];
    return ponto == null ? null : ponto * escala;
  }
}

/// O nome de uma cidade, de um dos lados do ponto, para não tapar o
/// caminho nem os nomes vizinhos.
class _Nome extends StatelessWidget {
  const _Nome(this.cidade, {required this.ponto});

  final String cidade;
  final Offset? ponto;

  /// Para que lado do ponto fica o nome: o canto do texto que toca no ponto
  /// (−1 a 0) e a distância ao ponto.
  static const _lados = <String, (Offset, Offset)>{
    'Maputo': (Offset(0, -0.5), Offset(14, 5)),
    'Xai-Xai': (Offset(0, -0.5), Offset(12, 7)),
    'Inhambane': (Offset(0, -0.5), Offset(14, 0)),
    'Beira': (Offset(0, 0), Offset(10, 8)),
    'Chimoio': (Offset(-1, -1), Offset(-12, -6)),
    'Tete': (Offset(-0.5, -1), Offset(0, -10)),
    'Quelimane': (Offset(0, 0), Offset(10, 8)),
    'Nampula': (Offset(-0.5, 0), Offset(-2, 12)),
    'Lichinga': (Offset(-0.5, -1), Offset(2, -10)),
    'Pemba': (Offset(-1, -1), Offset(-6, -4)),
  };

  @override
  Widget build(BuildContext context) {
    final ponto = this.ponto;
    if (ponto == null) return const SizedBox.shrink();
    final (canto, distancia) =
        _lados[cidade] ?? (const Offset(0, -0.5), const Offset(12, 0));
    return Positioned(
      left: ponto.dx + distancia.dx,
      top: ponto.dy + distancia.dy,
      child: FractionalTranslation(
        translation: canto,
        child: Text(
          cidade,
          maxLines: 1,
          style: Letra.botao.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
            color: Cor.texto,
            shadows: const [Shadow(color: CorExtra.branco, blurRadius: 6)],
          ),
        ),
      ),
    );
  }
}

class _PintorViagem extends CustomPainter {
  _PintorViagem({
    required this.mapa,
    required this.viagem,
    required this.escala,
  });

  final MapaMocambique mapa;
  final Viagem viagem;
  final double escala;

  /// O lado de cada losango do padrão e a distância entre eles.
  static const _losango = 8.0;
  static const _passoPadrao = 22.0;

  @override
  void paint(Canvas canvas, Size size) {
    final indices = {
      for (final (i, paragem) in viagem.rota.indexed) paragem.provincia: i,
    };
    final provincias = mapa.provincias.entries.toList();

    canvas.save();
    canvas.scale(escala);
    final lado = MapaViagem.espessura / escala;
    _sombra(canvas, provincias.map((e) => e.value), lado);

    // A espessura primeiro, para não tapar as províncias vizinhas.
    for (final MapEntry(:key, :value) in provincias) {
      final paint = Paint()..color = _estilo(indices[key]).lado;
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
      final estilo = _estilo(indices[key]);
      canvas.drawPath(value, Paint()..color = estilo.face);
      if (estilo.padrao) _padrao(canvas, value);
      canvas.drawPath(value, contorno);
    }
    canvas.restore();

    _caminho(canvas);
  }

  /// Uma sombra suave por baixo do país inteiro.
  void _sombra(Canvas canvas, Iterable<Path> provincias, double lado) {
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

  ({Color face, Color lado, bool padrao}) _estilo(int? indice) {
    if (indice != null && viagem.conquistada(indice)) {
      return (face: Cor.verde, lado: Cor.sombraBotao, padrao: true);
    }
    if (indice != null && indice == viagem.indiceActual) {
      return (face: Cor.laranja, lado: CorExtra.ladoLaranja, padrao: false);
    }
    return (
      face: CorExtra.provinciaPorAbrir,
      lado: CorExtra.ladoPorAbrir,
      padrao: false,
    );
  }

  /// Losangos claros com um ponto entre eles, só dentro da província.
  void _padrao(Canvas canvas, Path provincia) {
    final caixa = provincia.getBounds();
    final losango = Paint()..color = CorExtra.padrao;
    final ponto = Paint()..color = CorExtra.padraoPonto;
    canvas.save();
    canvas.clipPath(provincia);
    for (
      var y = caixa.top;
      y < caixa.bottom + _passoPadrao;
      y += _passoPadrao
    ) {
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

  /// O caminho entre as cidades e as marcas de cada uma, já em dp.
  void _caminho(Canvas canvas) {
    final pontos = [
      for (final paragem in viagem.rota)
        if (mapa.cidades[paragem.cidade] case final p?) p * escala,
    ];
    if (pontos.length != viagem.rota.length) return;
    final ultimaFeita = viagem.completa
        ? pontos.length - 1
        : viagem.indiceActual;

    if (ultimaFeita > 0) {
      canvas.drawPath(
        _linha(pontos.sublist(0, ultimaFeita + 1)),
        Paint()
          ..color = CorExtra.branco
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
    if (ultimaFeita < pontos.length - 1) {
      _pontilhado(canvas, _linha(pontos.sublist(ultimaFeita)));
    }

    for (final (i, ponto) in pontos.indexed) {
      if (i < ultimaFeita || viagem.completa) {
        _feita(canvas, ponto);
      } else if (i == ultimaFeita) {
        canvas.drawCircle(ponto, 15, Paint()..color = CorExtra.haloLaranja);
        canvas.drawCircle(ponto, 7, Paint()..color = CorExtra.branco);
      } else {
        canvas.drawCircle(ponto, 6, Paint()..color = CorExtra.branco);
        canvas.drawCircle(
          ponto,
          6,
          Paint()
            ..color = CorExtra.pontilhado
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4,
        );
      }
    }
  }

  /// Uma linha que dobra um pouco entre cada duas cidades.
  Path _linha(List<Offset> pontos) {
    final linha = Path()..moveTo(pontos.first.dx, pontos.first.dy);
    for (var i = 1; i < pontos.length; i++) {
      final de = pontos[i - 1];
      final para = pontos[i];
      final meio = (de + para) / 2;
      final direccao = para - de;
      final dobra = Offset(-direccao.dy, direccao.dx) * 0.12;
      linha.quadraticBezierTo(
        meio.dx + dobra.dx,
        meio.dy + dobra.dy,
        para.dx,
        para.dy,
      );
    }
    return linha;
  }

  void _pontilhado(Canvas canvas, Path linha) {
    final ponto = Paint()..color = CorExtra.pontilhado;
    for (final metrica in linha.computeMetrics()) {
      for (var d = 9.0; d < metrica.length - 6; d += 8) {
        final tangente = metrica.getTangentForOffset(d);
        if (tangente != null) canvas.drawCircle(tangente.position, 1.8, ponto);
      }
    }
  }

  /// Círculo branco com um visto verde.
  void _feita(Canvas canvas, Offset ponto) {
    canvas.drawCircle(ponto, 8, Paint()..color = CorExtra.branco);
    canvas.drawPath(
      Path()
        ..moveTo(ponto.dx - 3.6, ponto.dy + 0.2)
        ..lineTo(ponto.dx - 1, ponto.dy + 2.8)
        ..lineTo(ponto.dx + 3.8, ponto.dy - 2.6),
      Paint()
        ..color = Cor.verde
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_PintorViagem antigo) =>
      antigo.viagem.xp != viagem.xp ||
      antigo.mapa != mapa ||
      antigo.escala != escala;
}

/// O mar à volta do mapa: algumas ondas desenhadas.
class OndasMar extends CustomPainter {
  const OndasMar();

  /// Onde ficam as ondas, em fracções da largura e da altura.
  static const _sitios = [
    Offset(0.84, 0.46),
    Offset(0.04, 0.71),
    Offset(0.84, 0.90),
    Offset(0.06, 0.955),
    Offset(0.74, 0.965),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = CorExtra.onda
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (final sitio in _sitios) {
      final x = sitio.dx * size.width;
      final y = sitio.dy * size.height;
      canvas.drawPath(
        Path()
          ..moveTo(x, y)
          ..cubicTo(x + 7, y - 7, x + 14, y - 7, x + 21, y)
          ..cubicTo(x + 28, y + 7, x + 35, y + 7, x + 42, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(OndasMar antigo) => false;
}
