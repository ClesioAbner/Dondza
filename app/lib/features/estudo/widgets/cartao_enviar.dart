import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import 'apontamentos.dart';

/// O cartão verde de Estudar: «Marra com os teus apontamentos», a pílula
/// branca «Enviar PDF ou Word» e duas folhas de apontamentos à direita,
/// cortadas pelo cartão. Todo o cartão abre a folha Enviar.
class CartaoEnviar extends StatelessWidget {
  const CartaoEnviar({super.key, required this.onTap});

  final VoidCallback onTap;

  /// Até esta escala da letra, as folhas cabem ao lado do título.
  static const _escalaComFolhas = 1.3;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      rotulo: 'Enviar PDF ou Word',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Raio.cartaoGrande),
        child: ColoredBox(
          color: context.cores.cartaoVerdeVivo,
          child: Stack(
            children: [
              // Com letra grande, o título branco cairia sobre as folhas brancas.
              if (MediaQuery.textScalerOf(context).scale(1) <= _escalaComFolhas)
                const Positioned.fill(child: _Folhas()),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      // Parte como no desenho; com letra grande, parte mais.
                      'Marra com os\nteus apontamentos',
                      style: context.letra.tituloAba.copyWith(
                        fontSize: 28,
                        color: CorExtra.branco,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 40),
                    const _Pilula(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// As duas folhas inclinadas, encostadas à direita e ao fundo.
class _Folhas extends StatelessWidget {
  const _Folhas();

  static const _largura = 100.0;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Positioned(
          right: -42,
          top: 30,
          child: Transform.rotate(
            angle: 0.13,
            child: const Apontamentos(largura: _largura, linhas: 8),
          ),
        ),
        Positioned(
          right: 52,
          top: 108,
          child: Transform.rotate(
            angle: -0.07,
            child: const Apontamentos(largura: _largura, linhas: 8),
          ),
        ),
      ],
    );
  }
}

/// «↑ Enviar PDF ou Word» numa pílula branca de 52.
class _Pilula extends StatelessWidget {
  const _Pilula();

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: context.cores.botaoClaroFundo,
        borderRadius: BorderRadius.circular(Raio.botao),
        boxShadow: Sombra.cartao,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icone(
            Icones.subir,
            cor: Cor.laranja,
            tamanho: 22,
            espessura: 3,
          ),
          const SizedBox(width: 14),
          Flexible(
            child: Text(
              'Enviar PDF ou Word',
              style: context.letra.botao.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: context.cores.botaoClaroTexto,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
