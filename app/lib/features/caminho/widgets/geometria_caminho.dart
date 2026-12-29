import 'dart:ui';

import '../domain/caminho.dart';

/// As medidas do mapa do caminho (`2-caminho`), no tamanho do design: uma
/// zona de [largura] × [altura] logo abaixo dos separadores, que encolhe
/// junta nos ecrãs estreitos (`PROMPT.md`, secção 2.1).
abstract final class GeometriaCaminho {
  static const largura = 393.0;
  static const altura = 600.0;

  /// O meio da zona: os passos à esquerda dele têm o nome à direita e o
  /// Dondo à esquerda (fora da curva), e ao contrário.
  static const _meio = largura / 2;

  /// O índice da estrela (o fim do nível), depois dos 5 passos.
  static const estrela = RegrasCaminho.passosPorNivel;

  /// O diâmetro de cada nó.
  static const diametroNo = 68.0;

  /// O Dondo ao lado do passo em curso: 88 × 88, 75 para fora do centro
  /// do passo e 12 acima.
  static const tamanhoDondo = 88.0;
  static const _dondoAoLado = 75.0;
  static const _dondoAcima = 12.0;

  /// O nome do passo: até 150 de largura, a 12 da bolinha.
  static const larguraNome = 150.0;
  static const _nomeAfastado = 12.0;
  static const _alturaNome = 60.0;

  /// Os centros dos nós (passos 1–5 e a estrela), em coordenadas do SVG
  /// (`PROMPT.md`, secção 2.1).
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

  /// O centro do nó [no] (0–5).
  static Offset centro(int no) => _pontos[no];

  /// Se o nó [no] está à esquerda do meio.
  static bool aEsquerda(int no) => centro(no).dx < _meio;

  /// A estrada inteira, do nó 1 ao ★.
  static final Path estrada = _estrada();

  static Path _estrada() {
    final inicio = centro(0);
    final caminho = Path()..moveTo(inicio.dx, inicio.dy);
    for (final (i, (c1, c2)) in _controlos.indexed) {
      final a = c1;
      final b = c2;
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
      final p1 = c1;
      final p2 = c2;
      final b = centro(i + 1);
      final curva = Path()
        ..moveTo(a.dx, a.dy)
        ..cubicTo(p1.dx, p1.dy, p2.dx, p2.dy, b.dx, b.dy);
      distancias.add(distancias.last + curva.computeMetrics().first.length);
    }
    return distancias;
  }

  /// A distância ao longo da estrada até ao nó [no].
  static double distanciaAte(int no) => _ateAoNo[no.clamp(0, estrela)];

  /// O ponto da estrada a [distancia] do início.
  static Offset pontoEm(double distancia) =>
      _medida.getTangentForOffset(distancia.clamp(0, comprimento))?.position ??
      centro(0);

  /// O pedaço de estrada do início até [distancia] (a linha verde).
  static Path ate(double distancia) =>
      _medida.extractPath(0, distancia.clamp(0, comprimento));

  /// O centro do Dondo quando está no nó [no]: do lado de fora da curva,
  /// sem sair da zona.
  static Offset dondo(int no) {
    final c = centro(no);
    final x = c.dx + (aEsquerda(no) ? -_dondoAoLado : _dondoAoLado);
    const metade = tamanhoDondo / 2;
    return Offset(x.clamp(metade, largura - metade), c.dy - _dondoAcima);
  }

  /// O quadrado do Dondo com o centro em [centro].
  static Rect dondoEm(Offset centro) => Rect.fromCenter(
    center: centro,
    width: tamanhoDondo,
    height: tamanhoDondo,
  );

  /// Onde fica o nome do passo [no]: do lado de dentro da curva, centrado na
  /// altura da bolinha.
  static Rect nome(int no) {
    final c = centro(no);
    const afastado = diametroNo / 2 + _nomeAfastado;
    final esquerda = aEsquerda(no)
        ? c.dx + afastado
        : c.dx - afastado - larguraNome;
    return Rect.fromLTWH(
      esquerda,
      c.dy - _alturaNome / 2,
      larguraNome,
      _alturaNome,
    );
  }

  /// O quadrado do nó [no].
  static Rect no(int no) =>
      Rect.fromCircle(center: centro(no), radius: diametroNo / 2);
}
