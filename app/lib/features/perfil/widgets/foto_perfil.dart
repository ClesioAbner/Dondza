import 'package:flutter/widgets.dart';

import '../../../core/conta/perfil.dart';
import '../../../design/design.dart';

/// O [Avatar] de quem tem sessão: a fotografia escolhida, a de exemplo, o
/// avatar desenhado ou a primeira letra do nome.
class FotoPerfil extends StatelessWidget {
  const FotoPerfil({
    super.key,
    required this.perfil,
    required this.tamanho,
    this.anel = 0,
    this.corAnel = CorExtra.branco,
    this.redondo = true,
  });

  final Perfil perfil;
  final double tamanho;

  /// A largura do anel: 3 no Perfil, 4 no EditarPerfil, 0 no menu.
  final double anel;
  final Color corAnel;

  /// Quadrada na fotografia presa no caderno (Encontrámos).
  final bool redondo;

  @override
  Widget build(BuildContext context) {
    return Avatar(
      id: perfil.identificador,
      nome: perfil.nome,
      escolha: perfil.avatar,
      tamanho: tamanho,
      foto: perfil.foto,
      ficheiro: perfil.fotografia,
      anel: anel,
      corAnel: corAnel,
      redondo: redondo,
    );
  }
}
