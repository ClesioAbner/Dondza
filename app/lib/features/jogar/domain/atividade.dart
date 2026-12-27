/// O que o aluno jogou (a lista «Hoje» da aba Jogar): lições, treinos,
/// rondas, batalhas e salas.
library;

/// O tipo de uma actividade, que escolhe o ícone da linha.
enum TipoAtividade {
  /// Uma lição ou o exame do Caminho.
  licao,

  /// Um treino rápido (Praticar).
  treino,

  /// Uma ronda de uma disciplina ou de Geografia.
  ronda,

  /// Uma batalha 1 contra 1 ganha.
  vitoria,

  /// Uma batalha 1 contra 1 perdida.
  derrota,

  /// Uma batalha 1 contra 1 empatada.
  empate,

  /// Um jogo numa sala com amigos.
  sala,
}

/// Uma linha da lista «Hoje»: «Lição de Matemática», «4 de 5 certas ·
/// +40 XP», «08:20».
class Atividade {
  const Atividade({
    required this.tipo,
    required this.titulo,
    required this.detalhe,
    required this.hora,
  });

  /// Uma lição (ou o exame) do Caminho.
  factory Atividade.licao({
    required String disciplina,
    required bool exame,
    required int certas,
    required int total,
    required int xp,
    required DateTime hora,
  }) => Atividade(
    tipo: TipoAtividade.licao,
    titulo: '${exame ? 'Exame' : 'Lição'} de $disciplina',
    detalhe: _certas(certas, total, xp),
    hora: hora,
  );

  /// Um treino rápido (Praticar).
  factory Atividade.treino({
    required String disciplina,
    required int certas,
    required int total,
    required int xp,
    required DateTime hora,
  }) => Atividade(
    tipo: TipoAtividade.treino,
    titulo: 'Treino de $disciplina',
    detalhe: _certas(certas, total, xp),
    hora: hora,
  );

  /// Uma ronda de uma disciplina (ou de Geografia).
  factory Atividade.ronda({
    required String disciplina,
    required int certas,
    required int total,
    required int xp,
    required DateTime hora,
  }) => Atividade(
    tipo: TipoAtividade.ronda,
    titulo: 'Ronda de $disciplina',
    detalhe: _certas(certas, total, xp),
    hora: hora,
  );

  /// Uma batalha 1 contra 1: «Batalha ganha», «6 contra 4».
  factory Atividade.batalha({
    required int tu,
    required int adversario,
    required DateTime hora,
  }) {
    final (tipo, titulo) = tu > adversario
        ? (TipoAtividade.vitoria, 'Batalha ganha')
        : tu < adversario
        ? (TipoAtividade.derrota, 'Batalha perdida')
        : (TipoAtividade.empate, 'Batalha empatada');
    return Atividade(
      tipo: tipo,
      titulo: titulo,
      detalhe: '$tu contra $adversario',
      hora: hora,
    );
  }

  /// Um jogo numa sala: «Sala de Português», «2.º lugar».
  factory Atividade.sala({
    required String disciplina,
    required int lugar,
    required DateTime hora,
  }) => Atividade(
    tipo: TipoAtividade.sala,
    titulo: 'Sala de $disciplina',
    detalhe: '$lugar.º lugar',
    hora: hora,
  );

  /// Um Duelo de bandeiras: «Duelo de bandeiras», «1.º lugar».
  factory Atividade.bandeiras({required int lugar, required DateTime hora}) =>
      Atividade(
        tipo: TipoAtividade.sala,
        titulo: 'Duelo de bandeiras',
        detalhe: '$lugar.º lugar',
        hora: hora,
      );

  factory Atividade.fromJson(Map<String, Object?> json) => Atividade(
    tipo: TipoAtividade.values.byName(json['tipo']! as String),
    titulo: json['titulo']! as String,
    detalhe: json['detalhe']! as String,
    hora: DateTime.parse(json['hora']! as String),
  );

  final TipoAtividade tipo;
  final String titulo;
  final String detalhe;
  final DateTime hora;

  /// «08:20».
  String get textoHora =>
      '${_doisDigitos(hora.hour)}:${_doisDigitos(hora.minute)}';

  Map<String, Object?> toJson() => {
    'tipo': tipo.name,
    'titulo': titulo,
    'detalhe': detalhe,
    'hora': hora.toIso8601String(),
  };

  /// «4 de 5 certas · +40 XP».
  static String _certas(int certas, int total, int xp) =>
      '$certas de $total certas · +$xp XP';

  static String _doisDigitos(int n) => n.toString().padLeft(2, '0');
}
