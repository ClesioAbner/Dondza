/// As classes que se podem escolher no EditarPerfil (design → 5-editar-perfil):
/// da 6.ª à 12.ª e «Já não estudo na escola», com «Não dizer». A classe já
/// não se pede no registo: fica vazia até a pessoa a escolher.
abstract final class Classes {
  /// Como se guardam e se mostram: «10.ª classe».
  static const todas = [
    '6.ª classe',
    '7.ª classe',
    '8.ª classe',
    '9.ª classe',
    '10.ª classe',
    '11.ª classe',
    '12.ª classe',
    'Já não estudo na escola',
  ];

  /// A última linha da lista: deixa a classe vazia.
  static const naoDizer = 'Não dizer';

  /// A classe guardada, com o ponto do acordo; `null` se está vazia.
  static String? daGuardada(String? guardada) =>
      guardada == null ? null : comPonto(guardada);

  /// «10ª classe», guardado antes do acordo, → «10.ª classe».
  static String comPonto(String texto) =>
      texto.replaceAllMapped(RegExp(r'(\d)ª'), (m) => '${m[1]}.ª');
}
