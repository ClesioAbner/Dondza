/// Números de telemóvel de Moçambique (+258), sem o indicativo.
///
/// Válido: 9 algarismos a começar por 82–87 (Vodacom, Tmcel, Movitel).
abstract final class Telemovel {
  static const prefix = '+258';
  static const length = 9;

  static final _valid = RegExp(r'^8[2-7]\d{7}$');

  /// Só os algarismos de [text].
  static String digits(String text) => text.replaceAll(RegExp(r'\D'), '');

  static bool isValid(String text) => _valid.hasMatch(digits(text));

  /// «841234567» → «84 123 4567».
  static String format(String text) {
    final d = digits(text);
    final parts = [
      if (d.isNotEmpty) d.substring(0, d.length.clamp(0, 2)),
      if (d.length > 2) d.substring(2, d.length.clamp(2, 5)),
      if (d.length > 5) d.substring(5, d.length.clamp(5, length)),
    ];
    return parts.join(' ');
  }

  /// «841234567» → «+258 84 123 4567».
  static String international(String text) => '$prefix ${format(text)}';

  /// «841230000» → «+258 84 ••• 0000», para mostrar sem expor o número.
  static String masked(String text) {
    final d = digits(text);
    if (d.length < length) return international(d);
    return '$prefix ${d.substring(0, 2)} ••• ${d.substring(5)}';
  }
}
