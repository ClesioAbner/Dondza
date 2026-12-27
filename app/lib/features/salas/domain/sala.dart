/// As salas com amigos (CriarSala → Codigo_Sala → Sala → Podio).
library;

import '../../jogar/domain/duelo.dart';

/// O que se escolhe em CriarSala: a disciplina, quantas perguntas e o tempo
/// de cada uma. Por omissão, o que o PNG mostra escolhido.
class ConfigSala {
  const ConfigSala({
    this.disciplina = 'por',
    this.perguntas = 10,
    this.segundos = 15,
  });

  static const opcoesPerguntas = [5, 10, 20];
  static const opcoesSegundos = [10, 15, 30];

  /// As mesmas das batalhas: Matemática, Português e Cultura.
  static const disciplinas = RegrasDuelo.disciplinas;

  final String disciplina;
  final int perguntas;
  final int segundos;

  /// «Português».
  String get nomeDisciplina => RegrasDuelo.nomeDe(disciplina);

  ConfigSala copyWith({String? disciplina, int? perguntas, int? segundos}) =>
      ConfigSala(
        disciplina: disciplina ?? this.disciplina,
        perguntas: perguntas ?? this.perguntas,
        segundos: segundos ?? this.segundos,
      );

  @override
  bool operator ==(Object other) =>
      other is ConfigSala &&
      other.disciplina == disciplina &&
      other.perguntas == perguntas &&
      other.segundos == segundos;

  @override
  int get hashCode => Object.hash(disciplina, perguntas, segundos);
}

/// Uma sala de espera: o código, as regras e quem já entrou.
class Sala {
  const Sala({
    required this.codigo,
    required this.config,
    required this.anfitriao,
    required this.jogadores,
    this.comecou = false,
  });

  /// Quantos cabem numa sala.
  static const lugares = 4;

  /// Os 6 algarismos do código: «482915».
  static const algarismos = 6;

  /// Os 6 algarismos, sem espaço.
  final String codigo;
  final ConfigSala config;

  /// Quem criou a sala: só essa pessoa começa o jogo.
  final Jogador anfitriao;

  /// Por ordem de chegada.
  final List<Jogador> jogadores;

  /// O anfitrião começou o jogo.
  final bool comecou;

  bool get cheia => jogadores.length >= lugares;
  bool get souAnfitriao => anfitriao.souEu;

  /// Joga-se com pelo menos 2.
  bool get podeComecar => souAnfitriao && jogadores.length >= 2;

  /// «482 915».
  String get textoCodigo => formatarCodigo(codigo);

  /// A mensagem de «Partilhar no WhatsApp» e de «Convidar».
  String get convite =>
      'Joga ${config.nomeDisciplina} comigo no Dondza! '
      'Entra na sala com o código $textoCodigo.';

  /// «482915» → «482 915»; com menos algarismos, como está.
  static String formatarCodigo(String codigo) => codigo.length <= 3
      ? codigo
      : '${codigo.substring(0, 3)} ${codigo.substring(3)}';

  Sala copyWith({List<Jogador>? jogadores, bool? comecou}) => Sala(
    codigo: codigo,
    config: config,
    anfitriao: anfitriao,
    jogadores: jogadores ?? this.jogadores,
    comecou: comecou ?? this.comecou,
  );
}

/// Não há nenhuma sala aberta com este código.
class SalaNaoEncontrada implements Exception {
  const SalaNaoEncontrada(this.codigo);

  final String codigo;

  @override
  String toString() => 'Não há nenhuma sala com o código $codigo.';
}
