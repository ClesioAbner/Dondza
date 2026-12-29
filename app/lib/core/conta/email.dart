/// Endereços de email: a validação simples de quem entra por email e a
/// forma escondida de os mostrar.
abstract final class Email {
  /// Algo@algo.xx: o servidor é que confirma, com o código.
  static final _valido = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  /// Sem espaços à volta e em minúsculas: « Ana@Gmail.com» → «ana@gmail.com».
  static String limpo(String texto) => texto.trim().toLowerCase();

  static bool valido(String texto) => _valido.hasMatch(limpo(texto));

  /// «ana.macuacua@gmail.com» → «an•••@gmail.com», para mostrar sem expor
  /// o endereço todo.
  static String escondido(String email) {
    final texto = limpo(email);
    final arroba = texto.indexOf('@');
    if (arroba < 1) return texto;
    final visivel = texto.substring(0, arroba < 2 ? arroba : 2);
    return '$visivel•••${texto.substring(arroba)}';
  }
}
