/// Escala tipográfica (`tokens.json → typography.scale`), em Nunito.
///
/// O `letterSpacing` do ficheiro está em em; aqui já vem em dp
/// (em × tamanho). A fonte vem dentro da app, por isso não há fallback.
library;

import 'package:flutter/painting.dart';

abstract final class Tipografia {
  static const family = 'Nunito';

  static const display = TextStyle(
    fontFamily: family,
    fontSize: 34,
    fontWeight: FontWeight.w800,
    height: 1.1,
    letterSpacing: -0.68,
  );

  static const headline = TextStyle(
    fontFamily: family,
    fontSize: 28,
    fontWeight: FontWeight.w600,
    height: 1.12,
    letterSpacing: -0.56,
  );

  static const title = TextStyle(
    fontFamily: family,
    fontSize: 22,
    fontWeight: FontWeight.w600,
    height: 1.2,
  );

  static const question = TextStyle(
    fontFamily: family,
    fontSize: 18,
    fontWeight: FontWeight.w500,
    height: 1.35,
  );

  static const bodyLarge = TextStyle(
    fontFamily: family,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 1.4,
  );

  static const body = TextStyle(
    fontFamily: family,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  static const bodySmall = TextStyle(
    fontFamily: family,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.45,
  );

  /// Rótulos em maiúsculas: 12 dp, peso 600, espaçamento 0.14 em.
  static const label = TextStyle(
    fontFamily: family,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.68,
  );

  static const button = TextStyle(
    fontFamily: family,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.16,
  );
}
