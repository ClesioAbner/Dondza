/// O que a Home (Início) mostra: o aluno, a meta do dia, a lição em curso e
/// as disciplinas em destaque.
library;

class ResumoInicio {
  const ResumoInicio({
    required this.foto,
    required this.perguntasEmFalta,
    required this.diasSeguidos,
    required this.continuar,
    required this.disciplinas,
  });

  factory ResumoInicio.fromJson(Map<String, Object?> json) {
    return ResumoInicio(
      foto: json['foto']! as String,
      perguntasEmFalta: json['perguntasEmFalta']! as int,
      diasSeguidos: json['diasSeguidos']! as int,
      continuar: LicaoEmCurso.fromJson(
        json['continuar']! as Map<String, Object?>,
      ),
      disciplinas: [
        for (final item in json['disciplinas']! as List<Object?>)
          DisciplinaDestaque.fromJson(item! as Map<String, Object?>),
      ],
    );
  }

  /// Nome da foto em `assets/img/` (sem `.jpg`).
  final String foto;

  /// Perguntas que faltam para a meta de hoje.
  final int perguntasEmFalta;

  /// Dias seguidos a jogar (a chama do topo).
  final int diasSeguidos;

  final LicaoEmCurso continuar;

  /// As 3 do topo; a quarta casa é sempre «Ver todas».
  final List<DisciplinaDestaque> disciplinas;

  /// «Faltam 7 perguntas hoje» (ou «Falta 1 pergunta hoje»).
  String get textoMeta => perguntasEmFalta == 1
      ? 'Falta 1 pergunta hoje'
      : 'Faltam $perguntasEmFalta perguntas hoje';

  /// O `aria-label` da chama: «7 dias seguidos».
  String get textoSequencia =>
      diasSeguidos == 1 ? '1 dia seguido' : '$diasSeguidos dias seguidos';
}

/// A lição por acabar do cartão «Continua».
class LicaoEmCurso {
  const LicaoEmCurso({
    this.idDisciplina = 'mat',
    required this.disciplina,
    required this.nivel,
    required this.licao,
    required this.totalLicoes,
    required this.progresso,
  });

  factory LicaoEmCurso.fromJson(Map<String, Object?> json) {
    return LicaoEmCurso(
      idDisciplina: json['id'] as String? ?? 'mat',
      disciplina: json['disciplina']! as String,
      nivel: json['nivel']! as String,
      licao: json['licao']! as int,
      totalLicoes: json['totalLicoes']! as int,
      progresso: (json['progresso']! as num).toDouble(),
    );
  }

  /// O id da disciplina, para abrir o Caminho (`mat`).
  final String idDisciplina;

  final String disciplina;
  final String nivel;
  final int licao;
  final int totalLicoes;

  /// De 0 a 1: quanto da lição já está feito.
  final double progresso;

  /// «CONTINUA · INICIANTE».
  String get rotulo => 'CONTINUA · ${nivel.toUpperCase()}';

  /// «Lição 3 de 5».
  String get textoLicao => 'Lição $licao de $totalLicoes';
}

/// Uma disciplina em destaque na Home.
class DisciplinaDestaque {
  const DisciplinaDestaque({
    required this.id,
    required this.nome,
    required this.icone,
  });

  factory DisciplinaDestaque.fromJson(Map<String, Object?> json) {
    return DisciplinaDestaque(
      id: json['id']! as String,
      nome: json['nome']! as String,
      icone: json['icone']! as String,
    );
  }

  final String id;
  final String nome;

  /// Ficheiro em `assets/img/` (ex.: `ic_matematica.png`).
  final String icone;
}
