import 'package:flutter/widgets.dart';

import '../../../core/imagens.dart';
import '../../../design/design.dart';

/// Cartão com foto «Desafia a tua turma». O cartão inteiro abre o criar
/// sala; a pílula laranja «Criar sala» só o indica.
class CartaoSala extends StatelessWidget {
  const CartaoSala({super.key, required this.onTap});

  final VoidCallback onTap;

  static const _altura = 156.0;

  /// `object-position: 75% 60%`.
  static const _enquadramento = Alignment(0.5, 0.2);

  /// `filter: brightness(1.25)`.
  static const _maisLuz = ColorFilter.matrix([
    1.25, 0, 0, 0, 0, //
    0, 1.25, 0, 0, 0, //
    0, 0, 1.25, 0, 0, //
    0, 0, 0, 1, 0, //
  ]);

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      rotulo: 'Desafia a tua turma. Cria uma sala e partilha o código.',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Raio.cartaoFoto),
        child: SizedBox(
          height: _altura,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColorFiltered(
                colorFilter: _maisLuz,
                child: Image.asset(
                  Imagens.file('foto_patio.jpg'),
                  fit: BoxFit.cover,
                  alignment: _enquadramento,
                ),
              ),
              // Véu escuro da esquerda, para o texto se ler.
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: CorExtra.veuFoto,
                    stops: [0, 0.52, 0.78],
                  ),
                ),
              ),
              Positioned(
                left: 18,
                top: 18,
                width: 190,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Desafia a tua turma',
                      style: Letra.tituloCartao.copyWith(
                        color: CorExtra.branco,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Cria uma sala e partilha o código.',
                      style: Letra.pequena.copyWith(
                        fontWeight: FontWeight.w400,
                        color: CorExtra.brancoSuave,
                      ),
                    ),
                  ],
                ),
              ),
              const Positioned(left: 18, bottom: 16, child: _CriarSala()),
            ],
          ),
        ),
      ),
    );
  }
}

/// A pílula laranja: 36 de altura, cantos de 12.
class _CriarSala extends StatelessWidget {
  const _CriarSala();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Cor.laranja,
        borderRadius: BorderRadius.circular(Raio.botaoPequeno),
      ),
      child: Text(
        'Criar sala',
        style: Letra.contador.copyWith(fontWeight: FontWeight.w800),
      ),
    );
  }
}
