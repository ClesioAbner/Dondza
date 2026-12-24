import '../imagens.dart';

/// O que o aluno quer melhorar primeiro (Objectivo, no registo).
enum Objectivo {
  testes('Passar nos testes', 'Matemática e Português', 'ic_matematica.png'),
  saber('Saber mais', 'Cultura geral e ciências', 'ic_cultura.png'),
  competir('Competir', 'Batalhas com colegas', 'ic_batalha.png');

  const Objectivo(this.titulo, this.detalhe, this._imagem);

  final String titulo;
  final String detalhe;
  final String _imagem;

  /// Caminho da imagem em `assets/img/`.
  String get imagem => Imagens.file(_imagem);

  static Objectivo? fromName(String? name) {
    for (final objectivo in values) {
      if (objectivo.name == name) return objectivo;
    }
    return null;
  }
}

/// As classes que se podem escolher (Classe, no registo).
abstract final class Classes {
  static const todas = ['8ª', '9ª', '10ª', '11ª', '12ª'];

  /// A classe dos ecrãs.
  static const omissao = '10ª';

  /// «10ª» → «10ª classe» (como os ecrãs antigos guardam).
  static String porExtenso(String classe) => '$classe classe';

  /// «10ª classe» → «10ª».
  static String curta(String? grade) =>
      grade == null ? omissao : grade.replaceAll(' classe', '');
}
