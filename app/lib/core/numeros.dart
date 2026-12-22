/// Números escritos como em Moçambique: os milhares separados por um
/// espaço que não parte a linha (ex.: 1420 → «1 420»).
abstract final class Numeros {
  static String milhares(int value) {
    final digits = value.abs().toString();
    final groups = <String>[];
    for (var end = digits.length; end > 0; end -= 3) {
      groups.insert(0, digits.substring(end - 3 < 0 ? 0 : end - 3, end));
    }
    return '${value < 0 ? '-' : ''}${groups.join('\u00A0')}';
  }
}
