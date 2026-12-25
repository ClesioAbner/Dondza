import 'dart:io';

import 'package:flutter/widgets.dart';

import '../../../core/account/perfil.dart';
import '../../../core/imagens.dart';
import '../../../design/design.dart';

/// A fotografia redonda do aluno, com um anel por fora (o `box-shadow` dos
/// HTML: não ocupa espaço). Mostra a fotografia escolhida, a de exemplo ou,
/// sem nenhuma, as iniciais.
class FotoPerfil extends StatelessWidget {
  const FotoPerfil({
    super.key,
    required this.perfil,
    required this.tamanho,
    required this.anel,
    required this.corAnel,
  });

  final Perfil perfil;
  final double tamanho;

  /// A largura do anel: 3 no Perfil, 4 no EditarPerfil.
  final double anel;
  final Color corAnel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'Fotografia de perfil',
      child: Container(
        width: tamanho,
        height: tamanho,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: CorExtra.verdeClaro,
          boxShadow: [BoxShadow(color: corAnel, spreadRadius: anel)],
        ),
        clipBehavior: Clip.antiAlias,
        child: _imagem(),
      ),
    );
  }

  Widget _imagem() {
    final ficheiro = perfil.photoPath;
    final exemplo = perfil.photo;
    final iniciais = Center(
      child: Text(
        perfil.initials,
        style: Letra.titulo.copyWith(
          fontSize: tamanho * 0.36,
          color: Cor.verdeEscuro,
        ),
      ),
    );
    if (ficheiro != null) {
      return Image.file(
        File(ficheiro),
        fit: BoxFit.cover,
        // A fotografia pode ter sido apagada: ficam as iniciais.
        errorBuilder: (_, _, _) => iniciais,
      );
    }
    if (exemplo != null) {
      return Image.asset(Imagens.photo(exemplo), fit: BoxFit.cover);
    }
    return iniciais;
  }
}
