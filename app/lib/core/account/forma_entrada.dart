/// Como a pessoa entrou na sessão actual: aparece nas Definições, em
/// «Entras com».
enum FormaEntrada {
  google('Google'),
  facebook('Facebook'),
  email('Email');

  const FormaEntrada(this.nome);

  /// O nome que se mostra («Google»).
  final String nome;

  /// A forma guardada com [name], ou `null` (perfis de antes, sem ela).
  static FormaEntrada? deNome(String? nome) =>
      nome == null ? null : values.asNameMap()[nome];
}
