import 'package:flutter/widgets.dart';

import '../../../design/design.dart';

/// «Desafia a tua turma» (design → 1-inicio): a fotografia de 132, a toda
/// a largura, com o título em baixo. Toda a área abre o criar sala.
class CartaoSala extends StatelessWidget {
  const CartaoSala({super.key, required this.onTap});

  final VoidCallback onTap;

  static const _altura = 132.0;

  /// Os alunos ficam à direita, longe do título.
  static const _enquadramento = Alignment(0.3, -0.2);

  static const _titulo = TextStyle(
    fontFamily: Letra.familia,
    fontSize: 22,
    fontWeight: FontWeight.w800,
    height: 1.14,
    letterSpacing: -0.6,
    color: CorExtra.branco,
  );

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      rotulo: 'Desafia a tua turma. Criar sala.',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Raio.cartaoFoto),
        child: SizedBox(
          height: _altura,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                Imagem.caminho('inicio_turma.jpg'),
                fit: BoxFit.cover,
                alignment: _enquadramento,
                cacheWidth: 1080,
              ),
              // Véu escuro da esquerda, para o título se ler.
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: CorExtra.veuFoto,
                    stops: [0, 0.52, 0.78],
                  ),
                ),
              ),
              const Positioned(
                left: 20,
                bottom: 14,
                child: ExcludeSemantics(
                  child: Text('Desafia a\ntua turma', style: _titulo),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
