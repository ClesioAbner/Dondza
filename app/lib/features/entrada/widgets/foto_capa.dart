import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';

/// A fotografia da Capa (`capa_acacias.jpg`), sempre no mesmo sítio: na
/// Capa e por trás de todos os passos da conta, que só mudam o painel.
class FotoCapa extends StatelessWidget {
  const FotoCapa({super.key, this.descrever = true});

  /// Só a Capa a descreve; atrás dos painéis é decorativa.
  final bool descrever;

  static const ficheiro = 'capa_acacias.jpg';

  /// A fotografia sobe um quinto, como na referência: os alunos ficam a
  /// meio e por baixo deles há lugar para o texto ou para o painel.
  static const _subida = 0.19;

  static const descricao = 'Três alunos de uniforme numa rua de acácias';

  @override
  Widget build(BuildContext context) {
    const foto = FractionalTranslation(
      translation: Offset(0, -_subida),
      child: Imagem(ficheiro, ajuste: BoxFit.cover, reduzir: true),
    );
    if (!descrever) return const ExcludeSemantics(child: foto);
    return Semantics(image: true, label: descricao, child: foto);
  }
}
