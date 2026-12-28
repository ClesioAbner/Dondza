import 'package:flutter/widgets.dart';

import '../../../core/imagens.dart';
import '../../../design/design.dart';

/// Cartão com foto «Desafia a tua turma» (`actualizacao-fluxo → 1-inicio`).
/// O cartão inteiro abre o criar sala; o botão branco «Criar sala» só o
/// indica.
class CartaoSala extends StatelessWidget {
  const CartaoSala({super.key, required this.onTap});

  final VoidCallback onTap;

  static const _altura = 168.0;

  /// `object-position: 75% 60%`.
  static const _enquadramento = Alignment(0.5, 0.2);

  /// `filter: brightness(1.25)`.
  static const _maisLuz = ColorFilter.matrix([
    1.25, 0, 0, 0, 0, //
    0, 1.25, 0, 0, 0, //
    0, 0, 1.25, 0, 0, //
    0, 0, 0, 1, 0, //
  ]);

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
              const Positioned(
                left: 20,
                top: 16,
                child: ExcludeSemantics(
                  child: Text('Desafia a\ntua turma', style: _titulo),
                ),
              ),
              const Positioned(left: 20, bottom: 15, child: _CriarSala()),
            ],
          ),
        ),
      ),
    );
  }
}

/// O botão branco com letra verde: 48 de altura, cantos de 16.
class _CriarSala extends StatelessWidget {
  const _CriarSala();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: CorExtra.branco,
        borderRadius: BorderRadius.circular(Raio.campo),
      ),
      child: Text(
        'Criar sala',
        style: Letra.opcao.copyWith(
          fontWeight: FontWeight.w800,
          color: Cor.verde,
        ),
      ),
    );
  }
}
