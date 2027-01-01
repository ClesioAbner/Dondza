import 'package:material_ui/material_ui.dart';

import '../../../core/conta/lembretes.dart';
import '../../../design/design.dart';

/// O cartão verde da hora (`2-lembretes`): a frase dos dias, o interruptor,
/// a hora grande e «Mudar a hora». Desligado, a hora fica apagada.
class CartaoHora extends StatelessWidget {
  const CartaoHora({
    super.key,
    required this.lembretes,
    required this.onLigar,
    required this.onMudarHora,
  });

  final Lembretes lembretes;
  final ValueChanged<bool> onLigar;
  final VoidCallback onMudarHora;

  static const _raio = 28.0;

  @override
  Widget build(BuildContext context) {
    final activo = lembretes.activo;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.cores.cartaoVerde,
        borderRadius: BorderRadius.circular(_raio),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    lembretes.frase,
                    style: context.letra.corpo.copyWith(
                      color: CorExtra.brancoSuave,
                    ),
                  ),
                ),
                Interruptor(
                  ligado: activo,
                  rotulo: 'Lembrete',
                  sobreCartao: true,
                  onChanged: onLigar,
                ),
              ],
            ),
            Semantics(
              label: 'Às ${lembretes.textoHora}',
              excludeSemantics: true,
              child: AnimatedOpacity(
                opacity: activo ? 1 : 0.45,
                duration: context.semMovimento
                    ? Duration.zero
                    : Movimento.interruptor,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    lembretes.textoHora,
                    style: context.letra.pergunta.copyWith(
                      fontSize: 64,
                      height: 1.05,
                      fontWeight: FontWeight.w900,
                      color: CorExtra.branco,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Botao.claro('Mudar a hora', onTap: onMudarHora),
          ],
        ),
      ),
    );
  }
}
