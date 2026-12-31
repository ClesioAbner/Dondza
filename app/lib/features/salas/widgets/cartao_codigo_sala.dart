import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';

/// O cartão verde da sala (`6-sala-de-…`): «Código da sala», o código em
/// 52/800 e o ícone de copiar; tocar no código também o copia. Por baixo,
/// «Convidar», que desaparece com a sala cheia.
class CartaoCodigoSala extends StatelessWidget {
  const CartaoCodigoSala({
    super.key,
    required this.codigo,
    required this.onCopiar,
    this.onConvidar,
  });

  /// «482 915».
  final String codigo;
  final VoidCallback onCopiar;

  /// `null` esconde «Convidar» (a sala está cheia).
  final VoidCallback? onConvidar;

  @override
  Widget build(BuildContext context) {
    final onConvidar = this.onConvidar;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        color: context.cores.cartaoVerde,
        borderRadius: BorderRadius.circular(Raio.foco),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 6, right: Altura.toque),
                child: Tocavel(
                  onTap: onCopiar,
                  rotulo: 'Código da sala, $codigo. Tocar para copiar',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Código da sala',
                        style: context.letra.corpo.copyWith(
                          fontSize: 15,
                          color: CorExtra.textoSobreVerde,
                        ),
                      ),
                      Text(
                        codigo,
                        maxLines: 1,
                        style: context.letra.pergunta.copyWith(
                          fontSize: 52,
                          height: 1.1,
                          letterSpacing: -1.5,
                          color: CorExtra.branco,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (onConvidar != null) ...[
                const SizedBox(height: 16),
                Botao.branco('Convidar', onTap: onConvidar),
              ],
            ],
          ),
          Positioned(
            top: -10,
            right: -8,
            child: BotaoIcone(
              icone: Icones.copiar,
              rotulo: 'Copiar o código',
              cor: CorExtra.branco,
              onTap: onCopiar,
            ),
          ),
        ],
      ),
    );
  }
}
