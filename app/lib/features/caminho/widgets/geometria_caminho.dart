import 'dart:ui';

import '../domain/caminho.dart';

/// As medidas do mapa do Caminho (T1–T3), no tamanho do design.
///
/// No HTML, a estrada é um SVG de 393 × 600 a 72 do fundo da área do mapa,
/// e os nós estão por cima, centrados nos pontos onde as curvas se juntam.
/// Aqui tudo fica numa caixa de [largura] × [altura] (a área do mapa no
/// ecrã de 852), que encolhe quando o ecrã é mais pequeno.
abstract final class GeometriaCaminho {
  static const largura = 393.0;

  /// 852 menos a barra de estado (40), a pega (20), o topo (52) e as abas
  /// (56).
  static const altura = 684.0;

  /// Onde começa o SVG da estrada, de cima: `bottom:72px`, 600 de altura.
  static const _topoEstrada = altura - 72 - 600;

  /// O diâmetro de cada nó.
  static const diametroNo = 68.0;

  /// A mascote tem 80 × 80 e os pés 14 acima do centro do nó.
  static const tamanhoMascote = 80.0;
  static const _pesAcima = 14.0;

  /// Os centros dos nós (lições 1–5 e o ★), em coordenadas do SVG.
  static const _pontos = [
    Offset(100, 520),
    Offset(250, 435),
    Offset(130, 345),
    Offset(262, 255),
    Offset(150, 165),
    Offset(245, 80),
  ];

  /// Os dois pontos de controlo de cada curva entre dois nós.
  static const _controlos = [
    (Offset(100, 470), Offset(250, 485)),
    (Offset(250, 385), Offset(130, 395)),
    (Offset(130, 295), Offset(262, 305)),
    (Offset(262, 205), Offset(150, 215)),
    (Offset(150, 115), Offset(245, 130)),
  ];

  static Offset _naCaixa(Offset ponto) => ponto.translate(0, _topoEstrada);

  /// O centro do nó [no] (0–5), na caixa.
  static Offset centro(int no) => _naCaixa(_pontos[no]);

  /// A estrada inteira, do nó 1 ao ★.
  static final Path estrada = _estrada();

  static Path _estrada() {
    final inicio = centro(0);
    final caminho = Path()..moveTo(inicio.dx, inicio.dy);
    for (final (i, (c1, c2)) in _controlos.indexed) {
      final a = _naCaixa(c1);
      final b = _naCaixa(c2);
      final fim = centro(i + 1);
      caminho.cubicTo(a.dx, a.dy, b.dx, b.dy, fim.dx, fim.dy);
    }
    return caminho;
  }

  static final PathMetric _medida = estrada.computeMetrics().first;

  /// O comprimento da estrada.
  static double get comprimento => _medida.length;

  /// Quanto da estrada vai do nó 1 até ao nó [no].
  static final List<double> _ateAoNo = _distancias();

  static List<double> _distancias() {
    final distancias = [0.0];
    for (var i = 0; i < _controlos.length; i++) {
      final a = centro(i);
      final (c1, c2) = _controlos[i];
      final p1 = _naCaixa(c1);
      final p2 = _naCaixa(c2);
      final b = centro(i + 1);
      final curva = Path()
        ..moveTo(a.dx, a.dy)
        ..cubicTo(p1.dx, p1.dy, p2.dx, p2.dy, b.dx, b.dy);
      distancias.add(distancias.last + curva.computeMetrics().first.length);
    }
    return distancias;
  }

  /// A distância ao longo da estrada até ao nó [no].
  static double distanciaAte(int no) =>
      _ateAoNo[no.clamp(0, RegrasCaminho.nos - 1)];

  /// O ponto da estrada a [distancia] do início.
  static Offset pontoEm(double distancia) =>
      _medida.getTangentForOffset(distancia.clamp(0, comprimento))?.position ??
      centro(0);

  /// O pedaço de estrada do início até [distancia] (a linha verde).
  static Path ate(double distancia) =>
      _medida.extractPath(0, distancia.clamp(0, comprimento));

  /// Onde a mascote se desenha quando está no ponto [pe] da estrada.
  static Rect mascoteEm(Offset pe) => Rect.fromLTWH(
    pe.dx - tamanhoMascote / 2,
    pe.dy - _pesAcima - tamanhoMascote,
    tamanhoMascote,
    tamanhoMascote,
  );

  /// O quadrado do nó [no].
  static Rect no(int no) =>
      Rect.fromCircle(center: centro(no), radius: diametroNo / 2);
}
