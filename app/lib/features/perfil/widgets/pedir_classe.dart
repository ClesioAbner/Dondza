import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/account/controlador_conta.dart';
import '../../../core/account/objectivo.dart';
import '../../../design/design.dart';
import '../../conta/widgets/folha_classe.dart';

/// «Qual é a tua classe?»: o registo já não pede a classe, por isso o Perfil
/// pede-a com um cartão até a pessoa a escolher. Tocar abre a folha Classe
/// e guarda logo a escolha; o cartão desaparece.
class PedirClasse extends ConsumerWidget {
  const PedirClasse({super.key});

  static const _titulo = 'Qual é a tua classe?';

  Future<void> _escolher(BuildContext context, WidgetRef ref) async {
    final classe = await abrirFolhaClasse(context, atual: Classes.omissao);
    if (classe == null) return;
    ref
        .read(contaProvider.notifier)
        .update((p) => p.copyWith(grade: Classes.porExtenso(classe)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Cartao(
      sombra: Sombra.suave,
      rotulo: '$_titulo Escolher a classe',
      onTap: () => _escolher(context, ref),
      padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
      child: Row(
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              color: CorExtra.verdeClaro,
              shape: BoxShape.circle,
            ),
            child: SizedBox.square(
              dimension: 44,
              child: Center(
                child: Icone(Icones.estudar, cor: Cor.verdeEscuro, tamanho: 22),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(_titulo, style: Letra.botao),
                const SizedBox(height: 2),
                Text(
                  'Fica no teu perfil. Podes mudá-la quando quiseres.',
                  style: Letra.corpo.copyWith(
                    fontSize: 14,
                    color: Cor.textoSecundario,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icone(Icones.seguinte, cor: Cor.textoSecundario, tamanho: 20),
        ],
      ),
    );
  }
}
