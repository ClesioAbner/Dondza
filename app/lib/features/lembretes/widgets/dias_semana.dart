import 'package:material_ui/material_ui.dart';

import '../../../core/conta/lembretes.dart';
import '../../../design/design.dart';

/// «Em que dias»: S T Q Q S S D. O escolhido é cheio, verde; o outro tem só
/// o contorno (o estado também se ouve: «segunda, escolhido»).
class DiasSemana extends StatelessWidget {
  const DiasSemana({super.key, required this.dias, required this.onTocar});

  final Set<int> dias;
  final ValueChanged<int> onTocar;

  static const _lado = 44.0;

  // Sem LayoutBuilder: o ecrã mede a altura dos filhos (IntrinsicHeight).
  // Cada dia fica com um sétimo da largura; o círculo tem 44 e encolhe
  // num ecrã estreito.
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var dia = 1; dia <= 7; dia++)
          Expanded(
            child: Tocavel(
              onTap: () => onTocar(dia),
              rotulo: Lembretes.nomesDias[dia - 1],
              escolhido: dias.contains(dia),
              child: SizedBox(
                height: Altura.toque,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: _lado,
                      maxHeight: _lado,
                    ),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: _Dia(
                        letra: Lembretes.letrasDias[dia - 1],
                        escolhido: dias.contains(dia),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Dia extends StatelessWidget {
  const _Dia({required this.letra, required this.escolhido});

  final String letra;
  final bool escolhido;

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;
    return AnimatedContainer(
      duration: context.semMovimento ? Duration.zero : Movimento.interruptor,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: escolhido ? cores.verdeCheio : null,
        border: escolhido ? null : Border.all(color: cores.contorno),
      ),
      child: Text(
        letra,
        style: context.letra.seccao.copyWith(
          color: escolhido ? CorExtra.branco : cores.textoSecundario,
        ),
      ),
    );
  }
}
