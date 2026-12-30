import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import '../domain/registo_estudo.dart';

/// Os lápis do Progresso (`5-progresso`): um por dia (7 dias) ou por semana
/// (30 dias), com o número por cima. O de hoje é laranja.
class LapisSemana extends StatelessWidget {
  const LapisSemana({super.key, required this.barras});

  final List<Barra> barras;

  /// A madeira do lápis mais alto e do mais baixo (com 0 fica só a ponta).
  static const _maximo = 86.0;
  static const _minimo = 12.0;

  @override
  Widget build(BuildContext context) {
    final maior = barras.fold(0, (m, b) => b.valor > m ? b.valor : m);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final (i, barra) in barras.indexed)
          Expanded(
            child: _Lapis(
              barra: barra,
              madeira: maior == 0 || barra.valor == 0
                  ? 0
                  : _minimo + (_maximo - _minimo) * barra.valor / maior,
              atraso: Duration(milliseconds: 40 * i),
            ),
          ),
      ],
    );
  }
}

class _Lapis extends StatelessWidget {
  const _Lapis({
    required this.barra,
    required this.madeira,
    required this.atraso,
  });

  final Barra barra;
  final double madeira;
  final Duration atraso;

  static const _largura = 26.0;
  static const _ponta = 18.0;

  @override
  Widget build(BuildContext context) {
    final quantas = barra.valor == 1
        ? '1 pergunta'
        : '${barra.valor} perguntas';
    // «Hoje, domingo», «Esta semana», «Segunda-feira», «Semana 1».
    final porSemana = barra.nome.startsWith('semana');
    final quando = switch ((barra.atual, porSemana)) {
      (true, true) => 'Esta semana',
      (true, false) => 'Hoje, ${barra.nome}',
      _ => barra.nome[0].toUpperCase() + barra.nome.substring(1),
    };
    final corTexto = barra.atual
        ? context.cores.texto
        : context.cores.textoSecundario;
    return Semantics(
      label: '$quando: $quantas',
      container: true,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${barra.valor}',
            style: context.letra.botao.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: corTexto,
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: _largura,
            height: _ponta + madeira,
            child: CustomPaint(
              painter: _PintorLapis(
                cores: barra.atual
                    ? CorExtra.lapisLaranja
                    : CorExtra.lapisVerde,
                ponta: _ponta,
              ),
            ),
          ).entrar(context, atraso: atraso),
          const SizedBox(height: 10),
          Text(
            barra.rotulo,
            style: context.letra.botao.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: corTexto,
            ),
          ),
        ],
      ),
    );
  }
}

/// A ponta afiada (madeira e grafite) e o corpo com três faces.
class _PintorLapis extends CustomPainter {
  const _PintorLapis({required this.cores, required this.ponta});

  /// A face esquerda, a do meio (mais clara) e a direita.
  final List<Color> cores;
  final double ponta;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final terco = w / 3;
    // A madeira afiada e a grafite, da cor do lápis.
    canvas.drawPath(
      Path()
        ..moveTo(0, ponta)
        ..lineTo(w / 2, 0)
        ..lineTo(w, ponta)
        ..close(),
      Paint()..color = CorExtra.madeiraLapis,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w / 2 - 4.5, ponta * 0.4)
        ..lineTo(w / 2, 0)
        ..lineTo(w / 2 + 4.5, ponta * 0.4)
        ..close(),
      Paint()..color = cores[2],
    );
    if (size.height <= ponta) return;
    // As três faces, com a ponta de cima de cada uma arredondada.
    for (final (i, cor) in cores.indexed) {
      final esquerda = terco * i;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(esquerda, ponta, esquerda + terco, size.height),
          topLeft: const Radius.circular(4),
          topRight: const Radius.circular(4),
        ),
        Paint()..color = cor,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorLapis antigo) =>
      antigo.cores != cores || antigo.ponta != ponta;
}
