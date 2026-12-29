import 'dart:ui';

/// Onde pôr o nome de cada ponto do mapa para não tapar os outros nomes
/// nem os outros pontos: à direita, à esquerda, por cima ou por baixo,
/// pela primeira posição livre; se não houver, um pouco mais longe. Se
/// nenhuma estiver livre, a que tapa menos. Tudo fica dentro de [limites].
List<Rect> arrumarNomes({
  required List<Offset> pontos,
  required List<Size> tamanhos,
  required Rect limites,
  double distancia = 10,
  double raioPonto = 9,
}) {
  assert(pontos.length == tamanhos.length);
  final postos = <Rect>[];
  final circulos = [
    for (final p in pontos) Rect.fromCircle(center: p, radius: raioPonto),
  ];

  for (var i = 0; i < pontos.length; i++) {
    final p = pontos[i];
    final t = tamanhos[i];
    final candidatos = [
      for (var anel = 0; anel < _aneis; anel++)
        for (final r in _posicoes(p, t, distancia, anel * (t.height + 2)))
          _dentro(r, limites),
    ];

    double tapa(Rect r) {
      var area = 0.0;
      for (final outro in postos) {
        area += _area(r.intersect(outro));
      }
      // Também o próprio ponto: um nome empurrado para dentro do ecrã não
      // o pode tapar.
      for (final circulo in circulos) {
        area += _area(r.intersect(circulo));
      }
      return area;
    }

    var melhor = candidatos.first;
    var menor = double.infinity;
    for (final candidato in candidatos) {
      final area = tapa(candidato);
      if (area == 0) {
        melhor = candidato;
        break;
      }
      if (area < menor) {
        menor = area;
        melhor = candidato;
      }
    }
    postos.add(melhor);
  }
  return postos;
}

/// Quantas vezes se afasta o nome à procura de um sítio livre.
const _aneis = 5;

/// À direita, à esquerda, por cima e por baixo do ponto [p], [mais] longe.
List<Rect> _posicoes(Offset p, Size t, double distancia, double mais) {
  final meio = p.dy - t.height / 2;
  return [
    Rect.fromLTWH(p.dx + distancia, meio - mais, t.width, t.height),
    Rect.fromLTWH(p.dx - distancia - t.width, meio - mais, t.width, t.height),
    Rect.fromLTWH(
      p.dx - t.width / 2,
      p.dy - distancia - t.height - mais,
      t.width,
      t.height,
    ),
    Rect.fromLTWH(
      p.dx - t.width / 2,
      p.dy + distancia + mais,
      t.width,
      t.height,
    ),
    if (mais > 0) ...[
      Rect.fromLTWH(p.dx + distancia, meio + mais, t.width, t.height),
      Rect.fromLTWH(p.dx - distancia - t.width, meio + mais, t.width, t.height),
    ],
  ];
}

double _area(Rect r) => r.width <= 0 || r.height <= 0 ? 0 : r.width * r.height;

/// Empurra [r] para dentro de [limites], sem o encolher.
Rect _dentro(Rect r, Rect limites) {
  var dx = 0.0;
  var dy = 0.0;
  if (r.left < limites.left) dx = limites.left - r.left;
  if (r.right > limites.right) dx = limites.right - r.right;
  if (r.top < limites.top) dy = limites.top - r.top;
  if (r.bottom > limites.bottom) dy = limites.bottom - r.bottom;
  return r.shift(Offset(dx, dy));
}
