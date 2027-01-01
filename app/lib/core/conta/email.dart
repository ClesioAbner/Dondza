/// Endereços de email: a validação simples, a sugestão quando o fim parece
/// engano e a forma escondida de os mostrar.
abstract final class Email {
  /// Algo@algo.xx: o Firebase é que confirma.
  static final _valido = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  /// Sem espaços à volta e em minúsculas: « Ana@Gmail.com» → «ana@gmail.com».
  static String limpo(String texto) => texto.trim().toLowerCase();

  static bool valido(String texto) => _valido.hasMatch(limpo(texto));

  /// Os enganos mais comuns no fim do endereço, e o que se queria dizer.
  static const _enganos = {
    'gmial.com': 'gmail.com',
    'gmai.com': 'gmail.com',
    'gamil.com': 'gmail.com',
    'gmail.co': 'gmail.com',
    'gmail.cm': 'gmail.com',
    'gmail.con': 'gmail.com',
    'gmal.com': 'gmail.com',
    'gnail.com': 'gmail.com',
    'hotmal.com': 'hotmail.com',
    'hotmial.com': 'hotmail.com',
    'hotmail.co': 'hotmail.com',
    'hotmail.con': 'hotmail.com',
    'homail.com': 'hotmail.com',
    'yaho.com': 'yahoo.com',
    'yahoo.co': 'yahoo.com',
    'yahoo.con': 'yahoo.com',
    'outlok.com': 'outlook.com',
    'outlook.co': 'outlook.com',
    'iclod.com': 'icloud.com',
  };

  /// «Querias dizer gmail.com?»: o fim certo, se o escrito parece engano;
  /// senão `null`. Não impede nada.
  static String? sugestao(String texto) {
    final endereco = limpo(texto);
    final arroba = endereco.lastIndexOf('@');
    if (arroba < 1) return null;
    return _enganos[endereco.substring(arroba + 1)];
  }

  /// O endereço com o fim trocado pela [sugestao].
  static String corrigido(String texto) {
    final endereco = limpo(texto);
    final certo = sugestao(endereco);
    if (certo == null) return endereco;
    return '${endereco.substring(0, endereco.lastIndexOf('@') + 1)}$certo';
  }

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
