/// Os dados de exemplo (`assets/data`) chegam num instante e os esqueletos
/// mal se vêem. Enquanto não há servidor, os ecrãs esperam [EsperaDados.tempo]
/// pelos dados, como se viessem da rede, para os esqueletos se verem.
///
/// O `main` põe o tempo; nos testes fica em zero. Quando houver servidor,
/// apaga-se: o tempo passa a ser o da rede.
abstract final class EsperaDados {
  /// Quanto, pelo menos, os dados demoram a chegar.
  static Duration tempo = Duration.zero;

  /// O tempo da app, pedido pelo utilizador em 2027-01-01.
  static const naApp = Duration(milliseconds: 1500);
}

/// Espera pelos [dados] e, pelo menos, [EsperaDados.tempo] (as duas coisas
/// ao mesmo tempo: quem demora mais manda).
Future<T> comEspera<T>(Future<T> dados) async {
  final tempo = EsperaDados.tempo;
  if (tempo == Duration.zero) return dados;
  final minimo = Future<void>.delayed(tempo);
  final resultado = await dados;
  await minimo;
  return resultado;
}
