import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/rotas.dart';
import '../../../design/design.dart';
import '../controlador_mundo.dart';
import 'foto_com_veu.dart';

/// O cartão «Volta ao mundo» por cima dos cadernos (`2-disciplinas`): 96
/// de altura (ou mais, com a letra grande), com fotografia. Abre a Volta ao mundo.
class CartaoVolta extends ConsumerWidget {
  const CartaoVolta({super.key});

  static const altura = 96.0;

  /// A foto do cartão: o Bazaruto visto do ar.
  static const _foto = 'lugares/v_bazaruto.jpg';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final volta = ref.watch(voltaProvider).value;
    final seguinte = volta?.aSeguir;
    final texto = switch (volta) {
      null => 'Começa em Moçambique',
      _ when volta.feitos.isEmpty => 'Começa em Moçambique',
      _ when seguinte == null => 'Deste a volta ao mundo!',
      _ => 'A seguir: ${seguinte.nome}',
    };
    return Tocavel(
      onTap: () => context.push(Rotas.mundo),
      rotulo: 'Volta ao mundo. $texto',
      // 96 de altura; com a letra grande cresce.
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: altura),
        child: FotoComVeu(
          foto: _foto,
          veuEmCima: false,
          raio: Raio.cartaoGrande,
          padding: const EdgeInsets.fromLTRB(20, 10, 16, 10),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Volta ao mundo',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Letra.tituloAba.copyWith(
                    fontSize: 24,
                    color: CorExtra.branco,
                  ),
                ),
                Text(
                  texto,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Letra.opcao.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: CorExtra.branco,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
