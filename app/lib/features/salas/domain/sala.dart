/// As salas da turma (Jogar → Sala da turma → Sala → jogo → Podio).
library;

import '../../disciplinas/domain/fonte_ronda.dart';
import '../../jogar/domain/duelo.dart';

/// O jogo de uma sala: as perguntas misturadas (dos passos que todos já
/// passaram) ou as bandeiras, quantas e o tempo de cada uma. Por omissão,
/// «10 perguntas misturadas».
class ConfigSala {
  const ConfigSala({
    this.disciplina = FonteMistura.id,
    this.perguntas = 10,
    this.segundos = 15,
    this.bandeiras = false,
  });

  /// «Com amigos» nas Bandeiras: a sala já em «10 bandeiras».
  const ConfigSala.bandeiras() : this(bandeiras: true);

  static const opcoesPerguntas = [5, 10, 20];
  static const opcoesSegundos = [10, 15, 30];

  /// As misturadas e as mesmas das batalhas: Matemática, Português e
  /// Cultura.
  static const disciplinas = [
    (valor: FonteMistura.id, texto: 'Misturadas'),
    ...RegrasDuelo.disciplinas,
  ];

  final String disciplina;
  final int perguntas;
  final int segundos;

  /// As bandeiras em vez das perguntas.
  final bool bandeiras;

  bool get misturadas => disciplina == FonteMistura.id;

  /// «Português», ou «Misturadas».
  String get nomeDisciplina => bandeiras
      ? 'Bandeiras'
      : misturadas
      ? disciplinas.first.texto
      : RegrasDuelo.nomeDe(disciplina);

  /// O que o quadro diz: «10 perguntas misturadas», «5 perguntas de
  /// Português».
  String get resumo => bandeiras
      ? '$perguntas bandeiras'
      : misturadas
      ? '$perguntas perguntas misturadas'
      : '$perguntas perguntas de $nomeDisciplina';

  ConfigSala copyWith({
    String? disciplina,
    int? perguntas,
    int? segundos,
    bool? bandeiras,
  }) => ConfigSala(
    disciplina: disciplina ?? this.disciplina,
    perguntas: perguntas ?? this.perguntas,
    segundos: segundos ?? this.segundos,
    bandeiras: bandeiras ?? this.bandeiras,
  );

  @override
  bool operator ==(Object other) =>
      other is ConfigSala &&
      other.disciplina == disciplina &&
      other.perguntas == perguntas &&
      other.segundos == segundos &&
      other.bandeiras == bandeiras;

  @override
  int get hashCode => Object.hash(disciplina, perguntas, segundos, bandeiras);
}

/// Uma sala de espera: o código, o jogo, os lugares e quem já se sentou.
class Sala {
  const Sala({
    required this.codigo,
    required this.config,
    required this.anfitriao,
    required this.jogadores,
    this.lugares = lugaresOmissao,
    this.comecou = false,
  });

  /// «Quantos jogam?»: as carteiras que se podem pôr na sala.
  static const opcoesLugares = [2, 4, 6, 8, 10];
  static const lugaresOmissao = 4;

  /// Os 6 algarismos do código: «482915».
  static const algarismos = 6;

  /// Os 6 algarismos, sem espaço.
  final String codigo;
  final ConfigSala config;

  /// Quem manda na sala: muda o jogo e os lugares, e começa. Se sair, a sala
  /// passa para quem chegou a seguir.
  final Jogador anfitriao;

  /// Por ordem de chegada: é também a ordem das carteiras.
  final List<Jogador> jogadores;

  /// Quantas carteiras tem a sala (um de [opcoesLugares]).
  final int lugares;

  /// O anfitrião começou o jogo.
  final bool comecou;

  bool get cheia => jogadores.length >= lugares;
  bool get souAnfitriao => anfitriao.souEu;
  int get livres => lugares - jogadores.length;

  /// Joga-se com 2 ou mais, mesmo com lugares livres. Só o anfitrião vê o
  /// botão.
  bool get podeComecar => souAnfitriao && jogadores.length >= 2;

  /// Não se pode ter menos carteiras do que pessoas sentadas.
  bool cabe(int lugares) => lugares >= jogadores.length;

  /// «482 915».
  String get textoCodigo => formatarCodigo(codigo);

  /// Faltam pessoas para encher a sala.
  int get faltam => livres < 0 ? 0 : livres;

  /// A mensagem de «Convidar».
  String get convite =>
      'Joga comigo no Dondza: ${config.resumo}. '
      'Entra na sala com o código $textoCodigo.';

  /// «482915» → «482 915»; com menos algarismos, como está.
  static String formatarCodigo(String codigo) => codigo.length <= 3
      ? codigo
      : '${codigo.substring(0, 3)} ${codigo.substring(3)}';

  /// [jogador] senta-se na carteira seguinte. Se já está sentado ou a sala
  /// está cheia, fica tudo igual: dois a entrar ao mesmo tempo para o último
  /// lugar, só o primeiro se senta.
  Sala comJogador(Jogador jogador) {
    if (cheia || jogadores.contains(jogador)) return this;
    return copyWith(jogadores: [...jogadores, jogador]);
  }

  /// Sai [id]. Se era o anfitrião, a sala passa para quem chegou a seguir;
  /// sem ninguém, devolve `null` (a sala fecha).
  Sala? semJogador(String id) {
    final ficam = [
      for (final j in jogadores)
        if (j.id != id) j,
    ];
    if (ficam.isEmpty) return null;
    return Sala(
      codigo: codigo,
      config: config,
      anfitriao: anfitriao.id == id ? ficam.first : anfitriao,
      jogadores: ficam,
      lugares: lugares,
      comecou: comecou,
    );
  }

  Sala copyWith({
    List<Jogador>? jogadores,
    ConfigSala? config,
    int? lugares,
    bool? comecou,
  }) => Sala(
    codigo: codigo,
    config: config ?? this.config,
    anfitriao: anfitriao,
    jogadores: jogadores ?? this.jogadores,
    lugares: lugares ?? this.lugares,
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

/// A sala existe mas já não tem carteiras livres.
class SalaCheia implements Exception {
  const SalaCheia(this.codigo);

  final String codigo;

  @override
  String toString() => 'A sala $codigo já está cheia.';
}

/// A sala que a turma tem aberta («A tua turma está a jogar», em Entrar
/// numa sala): o nome da turma, o código e quem já lá está.
class SalaTurma {
  const SalaTurma({
    required this.turma,
    required this.codigo,
    required this.jogadores,
    this.lugares = Sala.lugaresOmissao,
  });

  /// «12.ª B».
  final String turma;
  final String codigo;
  final List<Jogador> jogadores;
  final int lugares;

  /// «4 de 10 na sala».
  String get ocupacao => '${jogadores.length} de $lugares na sala';
}
