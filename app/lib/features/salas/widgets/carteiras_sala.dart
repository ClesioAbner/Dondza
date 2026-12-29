import 'dart:math' as math;

import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';

/// Quem está sentado numa carteira: a cara, o nome e se é o próprio.
@immutable
class Ocupante {
  const Ocupante({
    required this.id,
    required this.nome,
    this.foto,
    this.ficheiro,
    this.souEu = false,
  });

  final String id;
  final String nome;

  /// Fotografia de exemplo em `assets/img/`.
  final String? foto;

  /// A fotografia escolhida no telemóvel (só a tua).
  final String? ficheiro;
  final bool souEu;
}

/// As carteiras da sala: 1 fila de 2, ou 2 filas de 2, 3, 4 ou 5. É um só
/// widget com escala: o tamanho da carteira sai de [lugares] e da
/// [largura]. Quem entra senta-se na carteira seguinte com um pequeno
/// salto; os lugares livres ficam tracejados.
class CarteirasSala extends StatelessWidget {
  const CarteirasSala({
    super.key,
    required this.lugares,
    required this.ocupantes,
    required this.largura,
    this.onTocar,
  });

  final int lugares;

  /// Por ordem de chegada; os que faltam até [lugares] ficam livres.
  final List<Ocupante> ocupantes;

  /// A largura disponível (as carteiras não usam `LayoutBuilder`: vivem num
  /// ecrã com scroll e altura intrínseca).
  final double largura;

  /// Tocar num colega (não em ti).
  final ValueChanged<Ocupante>? onTocar;

  /// Com 2 lugares há uma só fila; com mais, sempre 2.
  int get filas => lugares <= 2 ? 1 : 2;
  int get colunas => (lugares / filas).ceil();

  /// A largura de uma carteira: grande com 2 lugares, e depois a que cabe
  /// na coluna (medidas das imagens: 150, 100, 98 e 64 para 393 de ecrã).
  double get tamanho =>
      largura * (lugares <= 2 ? 0.435 : math.min(0.29, 0.93 / colunas));

  static const _entreFilas = 12.0;

