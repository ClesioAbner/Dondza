/// Os cinco textos legais. Os quatro primeiros vêm de
/// `assets/legal/textos.json`; os Créditos, de `assets/legal/creditos.html`.
/// Vão dentro da app para se lerem sem internet. As páginas da internet
/// (`paginas/legal/`) dizem o mesmo (há um teste que o confirma).
enum TextoLegal {
  privacidade('Política de privacidade', 'privacidade'),
  termos('Termos de uso', 'termos'),
  regras('Jogar com os outros', 'regras-da-comunidade'),
  encarregados('Para o encarregado', 'encarregados'),
  creditos('Créditos e licenças', 'creditos');

  const TextoLegal(this.titulo, this.nome);

  /// Como aparece no cartão de «Privacidade e termos» e na capa.
  final String titulo;

  /// O `id` no JSON e o nome da página, sem `.html` (e o fim do caminho
  /// na app: `/legal/termos`).
  final String nome;

  /// O ficheiro com os quatro textos com capa e Dondo.
  static const ficheiroTextos = 'assets/legal/textos.json';

  /// O ficheiro dos Créditos, igual à página da internet.
  static const ficheiroCreditos = 'assets/legal/creditos.html';

  /// Os quatro cartões de «Privacidade e termos».
  static const comCapa = [privacidade, termos, regras, encarregados];

  /// O texto de um link relativo (`termos.html`); `null` se não é nosso.
  static TextoLegal? doLink(String endereco) => values
      .where((t) => endereco == '${t.nome}.html' || endereco == t.nome)
      .firstOrNull;

  /// O texto do fim de um caminho (`/legal/termos`); a Política se não há.
  static TextoLegal doNome(String? nome) => doLink(nome ?? '') ?? privacidade;
}
