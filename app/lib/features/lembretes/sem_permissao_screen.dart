import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../design/design.dart';
import 'servico_lembretes.dart';

/// SemPermissao: o aluno não deixou as notificações. A app funciona na
/// mesma; pode ligá-las nas definições do Android.
class EcraSemPermissao extends ConsumerWidget {
  const EcraSemPermissao({super.key, required this.depois});

  /// Para onde segue «Continuar sem lembretes» (o Caminho).
  final String depois;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return EcraPasso(
      titulo: 'Lembretes',
      onVoltar: () => context.voltarOuIr(depois),
      filhos: const [
        Spacer(),
        BlocoMascote(
          imagem: 'masc_sono.png',
          tamanho: 170,
          titulo: 'Lembretes desligados',
          texto:
              'A DONDZA funciona na mesma. Podes ativá-los nas definições '
              'do Android.',
        ),
        Spacer(),
      ],
      rodape: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Botao(
            'Abrir definições',
            relevo: true,
            onTap: () =>
                semFalhar(ref.read(servicoLembretesProvider).abrirDefinicoes),
          ),
          const SizedBox(height: 8),
          Botao.texto(
            'Continuar sem lembretes',
            onTap: () => context.go(depois),
          ),
        ],
      ),
    );
  }
}
