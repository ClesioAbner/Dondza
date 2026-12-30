import 'estudo.dart';

/// Uma sessão de estudo de um documento (`11-sessao-de-estudo`): as
/// perguntas por responder, uma de cada vez.
///
/// Escolher: tocar → «Confirmar» → a folha com o pedaço do documento →
/// «Próxima». Escrever: escrever → «Comparar com o documento» → as ideias
/// ditas e as que faltaram → «Próxima».
///
/// A que falhou volta uma vez no fim da sessão e não muda a nota.
class SessaoEstudo {
  factory SessaoEstudo({
    required DocumentoEstudo documento,
    required List<PerguntaEstudo> perguntas,
    List<bool> marcasAntes = const [],
  }) => SessaoEstudo._(
    documento: documento,
    perguntas: perguntas,
    originais: perguntas.length,
    marcasAntes: marcasAntes,
  );

  const SessaoEstudo._({
    required this.documento,
    required this.perguntas,
    required this.originais,
    required this.marcasAntes,
    this.indice = 0,
    this.escolhida,
    this.texto = '',
    this.dica,
    this.correcao,
    this.correcaoAberta,
    this.resultados = const [],
    this.falhadas = const [],
  });

  /// O documento como estava no início.
  final DocumentoEstudo documento;

  /// As perguntas desta sessão; as falhadas voltam no fim, depois das
  /// [originais].
  final List<PerguntaEstudo> perguntas;
  final int originais;

  /// Como correram as já respondidas antes (ao continuar um documento).
  final List<bool> marcasAntes;

  /// A pergunta em jogo (igual ao número de [perguntas] no fim).
  final int indice;

  final int? escolhida;

  /// O que a pessoa escreveu.
  final String texto;

  /// A dica pedida nesta pergunta.
  final String? dica;

  /// A correcção da escolha, depois de «Confirmar».
  final CorrecaoEstudo? correcao;

  /// A correcção da escrita, depois de «Comparar com o documento».
  final CorrecaoAberta? correcaoAberta;

  /// Se acertou cada original desta sessão, pela ordem.
  final List<bool> resultados;

  /// As originais que falhou, para o resultado.
  final List<FalhadaEstudo> falhadas;

  bool get terminada => indice >= perguntas.length;
  bool get verificada => correcao != null || correcaoAberta != null;
  PerguntaEstudo get atual => perguntas[indice];

  /// A pergunta é uma das que falhou, a voltar: não conta.
  bool get repeticao => indice >= originais;

  /// Uma marca por pergunta: as de antes e as desta sessão.
  List<bool> get marcas => [...marcasAntes, ...resultados];

  /// O número da pergunta em jogo («3» em «3 de 10»).
  int get numero =>
      marcasAntes.length + (indice < originais ? indice : originais - 1) + 1;
  int get total => marcasAntes.length + originais;

  /// Já se pode confirmar: uma opção escolhida ou alguma coisa escrita.
  bool get podeVerificar =>
      !terminada &&
      !verificada &&
      (atual.aberta ? texto.trim().isNotEmpty : escolhida != null);

  SessaoEstudo _com({
    List<PerguntaEstudo>? perguntas,
    int? originais,
    int? indice,
    int? Function()? escolhida,
    String? texto,
    String? Function()? dica,
    CorrecaoEstudo? Function()? correcao,
    CorrecaoAberta? Function()? correcaoAberta,
    List<bool>? resultados,
    List<FalhadaEstudo>? falhadas,
  }) => SessaoEstudo._(
    documento: documento,
    perguntas: perguntas ?? this.perguntas,
    originais: originais ?? this.originais,
    marcasAntes: marcasAntes,
    indice: indice ?? this.indice,
    escolhida: escolhida == null ? this.escolhida : escolhida(),
    texto: texto ?? this.texto,
    dica: dica == null ? this.dica : dica(),
    correcao: correcao == null ? this.correcao : correcao(),
    correcaoAberta: correcaoAberta == null
        ? this.correcaoAberta
        : correcaoAberta(),
    resultados: resultados ?? this.resultados,
    falhadas: falhadas ?? this.falhadas,
  );

  SessaoEstudo escolher(int opcao) => terminada || verificada || atual.aberta
      ? this
      : _com(escolhida: () => opcao);

  SessaoEstudo escrever(String texto) =>
      terminada || verificada || !atual.aberta ? this : _com(texto: texto);

  SessaoEstudo comDica(String dica) => _com(dica: () => dica);

  /// Conta a resposta: uma original errada fica para o fim.
  SessaoEstudo _contar(bool certa, ExcertoDocumento? excerto) {
    if (repeticao) return this;
    return _com(
      resultados: [...resultados, certa],
      perguntas: certa ? null : [...perguntas, atual],
      falhadas: certa
          ? null
          : [
              ...falhadas,
              FalhadaEstudo(pergunta: atual, numero: numero, excerto: excerto),
            ],
    );
  }

  SessaoEstudo corrigir(CorrecaoEstudo correcao) {
    if (terminada || verificada) return this;
    return _contar(correcao.certa, correcao.excerto)._com(
      escolhida: () => correcao.correcao.escolhida,
      correcao: () => correcao,
    );
  }

  SessaoEstudo corrigirAberta(CorrecaoAberta correcao) {
    if (terminada || verificada) return this;
    return _contar(
      correcao.certa,
      correcao.excerto,
    )._com(correcaoAberta: () => correcao);
  }

  /// «Não concordo com a correcção»: conta como certa e já não volta.
  SessaoEstudo discordar() {
    final correcao = correcaoAberta;
    if (correcao == null || correcao.certa) return this;
    if (repeticao) return _com(correcaoAberta: correcao.aceite);
    final volta = perguntas.lastIndexOf(atual);
    return _com(
      correcaoAberta: correcao.aceite,
      resultados: [...resultados.take(resultados.length - 1), true],
      falhadas: falhadas.take(falhadas.length - 1).toList(),
      perguntas: volta > indice ? ([...perguntas]..removeAt(volta)) : null,
    );
  }

  SessaoEstudo _limpa(
    int indice, {
    List<PerguntaEstudo>? perguntas,
    int? originais,
  }) => SessaoEstudo._(
    documento: documento,
    perguntas: perguntas ?? this.perguntas,
    originais: originais ?? this.originais,
    marcasAntes: marcasAntes,
    indice: indice,
    resultados: resultados,
    falhadas: falhadas,
  );

  /// A pergunta seguinte, depois de corrigir.
  SessaoEstudo seguinte() => verificada ? _limpa(indice + 1) : this;

  /// A pergunta sai sem contar («É ofensiva»).
  SessaoEstudo saltar() {
    if (terminada) return this;
    if (repeticao) return _limpa(indice + 1);
    return _limpa(
      indice,
      perguntas: [...perguntas]..removeAt(indice),
      originais: originais - 1,
    );
  }
}
