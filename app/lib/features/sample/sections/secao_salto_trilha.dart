import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/rotas.dart';
import '../../../core/nivel_trilha.dart';
import '../../../core/progress/controlador_progresso.dart';
import '../../../core/progress/posicao_trilha.dart';
import '../../../core/widgets/componentes.dart';
import 'secao_amostra.dart';

/// Atalhos para testar a trilha no telemóvel sem jogar as lições todas:
/// põem o convidado num nível e passo e abrem a aba Trilha.
class SecaoSaltoTrilha extends ConsumerWidget {
  const SecaoSaltoTrilha({super.key});

  static const _jumps = [
    ('T02 · Iniciante, lição 2', PosicaoTrilha(step: 1)),
    ('T01 · Médio, lição 3', PosicaoTrilha(level: NivelTrilha.medio, step: 2)),
    (
      'T01 · Médio, teste final (→ X02)',
      PosicaoTrilha(level: NivelTrilha.medio, step: 6),
    ),
    (
      'T03 · Difícil, lição 2',
      PosicaoTrilha(level: NivelTrilha.dificil, step: 1),
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SecaoAmostra(
      title: 'TESTES DA TRILHA',
      children: [
        for (final (label, position) in _jumps)
          Botao(
            label: label,
            variant: TipoBotao.outlined,
            onPressed: () {
              ref.read(progressoProvider.notifier).jumpTo(position);
              context.go(Rotas.trilha);
            },
          ),
      ],
    );
  }
}
