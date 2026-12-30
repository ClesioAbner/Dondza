import 'package:flutter/widgets.dart';

import '../../../core/conta/perfil.dart';
import '../../../design/design.dart';
import '../../perfil/widgets/foto_perfil.dart';

/// O topo do Início: a fotografia (abre o Perfil) e o nome de quem entrou.
/// Um nome comprido acaba em reticências.
class CabecalhoInicio extends StatelessWidget {
  const CabecalhoInicio({
    super.key,
    required this.perfil,
    required this.onPerfil,
  });

  final Perfil perfil;
  final VoidCallback onPerfil;

  /// Avatar de 44 e nome em 21/800, sem bandeira (pedido do utilizador).
  static const _foto = 44.0;

  static TextStyle _nome(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 21,
    fontWeight: FontWeight.w800,
    height: Letra.alturaNormal,
    letterSpacing: -0.6,
    color: context.cores.texto,
  );

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Tocavel(
          onTap: onPerfil,
          rotulo: 'O teu perfil',
          child: FotoPerfil(perfil: perfil, tamanho: _foto),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              perfil.nome,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _nome(context),
            ),
          ),
        ),
      ],
    );
  }
}
