import 'email.dart';

/// As regras de uma conta nova: o nome, a password e o plano de partida.
abstract final class RegrasConta {
  /// O nome mais curto e o mais comprido que se aceitam (o comprido cabe
  /// no topo do Início com reticências).
  static const minNome = 2;
  static const maxNome = 40;

  /// Pelo menos 8 caracteres; sem exigir maiúsculas nem símbolos.
  static const minPassword = 8;

  /// O plano de partida: 10 perguntas por dia, lembrete às 18:00.
  static const perguntasPorDia = 10;
  static const horaLembrete = 18;

  /// As passwords que toda a gente tenta primeiro.
  static const _obvias = {
    '12345678',
    '123456789',
    '1234567890',
    '87654321',
    '11111111',
    '00000000',
    'password',
    'password1',
    'qwertyui',
    'qwerty123',
    'abcdefgh',
    'abc12345',
    'dondza123',
    'mocambique',
  };

  /// O nome tem entre [minNome] e [maxNome] letras.
  static bool nomeValido(String nome) {
    final limpo = nome.trim();
    return limpo.length >= minNome && limpo.length <= maxNome;
  }

  /// A password tem o tamanho certo.
  static bool passwordComprida(String password) =>
      password.length >= minPassword;

  /// A password é fácil de adivinhar: uma das óbvias, a mesma letra
  /// repetida, o próprio e-mail ou o nome antes do @.
  static bool passwordFacil(String password, {String? email}) {
    final texto = password.toLowerCase();
    if (_obvias.contains(texto)) return true;
    if (texto.isNotEmpty && texto.split('').toSet().length == 1) return true;
    if (email == null) return false;
    final endereco = Email.limpo(email);
    final antes = endereco.split('@').first;
    return texto == endereco || (antes.length >= 4 && texto == antes);
  }
}
