import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../progresso/ritmo_estudo.dart';

/// «Quando mais marras»: uma barra por hora, das 6 às 22; a laranja é a
/// hora mais usada (não a do lembrete). Com menos de 7 dias de uso, barras
/// às riscas e a frase da conta nova (`2-lembretes-conta-nova`).
///
/// O leitor de ecrã lê só uma frase: «Marras mais às 18 horas.»
class GraficoHoras extends StatelessWidget {
  const GraficoHoras({super.key, required this.horas});

  final HorasDeEstudo horas;

  static const _altura = 72.0;

  /// As horas com nome por baixo.
  static const _marcas = [6, 12, 18, 22];

  @override
  Widget build(BuildContext context) {
    final maisUsada = horas.temDados ? horas.maisUsada : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Quando mais marras',
                style: context.letra.tituloCartao,
              ),
            ),
            if (maisUsada != null)
              Text(
                'às ${maisUsada.toString().padLeft(2, '0')}:00',
                style: context.letra.corpo,
              ),
          ],
        ),
        const SizedBox(height: 12),
        Semantics(
          label: maisUsada == null
              ? 'Ainda sem dados.'
              : 'Marras mais às $maisUsada horas.',
          excludeSemantics: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: _altura,
                child: CustomPaint(
                  painter: _Barras(
                    valores: [
                      for (
                        var h = HorasDeEstudo.primeira;
                        h <= HorasDeEstudo.ultima;
                        h++
                      )
                        horas.temDados ? horas.porHora[h] : _exemplo[h - 6],
                    ],
                    destaque: maisUsada == null
                        ? null
                        : maisUsada - HorasDeEstudo.primeira,
                    riscas: !horas.temDados,
                    cor: context.cores.mentaForte,
                    corDestaque: Cor.laranja,
                    fundoRiscas: context.cores.fundo,
                  ),
                ),
              ),
              if (horas.temDados) ...[
                const SizedBox(height: 6),
                _Marcas(marcas: _marcas, destaque: maisUsada),
              ],
            ],
          ),
        ),
        if (!horas.temDados) ...[
          const SizedBox(height: 12),
          Text(
            'Marra uma semana e mostramos-te a tua melhor hora.',
            style: context.letra.corpo,
          ),
        ],
      ],
    );
  }

  /// A forma das barras às riscas, antes de haver dados.
  static const _exemplo = [
    1, 1, 2, 1, 1, 2, 2, 3, 2, 3, 6, 9, 6, 4, 2, 1, 1, //
  ];
}

/// «6h 12h 18h 22h», no sítio de cada barra; a hora mais usada, a laranja,
/// toma o lugar da marca mais perto.
class _Marcas extends StatelessWidget {
  const _Marcas({required this.marcas, required this.destaque});

  final List<int> marcas;
  final int? destaque;

  @override
  Widget build(BuildContext context) {
    final destaque = this.destaque;
    final horas = {
      for (final m in marcas)
        if (destaque == null || (m - destaque).abs() > 2) m,
      ?destaque,
    }.toList()..sort();
    const total = HorasDeEstudo.ultima - HorasDeEstudo.primeira;
    return SizedBox(
      height: 18,
      child: Stack(
        children: [
          for (final h in horas)
            Align(
              alignment: Alignment(
                (h - HorasDeEstudo.primeira) / total * 2 - 1,
                0,
              ),
              child: Text(
                '${h}h',
                style: context.letra.legenda.copyWith(
                  color: h == destaque
                      ? context.cores.laranjaTexto
                      : context.cores.textoSecundario,
                  fontWeight: h == destaque ? FontWeight.w800 : null,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Barras extends CustomPainter {
  const _Barras({
    required this.valores,
    required this.destaque,
    required this.riscas,
    required this.cor,
    required this.corDestaque,
    required this.fundoRiscas,
  });

  final List<int> valores;
  final int? destaque;
  final bool riscas;
  final Color cor;
  final Color corDestaque;
  final Color fundoRiscas;

  /// A barra de uma hora sem respostas: um traço.
  static const _minimo = 5.0;

  @override
  void paint(Canvas canvas, Size size) {
    final maximo = valores.fold(1, (a, b) => b > a ? b : a);
    final passo = size.width / valores.length;
    final largura = passo * 0.72;
    for (var i = 0; i < valores.length; i++) {
      final altura = (valores[i] / maximo * size.height).clamp(
        _minimo,
        size.height,
      );
      final barra = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          i * passo + (passo - largura) / 2,
          size.height - altura,
          largura,
          altura,
        ),
        const Radius.circular(3),
      );
      canvas.drawRRect(
        barra,
        Paint()..color = i == destaque ? corDestaque : cor,
      );
      if (riscas && altura > _minimo) _riscar(canvas, barra);
    }
  }

  /// Riscas diagonais por cima da barra (o gráfico ainda sem dados).
  void _riscar(Canvas canvas, RRect barra) {
    canvas
      ..save()
      ..clipRRect(barra);
    final tinta = Paint()
      ..color = fundoRiscas.withValues(alpha: 0.6)
      ..strokeWidth = 2;
    final r = barra.outerRect;
    for (var x = r.left - r.height; x < r.right; x += 6) {
      canvas.drawLine(Offset(x, r.bottom), Offset(x + r.height, r.top), tinta);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Barras antes) =>
      antes.destaque != destaque ||
      antes.riscas != riscas ||
      antes.cor != cor ||
      !listEquals(antes.valores, valores);
}
