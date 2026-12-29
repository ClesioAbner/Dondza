import 'package:flutter/widgets.dart';

import '../../../design/design.dart';

/// A folha do desafio (`6-jogar/5-desafia-um-amigo`): papel pautado,
/// rasgado em cima, um pouco torto, com «Para Nelson», a frase em grande,
/// a tua assinatura a verde e um lápis.
class FolhaDesafio extends StatelessWidget {
  const FolhaDesafio({
    super.key,
    required this.para,
    required this.frase,
    required this.assinatura,
  });

  final String para;
  final String frase;
  final String assinatura;

  static const _margem = 46.0;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Para $para: $frase. $assinatura',
      container: true,
      child: ExcludeSemantics(
        child: Transform.rotate(
          angle: -0.02,
          child: DecoratedBox(
            decoration: const BoxDecoration(boxShadow: Sombra.flutuante),
            child: ClipPath(
              clipper: const _Rasgado(),
              child: CustomPaint(
                painter: const _Papel(margem: _margem),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(_margem + 18, 34, 18, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Para $para',
                        style: Letra.corpo.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Cor.textoSecundario,
                        ),
                      ),
                      const SizedBox(height: 8),
                      AnimatedSwitcher(
                        duration: context.semMovimento
                            ? Duration.zero
                            : Movimento.entrada,
                        child: Text(
                          frase,
                          key: ValueKey(frase),
                          style: Letra.tituloAba.copyWith(
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1.4,
                            height: 1.25,
                          ),
                        ),
                      ),
                      const SizedBox(height: 70),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Text(
                              assinatura,
                              style: Letra.tituloCartao.copyWith(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Cor.verde,
                              ),
                            ),
                          ),
                          const Imagem(
                            'modo_sozinho.svg',
                            largura: 86,
                            altura: 86,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// O papel: branco, linhas de 44 em 44 e a margem vermelha.
class _Papel extends CustomPainter {
  const _Papel({required this.margem});

  final double margem;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = CorExtra.branco);
    final linha = Paint()
      ..color = CorExtra.pauta
      ..strokeWidth = 1.2;
    for (var y = 58.0; y < size.height; y += 44) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linha);
    }
    canvas.drawLine(
      Offset(margem, 0),
      Offset(margem, size.height),
      Paint()
        ..color = CorExtra.margemCaderno
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_Papel antigo) => antigo.margem != margem;
}

/// O bordo de cima rasgado, sempre igual.
class _Rasgado extends CustomClipper<Path> {
  const _Rasgado();

  /// A altura de cada dente, da esquerda para a direita.
  static const _dentes = <double>[
    3,
    9,
    4,
    11,
    5,
    8,
    2,
    10,
    6,
    3,
    9,
    5,
    12,
    4,
    7,
  ];

  @override
  Path getClip(Size size) {
    final passo = size.width / (_dentes.length - 1);
    final path = Path()..moveTo(0, _dentes.first);
    for (var i = 1; i < _dentes.length; i++) {
      path.lineTo(passo * i, _dentes[i]);
    }
    return path
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(_Rasgado antigo) => false;
}
