import 'package:flutter/widgets.dart';

import '../../../core/imagens.dart';
import '../../../design/design.dart';
import '../domain/resumo_inicio.dart';

/// Cartão verde «Continua»: a lição em curso, a barra e o botão
/// «Continuar», com o Dondo a flutuar à direita.
class CartaoContinuar extends StatelessWidget {
  const CartaoContinuar({
    super.key,
    required this.licao,
    required this.onContinuar,
  });

  final LicaoEmCurso licao;
  final VoidCallback onContinuar;

  static const _altura = 196.0;

  /// Os 13 dp do texto da lição e o rótulo usam o verde-claro.
  static final _claro = Letra.apoio.copyWith(color: CorExtra.verdeClaro);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(Raio.cartaoGrande),
      child: Container(
        height: _altura,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Cor.verde, CorExtra.verdeNoite],
          ),
        ),
        child: Stack(
          children: [
            // O círculo branco a 8 % no canto de cima.
            Positioned(
              right: -40,
              top: -30,
              child: Container(
                width: 200,
                height: 200,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: CorExtra.brancoCirculo,
                ),
              ),
            ),
            Positioned(
              right: 8,
              bottom: 8,
              child: Image.asset(
                Imagens.mascot('boa'),
                width: 150,
                height: 150,
                fit: BoxFit.contain,
                semanticLabel: 'Dondo',
              ).flutuar(context),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    licao.rotulo,
                    style: Letra.rotulo.copyWith(color: CorExtra.verdeClaro),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    licao.disciplina,
                    style: Letra.destaque.copyWith(color: CorExtra.branco),
                  ),
                  Text(licao.textoLicao, style: _claro),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: 170,
                    child: BarraProgresso(
                      valor: licao.progresso,
                      rotulo: '${licao.textoLicao} de ${licao.disciplina}',
                      altura: 8,
                      cor: CorExtra.branco,
                      corFundo: CorExtra.brancoTrilho,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 20,
              bottom: 18,
              child: Botao.claro(
                'Continuar',
                icone: Icones.jogar,
                onTap: onContinuar,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
