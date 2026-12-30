import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../domain/estudo.dart';

/// Onde se vai buscar o recorte de uma figura (o endereço vem do
/// servidor). Nos testes, uma imagem do disco.
final imagemFiguraProvider = Provider<ImageProvider Function(String url)>(
  (_) => NetworkImage.new,
);

/// A figura de uma pergunta (`5-pergunta-com-figura`): o recorte do
/// documento num cartão branco e, se vier a posição, o círculo laranja da
/// app por cima. Tocar abre-a em grande, com zoom.
class FiguraDocumento extends ConsumerWidget {
  const FiguraDocumento(this.figura, {super.key, this.alturaMaxima = 220});

  final FiguraPergunta figura;

  /// Depois de responder, a figura encolhe para caber a folha de baixo.
  final double alturaMaxima;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imagem = ref.watch(imagemFiguraProvider)(figura.url);
    return Semantics(
      button: true,
      image: true,
      label: 'A figura do teu documento. Toca para ver em grande.',
      child: Tocavel(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            fullscreenDialog: true,
            builder: (_) => _FiguraGrande(figura: figura, imagem: imagem),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: context.cores.cartao,
            borderRadius: BorderRadius.circular(6),
            boxShadow: Sombra.suave,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: alturaMaxima),
              child: AspectRatio(
                aspectRatio: figura.largura / figura.altura,
                child: _ComCirculo(figura: figura, imagem: imagem),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// O recorte e o círculo, na mesma proporção.
class _ComCirculo extends StatelessWidget {
  const _ComCirculo({required this.figura, required this.imagem});

  final FiguraPergunta figura;
  final ImageProvider imagem;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: figura.temCirculo ? _Circulo(figura) : null,
      child: Image(
        image: imagem,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => ColoredBox(color: context.cores.esqueleto),
      ),
    );
  }
}

/// O círculo laranja: [FiguraPergunta.x], [FiguraPergunta.y] e
/// [FiguraPergunta.raio] em fracções da largura e da altura.
class _Circulo extends CustomPainter {
  const _Circulo(this.figura);

  final FiguraPergunta figura;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      Offset(figura.x! * size.width, figura.y! * size.height),
      figura.raio! * size.width,
      Paint()
        ..color = Cor.laranja
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(_Circulo antes) => antes.figura != figura;
}

/// A figura em grande, com zoom; o × fecha.
class _FiguraGrande extends StatelessWidget {
  const _FiguraGrande({required this.figura, required this.imagem});

  final FiguraPergunta figura;
  final ImageProvider imagem;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.cores.cartao,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 8),
                child: BotaoIcone(
                  icone: Icones.fechar,
                  rotulo: 'Fechar',
                  onTap: () => Navigator.of(context).pop(),
                ),
              ),
            ),
            Expanded(
              child: InteractiveViewer(
                maxScale: 5,
                child: Center(
                  child: AspectRatio(
                    aspectRatio: figura.largura / figura.altura,
                    child: _ComCirculo(figura: figura, imagem: imagem),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
