/// Números escritos como em Moçambique: os milhares separados por um
/// espaço que não parte a linha (ex.: 1420 → «1 420»).
abstract final class Numeros {
  static String milhares(int valor) {
    final digitos = valor.abs().toString();
    final grupos = <String>[];
    for (var fim = digitos.length; fim > 0; fim -= 3) {
      grupos.insert(0, digitos.substring(fim - 3 < 0 ? 0 : fim - 3, fim));
    }
    return '${valor < 0 ? '-' : ''}${grupos.join('\u00A0')}';
  }
}
