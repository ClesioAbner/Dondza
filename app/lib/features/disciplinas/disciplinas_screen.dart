import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import 'data/repositorio_quiz.dart';
import 'widgets/cartao_disciplina_grelha.dart';

/// Outras: as 12 disciplinas numa grelha de 3 e o Duelo de bandeiras.
class EcraDisciplinas extends ConsumerWidget {
  const EcraDisciplinas({super.key});

  /// `gap: 10px` da grelha.
  static const _intervalo = 10.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final disciplinas = ref.watch(disciplinasProvider);
    return EcraPasso(
      onVoltar: () => context.popOrGo(Rotas.inicio),
      titulo: 'Disciplinas',
      margem: Margem.abas,
      filhos: switch (disciplinas) {
        AsyncData(:final value) => [
          const SizedBox(height: 6),
          for (var linha = 0; linha * 3 < value.length; linha++) ...[
            if (linha > 0) const SizedBox(height: _intervalo),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var coluna = 0; coluna < 3; coluna++) ...[
                    if (coluna > 0) const SizedBox(width: _intervalo),
                    Expanded(
                      child: switch (linha * 3 + coluna) {
                        final i when i < value.length => CartaoDisciplinaGrelha(
                          disciplina: value[i],
                          onTap: () =>
                              context.push(Rotas.disciplina(value[i].id)),
                        ).entrar(context, atraso: _atraso(i)),
                        _ => const SizedBox.shrink(),
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          CartaoDuelo(onTap: () => context.push(Rotas.bandeiras))
              .entrar(context, atraso: _atraso(value.length)),
          const Spacer(),
        ],
        AsyncError() => [
          Expanded(
            child: ErroCarregar(
              onTentar: () => ref.invalidate(disciplinasProvider),
            ),
          ),
        ],
        _ => const [Expanded(child: ACarregar())],
      },
    );
  }

  /// `--d` dos HTML: 30 ms entre cartões.
  static Duration _atraso(int i) => Duration(milliseconds: 30 * i);
}
