import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';

/// As cinco lições do nível e a ★ do exame, numa fila: as feitas com um
/// visto verde, a actual a laranja e maior, as outras a cinzento. Ligadas
/// por um traço verde no que está feito e por pontinhos no que falta.
/// Tocar abre o Caminho.
class CaminhoLicoes extends StatelessWidget {
  const CaminhoLicoes({
    super.key,
    required this.feitas,
    required this.actual,
    required this.onTap,
    this.total = 5,
  });

  /// Quantas lições do nível já estão feitas.
  final int feitas;

  /// A lição em curso, de 1 a [total].
  final int actual;
  final int total;
  final VoidCallback onTap;

  static const _lado = 32.0;
  static const _noActual = 40.0;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      rotulo: 'O teu caminho: lição $actual de $total. Abrir o caminho',
      onTap: onTap,
      child: SizedBox(
        height: Altura.toque,
        child: Row(
          children: [
            for (var licao = 1; licao <= total + 1; licao++) ...[
              if (licao > 1) Expanded(child: _Ligacao(feita: licao <= actual)),
              _desenharNo(licao),
            ],
          ],
        ),
      ),
    );
  }

  Widget _desenharNo(int licao) {
    if (licao > total) {
      return const _Circulo(
        lado: _lado,
        cor: Cor.linha,
        child: Icone(
          Icones.estrela,
          cor: Cor.textoSecundario,
          tamanho: 16,
          cheio: true,
        ),
      );
    }
    if (licao <= feitas && licao != actual) {
      return const _Circulo(
        lado: _lado,
        cor: Cor.verde,
        child: Icone(
          Icones.certo,
          cor: CorExtra.branco,
          tamanho: 16,
          espessura: 3,
        ),
      );
    }
    final emCurso = licao == actual;
    return _Circulo(
      lado: emCurso ? _noActual : _lado,
      cor: emCurso ? Cor.laranja : Cor.linha,
      child: Text(
        '$licao',
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          fontFamily: Letra.familia,
          fontSize: emCurso ? 18 : 16,
          fontWeight: FontWeight.w800,
          // Texto sobre laranja é sempre tinta.
          color: emCurso ? Cor.texto : Cor.textoSecundario,
        ),
      ),
    );
  }
}

class _Circulo extends StatelessWidget {
  const _Circulo({required this.lado, required this.cor, required this.child});

  final double lado;
  final Color cor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: lado,
      height: lado,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
      child: child,
    );
  }
}

/// O traço entre dois nós: verde e cheio, ou pontinhos cinzentos.
class _Ligacao extends StatelessWidget {
  const _Ligacao({required this.feita});

  final bool feita;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 5,
      child: CustomPaint(painter: _PintorLigacao(feita)),
    );
  }
}

class _PintorLigacao extends CustomPainter {
  _PintorLigacao(this.feita);

  final bool feita;

  static const _ponto = 5.0;
  static const _entrePontos = 3.0;

  @override
  void paint(Canvas canvas, Size size) {
    final meio = size.height / 2;
    if (feita) {
      canvas.drawLine(
        Offset(0, meio),
        Offset(size.width, meio),
        Paint()
          ..color = Cor.verde
          ..strokeWidth = 4,
      );
      return;
    }
    final tinta = Paint()..color = Cor.linha;
    const passo = _ponto + _entrePontos;
    final quantos = ((size.width - _entrePontos) / passo).floor();
    final sobra = size.width - quantos * passo + _entrePontos;
    for (var i = 0; i < quantos; i++) {
      canvas.drawCircle(
        Offset(sobra / 2 + i * passo + _ponto / 2, meio),
        _ponto / 2,
        tinta,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorLigacao antes) => antes.feita != feita;
}
