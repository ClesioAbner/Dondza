/// As classes que se podem escolher (EditarPerfil).
abstract final class Classes {
  static const todas = ['8.ª', '9.ª', '10.ª', '11.ª', '12.ª'];

  /// A classe dos ecrãs.
  static const omissao = '10.ª';

  /// «10.ª» → «10.ª classe» (como os ecrãs antigos guardam).
  static String porExtenso(String classe) => '$classe classe';

  /// «10.ª classe» → «10.ª».
  static String curta(String? classe) =>
      classe == null ? omissao : comPonto(classe.replaceAll(' classe', ''));

  /// «10ª classe», guardado antes do acordo, → «10.ª classe».
  static String comPonto(String texto) =>
      texto.replaceAllMapped(RegExp(r'(\d)ª'), (m) => '${m[1]}.ª');
}
