import 'package:flutter/widgets.dart';

import '../../../core/account/perfil.dart';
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

  static const _foto = 50.0;

  static const _nome = TextStyle(
    fontFamily: Letra.familia,
    fontSize: 26,
    fontWeight: FontWeight.w800,
    height: Letra.alturaNormal,
    letterSpacing: -0.9,
    color: Cor.texto,
  );

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Tocavel(
          onTap: onPerfil,
          rotulo: 'O teu perfil',
          child: FotoPerfil(
            perfil: perfil,
            tamanho: _foto,
            anel: 0,
            corAnel: const Color(0x00000000),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              perfil.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _nome,
            ),
          ),
        ),
      ],
    );
  }
}
