import 'package:flutter/widgets.dart';

import '../cores_tema.dart';
import 'imagem.dart';

/// As ilustrações das páginas (`assets/img/paginas/`), com a versão
/// `_escuro` no tema escuro. Não se lêem em voz alta.
///
/// Num ecrã baixo ou com a letra grande, encolhem até metade antes de o
/// texto ter de passar para baixo do botão: a altura nunca passa de
/// [parteDoEcra] da altura do ecrã.
class Ilustracao extends StatelessWidget {
  const Ilustracao(
    this.nome, {
    super.key,
    required this.largura,
    required this.altura,
    this.parteDoEcra = 0.32,
  });

  /// O nome do ficheiro, sem `.png` nem `_escuro` («copia-dos-dados»).
  final String nome;

  /// O tamanho no desenho (393 de largura).
  final double largura;
  final double altura;
  final double parteDoEcra;

  @override
  Widget build(BuildContext context) {
    final ecra = MediaQuery.sizeOf(context).height;
    final maxima = (ecra * parteDoEcra).clamp(altura / 2, altura);
    final ficheiro = 'paginas/$nome${context.escuro ? '_escuro' : ''}.png';
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxima),
      child: AspectRatio(
        aspectRatio: largura / altura,
        child: Imagem(ficheiro, ajuste: BoxFit.contain, reduzir: true),
      ),
    );
  }
}
