import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/rotas.dart';
import '../../../design/design.dart';
import '../controlador_mundo.dart';
import 'foto_com_veu.dart';

/// O cartão «Volta ao mundo» por cima das disciplinas: 104 de altura (ou
/// mais, com a letra grande), com fotografia, raio de 22 e a seta. Abre a Volta ao mundo.
class CartaoVolta extends ConsumerWidget {
  const CartaoVolta({super.key});

  static const altura = 104.0;

  /// A foto do cartão: o Bazaruto visto do ar.
  static const _foto = 'lugares/v_bazaruto.jpg';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final volta = ref.watch(voltaProvider).value;
    final seguinte = volta?.aSeguir;
    final texto = switch (volta) {
      null => 'Começa em Moçambique',
      _ when volta.certas.isEmpty => 'Começa em Moçambique',
      // O número vem dos dados: conta-se, não se escreve.
      _ when seguinte == null =>
        'Já conheces os ${volta.lugares.length} lugares',
      _ => 'A seguir: ${seguinte.nome}',
    };
    return Tocavel(
      onTap: () => context.push(Rotas.mundo),
      rotulo: 'Volta ao mundo. $texto',
      // 104 de altura; com a letra grande cresce.
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: altura),
        child: FotoComVeu(
          foto: _foto,
          veuEmCima: false,
          raio: Raio.lista,
          padding: const EdgeInsets.fromLTRB(20, 10, 16, 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Volta ao mundo',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.letra.tituloAba.copyWith(
                        fontSize: 24,
                        color: CorExtra.branco,
                      ),
                    ),
                    Text(
                      texto,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.letra.opcao.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: CorExtra.branco,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icone(Icones.seguinte, cor: CorExtra.branco),
            ],
          ),
        ),
      ),
    );
  }
}
