import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../progresso/widgets/lapis_semana.dart';

/// Os quatro lápis da Meta diária, cada um da altura da sua meta. O
/// escolhido é laranja e tem o número num quadrado escuro (também se ouve:
/// «10 perguntas, escolhido»).
class LapisMeta extends StatelessWidget {
  const LapisMeta({
    super.key,
    required this.metas,
    required this.escolhida,
    required this.onEscolher,
  });

  final List<int> metas;
  final int escolhida;
  final ValueChanged<int> onEscolher;

  static const _alto = 200.0;
  static const _ponta = 34.0;
  static const _largura = 52.0;

  @override
  Widget build(BuildContext context) {
    final maior = metas.reduce((a, b) => a > b ? a : b);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.cores.cartao,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: context.cores.contornoBloco),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 24, 12, 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final meta in metas)
              Expanded(
                child: Tocavel(
                  onTap: () => onEscolher(meta),
                  rotulo: '$meta perguntas',
                  escolhido: meta == escolhida,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: _largura,
                        height: _ponta + (_alto - _ponta) * meta / maior,
                        child: CustomPaint(
                          painter: PintorLapis(
                            cores: meta == escolhida
                                ? CorExtra.lapisLaranja
                                : CorExtra.lapisVerde,
                            ponta: _ponta,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _Rotulo(meta: meta, escolhido: meta == escolhida),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Rotulo extends StatelessWidget {
  const _Rotulo({required this.meta, required this.escolhido});

  final int meta;
  final bool escolhido;

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;
    return Container(
      constraints: const BoxConstraints(minWidth: 52, minHeight: 40),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: escolhido
          ? BoxDecoration(
              color: cores.texto,
              borderRadius: BorderRadius.circular(12),
            )
          : null,
      child: Text(
        '$meta',
        style: context.letra.titulo.copyWith(
          fontSize: 22,
          color: escolhido ? cores.fundo : cores.textoSecundario,
        ),
      ),
    );
  }
}
