import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../domain/sala.dart';

/// O quadro da Sala: «Entra com o código», o código a giz sublinhado a
/// laranja e o jogo («10 perguntas misturadas»), com o Dondo a acenar em
/// pé na calha. Tocar no quadro copia o código.
class QuadroCodigo extends StatelessWidget {
  const QuadroCodigo({super.key, required this.sala, required this.onCopiar});

  final Sala sala;
  final VoidCallback onCopiar;

  /// Da moldura à calha, como na imagem.
  static const altura = 204.0;

  /// O lado do Dondo e quanto passa da calha para baixo.
  static const _dondo = 150.0;
  static const _abaixoDaCalha = 8.0;

  /// O espaço à direita que o texto deixa para o Dondo.
  static const _lugarDondo = 104.0;

  @override
  Widget build(BuildContext context) {
    final giz = Letra.titulo.copyWith(color: Cor.giz);
    final gizSuave = Letra.botao.copyWith(
      color: Cor.giz.withValues(alpha: 0.8),
      fontWeight: FontWeight.w700,
    );
    return Tocavel(
      onTap: onCopiar,
      rotulo:
          'Entra com o código ${sala.codigo.split('').join(' ')}. '
          '${sala.config.resumo}. Tocar para copiar o código',
      child: SizedBox(
        height: altura + _abaixoDaCalha,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // O Tocavel já diz tudo ao leitor de ecrã.
            ExcludeSemantics(
              child: QuadroEscola(
                altura: altura,
                giz: false,
                desenho: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 14, _lugarDondo, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _Giz(Text('Entra com o código', style: gizSuave)),
                      _Giz(
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              sala.textoCodigo,
                              maxLines: 1,
                              style: giz.copyWith(
                                fontSize: 60,
                                height: 1,
                                letterSpacing: -1.5,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const CustomPaint(
                              size: Size(230, 6),
                              painter: _Sublinhado(),
                            ),
                          ],
                        ),
                      ),
                      _Giz(Text(sala.config.resumo, style: gizSuave)),
                    ],
                  ),
                ),
              ),
            ),
            const Positioned(
              right: 0,
              bottom: 0,
              child: ExcludeSemantics(
                child: DondoReaccao(
                  EstadoDondo.recebe,
                  tamanho: _dondo,
                  adormecerApos: null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Uma linha de giz: encolhe para caber no quadro, que tem altura fixa, mesmo
/// com letra grande.
class _Giz extends StatelessWidget {
  const _Giz(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => Flexible(
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: child,
    ),
  );
}

/// O traço de giz laranja por baixo do código: um pouco torto, como feito à
/// mão.
class _Sublinhado extends CustomPainter {
  const _Sublinhado();

  @override
  void paint(Canvas canvas, Size size) {
    final meio = size.height / 2;
    final traco = Path()
      ..moveTo(2, meio + 1)
      ..quadraticBezierTo(size.width * 0.3, meio - 1.5, size.width * 0.55, meio)
      ..quadraticBezierTo(size.width * 0.8, meio + 1.5, size.width - 2, meio);
    canvas.drawPath(
      traco,
      Paint()
        ..color = Color.lerp(Cor.giz, Cor.laranja, 0.55)!
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.height * 0.7
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_Sublinhado antigo) => false;
}