  @override
  Widget build(BuildContext context) {
    final coluna = largura / colunas;
    return Column(
      children: [
        for (var fila = 0; fila < filas; fila++) ...[
          if (fila > 0) const SizedBox(height: _entreFilas),
          Row(
            children: [
              for (var c = 0; c < colunas; c++)
                SizedBox(
                  width: coluna,
                  child: _lugar(context, fila * colunas + c),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _lugar(BuildContext context, int i) {
    if (i >= lugares) return const SizedBox.shrink();
    if (i >= ocupantes.length) return _Carteira.livre(tamanho: tamanho);
    final ocupante = ocupantes[i];
    final onTocar = this.onTocar;
    return _Carteira(
      key: ValueKey(ocupante.id),
      tamanho: tamanho,
      ocupante: ocupante,
      onTap: ocupante.souEu || onTocar == null ? null : () => onTocar(ocupante),
    );
  }
}

/// Uma carteira com a pessoa por trás (a cara redonda, tapada em baixo pelo
/// tampo) e o nome por baixo; ou livre, pálida, com um círculo tracejado.
class _Carteira extends StatelessWidget {
  const _Carteira({
    super.key,
    required this.tamanho,
    required this.ocupante,
    this.onTap,
  });

  const _Carteira.livre({required this.tamanho})
    : ocupante = null,
      onTap = null;

  final double tamanho;
  final Ocupante? ocupante;
  final VoidCallback? onTap;

  /// A cara, em fracção da carteira, e quanto fica acima do tampo.
  static const _cara = 0.64;
  static const _acimaDoTampo = 0.55;

  @override
  Widget build(BuildContext context) {
    final ocupante = this.ocupante;
    final cara = tamanho * _cara;
    final tampo = tamanho * _acimaDoTampo;
    final altura = tampo + tamanho * _PintorCarteira.altura;

    final Widget pessoa = ocupante == null
        ? Padding(
            padding: EdgeInsets.all(cara * 0.06),
            child: const CustomPaint(painter: _CirculoTracejado()),
          )
        : Avatar(
            id: ocupante.id,
            foto: ocupante.foto,
            ficheiro: ocupante.ficheiro,
            tamanho: cara,
            descricao: ocupante.nome,
          ).sentar(context);

    final nome = ocupante?.nome ?? 'Livre';
    Widget lugar = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: tamanho,
          height: altura,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: 0,
                left: (tamanho - cara) / 2,
                width: cara,
                height: cara,
                child: ExcludeSemantics(child: pessoa),
              ),
              Positioned(
                top: tampo,
                left: 0,
                right: 0,
                bottom: 0,
                child: CustomPaint(
                  painter: _PintorCarteira(livre: ocupante == null),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            nome,
            maxLines: 1,
            style: Letra.botao.copyWith(
              color: ocupante == null ? Cor.textoSecundario : Cor.texto,
            ),
          ),
        ),
      ],
    );
    lugar = Semantics(
      container: true,
      label: ocupante == null
          ? 'Lugar livre'
          : ocupante.souEu
          ? '${ocupante.nome} (tu)'
          : ocupante.nome,
      excludeSemantics: true,
      child: lugar,
    );
    final onTap = this.onTap;
    if (onTap == null) return lugar;
    return Tocavel(
      onTap: onTap,
      rotulo: '${ocupante!.nome}: opções',
      child: lugar,
    );
  }
}

extension on Widget {
  /// Quem entra senta-se com um pequeno salto (cai de cima e ressalta).
  Widget sentar(BuildContext context) {
    if (context.semMovimento) return this;
    return animate()
        .fadeIn(duration: Movimento.passo)
        .moveY(
          begin: -Movimento.subidaEntrada,
          end: 0,
          duration: Movimento.passo,
          curve: Movimento.curvaRessalto,
        );
  }
}

/// A carteira, desenhada em proporção à largura: o tampo em trapézio com a
/// folha e o lápis, a frente e as duas pernas. Livre, fica pálida.
class _PintorCarteira extends CustomPainter {
  const _PintorCarteira({required this.livre});

  final bool livre;

  /// A altura toda, em fracção da largura: tampo, frente e pernas.
  static const altura = _tampo + _frente + _pernas;
  static const _tampo = 0.14;
  static const _frente = 0.12;
  static const _pernas = 0.28;

  Color _cor(Color cor) => livre ? Color.lerp(cor, Cor.fundo, 0.62)! : cor;

  @override
  void paint(Canvas canvas, Size size) {
    final d = size.width;
    final tampo = d * _tampo;
    final frente = d * _frente;
    final perna = d * _pernas;
    final madeiraClara = Color.lerp(Cor.madeira.first, CorExtra.branco, 0.25)!;
    final madeira = Color.lerp(Cor.madeira.first, Cor.madeira.last, 0.45)!;
    final madeiraEscura = Color.lerp(Cor.madeira.last, Cor.texto, 0.2)!;

    // As pernas, por trás da frente.
    final pernas = Paint()..color = _cor(madeiraEscura);
    for (final x in [d * 0.12, d * 0.8]) {
      canvas.drawRect(
        Rect.fromLTWH(x, tampo + frente - 1, d * 0.08, perna + 1),
        pernas,
      );
    }

    // O tampo, visto de cima: mais estreito atrás.
    canvas.drawPath(
      Path()
        ..moveTo(d * 0.1, 0)
        ..lineTo(d * 0.9, 0)
        ..lineTo(d, tampo)
        ..lineTo(0, tampo)
        ..close(),
      Paint()..color = _cor(madeiraClara),
    );

    // A frente, com os cantos de baixo redondos.
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(0, tampo, d, frente),
        bottomLeft: Radius.circular(d * 0.025),
        bottomRight: Radius.circular(d * 0.025),
      ),
      Paint()..color = _cor(madeira),
    );

    if (livre) return;
    // A folha e o lápis em cima do tampo.
    canvas.drawPath(
      Path()
        ..moveTo(d * 0.33, tampo * 0.2)
        ..lineTo(d * 0.53, tampo * 0.2)
        ..lineTo(d * 0.55, tampo * 0.75)
        ..lineTo(d * 0.31, tampo * 0.75)
        ..close(),
      Paint()..color = CorExtra.branco,
    );
    canvas.drawLine(
      Offset(d * 0.58, tampo * 0.68),
      Offset(d * 0.7, tampo * 0.22),
      Paint()
        ..color = Cor.laranja
        ..strokeWidth = d * 0.03
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_PintorCarteira antigo) => antigo.livre != livre;
}

/// O lugar livre: um círculo tracejado cinzento-esverdeado.
class _CirculoTracejado extends CustomPainter {
  const _CirculoTracejado();

  static const _tracos = 18;

  @override
  void paint(Canvas canvas, Size size) {
    final raio = size.shortestSide / 2;
    final pincel = Paint()
      ..color = CorExtra.contorno
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.5, raio * 0.05)
      ..strokeCap = StrokeCap.round;
    final area = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: raio,
    );
    const passo = 2 * math.pi / _tracos;
    for (var i = 0; i < _tracos; i++) {
      canvas.drawArc(area, i * passo, passo * 0.55, false, pincel);
    }
  }

  @override
  bool shouldRepaint(_CirculoTracejado antigo) => false;
}
