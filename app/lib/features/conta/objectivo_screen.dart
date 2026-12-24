import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/account/objectivo.dart';
import '../../design/design.dart';
import 'rascunho_conta.dart';

/// Objectivo: «O que queres melhorar primeiro?», com 3 escolhas.
class EcraObjectivo extends ConsumerWidget {
  const EcraObjectivo({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final escolhido = ref.watch(rascunhoContaProvider).objective;
    return EcraPasso(
      onVoltar: () => context.popOrGo(Rotas.criarPerfil),
      filhos: [
        const SizedBox(height: 4),
        const TituloEcra('O que queres melhorar primeiro?'),
        const SizedBox(height: 12),
        for (final (i, objectivo) in Objectivo.values.indexed) ...[
          const SizedBox(height: 12),
          CartaoEscolha(
            imagem: objectivo.imagem,
            titulo: objectivo.titulo,
            detalhe: objectivo.detalhe,
            escolhido: objectivo == escolhido,
            onTap: () => ref
                .read(rascunhoContaProvider.notifier)
                .mudar((r) => r.copyWith(objective: objectivo)),
          ).entrar(context, atraso: Duration(milliseconds: 100 + 80 * i)),
        ],
        const SizedBox(height: 16),
        const Spacer(),
      ],
      rodape: Botao(
        'Seguinte',
        relevo: true,
        onTap: () => context.push(Rotas.dados),
      ),
    );
  }
}
