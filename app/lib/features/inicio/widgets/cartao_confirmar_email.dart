import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../conta/acoes_conta.dart';

/// «Confirma o teu e-mail» (`4-inicio-confirmar-o-e-mail`): fica no Início
/// das contas com e-mail e password até a pessoa confirmar. Não impede
/// nada. Ao voltar à app (depois do link no e-mail), vê se já confirmou:
/// se sim, o perfil muda e o cartão desaparece.
class CartaoConfirmarEmail extends ConsumerStatefulWidget {
  const CartaoConfirmarEmail({
    super.key,
    required this.email,
    required this.onTap,
  });

  final String email;
  final VoidCallback onTap;

  static const titulo = 'Confirma o teu e-mail';

  @override
  ConsumerState<CartaoConfirmarEmail> createState() => _EstadoCartao();
}

class _EstadoCartao extends ConsumerState<CartaoConfirmarEmail> {
  late final AppLifecycleListener _ciclo;

  @override
  void initState() {
    super.initState();
    _ciclo = AppLifecycleListener(onResume: ref.verSeConfirmou);
  }

  @override
  void dispose() {
    _ciclo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;
    return Cartao(
      onTap: widget.onTap,
      rotulo: '${CartaoConfirmarEmail.titulo}, ${widget.email}',
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      child: Row(
        children: [
          Icone(Icones.email, cor: cores.verde),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  CartaoConfirmarEmail.titulo,
                  style: context.letra.tituloCartao.copyWith(
                    color: cores.texto,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.letra.corpo.copyWith(
                    color: cores.textoSecundario,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icone(Icones.seguinte, cor: cores.textoSecundario, tamanho: 20),
        ],
      ),
    );
  }
}
