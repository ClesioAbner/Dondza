import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../disciplinas/domain/disciplina.dart';
import '../domain/boletim.dart';

/// O Boletim: a fita no alto, uma linha por disciplina com a nota de 0 a
/// 20, a média e o carimbo.
class CartaoBoletim extends StatelessWidget {
  const CartaoBoletim({
    super.key,
    required this.boletim,
    required this.disciplinas,
  });

  final Boletim boletim;

  /// Pelo id curto (`mat`): o nome e a capa de cada linha.
  final Map<String, Disciplina> disciplinas;

  @override
  Widget build(BuildContext context) {
    final carimbo = boletim.carimbo;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.cores.cartao,
        borderRadius: const BorderRadius.all(Radius.circular(Raio.campo)),
        boxShadow: Sombra.cartao,
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(Raio.campo)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(
              height: 7,
              child: CustomPaint(painter: _PintorFita()),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          'Boletim',
                          style: context.letra.tituloAba.copyWith(
                            fontSize: 26,
                            letterSpacing: -1.2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          boletim.subtitulo,
                          textAlign: TextAlign.end,
                          style: context.letra.legenda.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  for (final nota in boletim.notas)
                    _Linha(
                      nota: nota,
                      disciplina: disciplinas[nota.disciplina],
                    ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Semantics(
                          label: 'Média: ${boletim.media} em 20',
                          container: true,
                          excludeSemantics: true,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Média',
                                style: context.letra.legenda.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${boletim.media}',
                                style: context.letra.tituloAba.copyWith(
                                  fontSize: 50,
                                  height: 1.05,
                                  letterSpacing: -3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (carimbo != null) CarimboBoletim(carimbo),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Uma disciplina: a capa, o nome, as certas e a nota.
class _Linha extends StatelessWidget {
  const _Linha({required this.nota, required this.disciplina});

  final NotaDisciplina nota;
  final Disciplina? disciplina;

  @override
  Widget build(BuildContext context) {
    final nome = disciplina?.nome ?? nota.disciplina;
    final capa = disciplina?.capa;
    return Semantics(
      label:
          '$nome: ${nota.nota} em 20, ${nota.certas} certas '
          'de ${nota.respostas}',
      container: true,
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 51),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: context.cores.linha, width: 1),
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            SizedBox.square(
              dimension: 32,
              child: capa == null
                  ? null
                  : Imagem(capa, largura: 32, altura: 32, reduzir: true),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 5,
              child: Text(
                nome,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.letra.tituloCartao.copyWith(fontSize: 16),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 3,
              child: Text(
                nota.textoRespostas,
                style: context.letra.corpo.copyWith(
                  color: context.cores.textoSecundario,
                ),
              ),
            ),
            SizedBox(
              width: 44,
              child: Text(
                '${nota.nota}',
                textAlign: TextAlign.end,
                style: context.letra.tituloAba.copyWith(
                  fontSize: 28,
                  letterSpacing: -1.5,
                  color: nota.positiva
                      ? context.cores.verde
                      : context.cores.erro,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A fita do alto: verde, com marcas laranja e claras alternadas.
class _PintorFita extends CustomPainter {
  const _PintorFita();

  static const _entre = 24.0;
  static const _marca = 6.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Cor.verde);
    var i = 0;
    for (var x = _entre * 0.75; x < size.width; x += _entre, i++) {
      canvas.drawRect(
        Rect.fromLTWH(x, 0, _marca, size.height),
        Paint()..color = i.isEven ? Cor.laranja : CorExtra.pinta,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorFita antes) => false;
}

/// O carimbo laranja, um pouco torto: «DONDZA ★ MOÇAMBIQUE» à volta e a
/// média por extenso ao meio («BOM»).
class CarimboBoletim extends StatelessWidget {
  const CarimboBoletim(this.carimbo, {super.key});

  final Carimbo carimbo;

  static const lado = 108.0;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Carimbo: ${carimbo.texto}',
      image: true,
      child: CustomPaint(
        size: const Size.square(lado),
        painter: _PintorCarimbo(carimbo.texto.toUpperCase()),
      ),
    );
  }
}

class _PintorCarimbo extends CustomPainter {
  const _PintorCarimbo(this.texto);

  final String texto;

  static const _volta = 'DONDZA ★ MOÇAMBIQUE ★ DONDZA ★ ';
  static const _tinta = Color(0xD9EA580C);

  @override
  void paint(Canvas canvas, Size size) {
    final centro = size.center(Offset.zero);
    final raio = size.width / 2;
    final traco = Paint()
      ..color = _tinta
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6;
    canvas
      ..save()
      ..translate(centro.dx, centro.dy)
      ..rotate(-12 * math.pi / 180)
      ..drawCircle(Offset.zero, raio - 2, traco)
      ..drawCircle(Offset.zero, raio * 0.6, traco);

    // As letras à volta, cada uma virada para fora.
    const estilo = TextStyle(
      fontFamily: Letra.familia,
      fontSize: 12,
      fontWeight: FontWeight.w800,
      color: _tinta,
    );
    final letras = _volta.characters.toList();
    final passo = 2 * math.pi / letras.length;
    for (final (i, letra) in letras.indexed) {
      final pintor = TextPainter(
        text: TextSpan(text: letra, style: estilo),
        textDirection: TextDirection.ltr,
      )..layout();
      canvas
        ..save()
        ..rotate(i * passo)
        ..translate(-pintor.width / 2, -raio + 5);
      pintor
        ..paint(canvas, Offset.zero)
        ..dispose();
      canvas.restore();
    }

    // A palavra do meio, a caber no círculo de dentro.
    final meio = TextPainter(
      text: TextSpan(
        text: texto,
        style: estilo.copyWith(fontSize: 22, fontWeight: FontWeight.w900),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    final cabe = raio * 1.1;
    final escala = meio.width > cabe ? cabe / meio.width : 1.0;
    canvas.scale(escala);
    meio
      ..paint(canvas, Offset(-meio.width / 2, -meio.height / 2))
      ..dispose();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PintorCarimbo antes) => antes.texto != texto;
}
