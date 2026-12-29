/// O que o aluno quer melhorar primeiro. Fica no perfil das contas antigas;
/// o registo já não o pede.
enum Objectivo {
  testes('Passar nos testes', 'Matemática e Português', 'ic_matematica.png'),
  saber('Saber mais', 'Cultura geral e ciências', 'ic_cultura.png'),
  competir('Competir', 'Batalhas com colegas', 'ic_batalha.png');

  const Objectivo(this.titulo, this.detalhe, this.imagem);

  final String titulo;
  final String detalhe;

  /// O ficheiro em `assets/img/`.
  final String imagem;

  static Objectivo? fromName(String? name) {
    for (final objectivo in values) {
      if (objectivo.name == name) return objectivo;
    }
    return null;
  }
}

/// As classes que se podem escolher (EditarPerfil).
abstract final class Classes {
  static const todas = ['8.ª', '9.ª', '10.ª', '11.ª', '12.ª'];

  /// A classe dos ecrãs.
  static const omissao = '10.ª';

  /// «10.ª» → «10.ª classe» (como os ecrãs antigos guardam).
  static String porExtenso(String classe) => '$classe classe';

  /// «10.ª classe» → «10.ª».
  static String curta(String? grade) =>
      grade == null ? omissao : comPonto(grade.replaceAll(' classe', ''));

  /// «10ª classe», guardado antes do acordo, → «10.ª classe».
  static String comPonto(String texto) =>
      texto.replaceAllMapped(RegExp(r'(\d)ª'), (m) => '${m[1]}.ª');
}
