/// Os números pequenos por extenso, nas frases («Falhaste duas perguntas»,
/// «Bloqueaste duas»).
library;

/// «uma», «duas», «três»… até dez; depois, o número.
String numeroPorExtenso(int n, {bool feminino = false}) => switch (n) {
  1 => feminino ? 'uma' : 'um',
  2 => feminino ? 'duas' : 'dois',
  3 => 'três',
  4 => 'quatro',
  5 => 'cinco',
  6 => 'seis',
  7 => 'sete',
  8 => 'oito',
  9 => 'nove',
  10 => 'dez',
  _ => '$n',
};
