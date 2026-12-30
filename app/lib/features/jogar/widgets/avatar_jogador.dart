import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/conta/controlador_conta.dart';
import '../../../design/design.dart';
import '../../perfil/widgets/foto_perfil.dart';
import '../data/repositorio_amigos.dart';
import '../domain/jogador.dart';

/// O [Avatar] de quem joga: tu (o teu perfil), o Dondo (a cara dele, sobre
/// menta) ou outra pessoa (a fotografia dela ou a primeira letra). A fotografia
/// de quem denunciaste fica logo escondida.
class AvatarJogador extends ConsumerWidget {
  const AvatarJogador(this.jogador, {super.key, required this.tamanho});

  final Jogador jogador;
  final double tamanho;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (jogador.souEu) {
      final perfil = ref.watch(contaProvider.select((c) => c.perfil));
      if (perfil != null) return FotoPerfil(perfil: perfil, tamanho: tamanho);
    }
    if (jogador.bot) {
      return ExcludeSemantics(
        child: Container(
          width: tamanho,
          height: tamanho,
          decoration: const BoxDecoration(
            color: CorExtra.verdeClaro,
            shape: BoxShape.circle,
          ),
          clipBehavior: Clip.antiAlias,
          child: Transform.scale(
            scale: 1.25,
            alignment: Alignment.topCenter,
            child: Imagem(PoseDondo.ola.imagem, ajuste: BoxFit.cover),
          ),
        ),
      );
    }
    final escondida = ref.watch(
      escondidasProvider.select((ids) => ids.contains(jogador.id)),
    );
    return Avatar(
      id: jogador.id,
      nome: jogador.nome,
      tamanho: tamanho,
      foto: escondida ? null : jogador.foto,
      descricao: jogador.nome,
    );
  }
}
