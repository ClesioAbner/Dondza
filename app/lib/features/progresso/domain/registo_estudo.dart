/// O que o aluno respondeu em cada dia, e as contas do Progresso (Prog7,
/// Prog30).
library;

import '../../../core/relogio.dart';

/// As respostas de um dia.
class DiaEstudo {
  const DiaEstudo({
    required this.dia,
    required this.respostas,
    required this.certas,
    this.disciplinas = const {},
    this.passos = const {},
    this.horas = const {},
    this.segundos = 0,
  });

  factory DiaEstudo.fromJson(Map<String, Object?> json) => DiaEstudo(
    dia: DateTime.parse(json['dia']! as String),
    respostas: json['respostas']! as int,
    certas: json['certas']! as int,
    // Os dias guardados antes do Relatório não têm disciplinas.
    disciplinas: {
      for (final MapEntry(:key, :value)
          in (json['disciplinas'] as Map<String, Object?>? ?? {}).entries)
        key: Contagem.fromJson(value! as Map<String, Object?>),
    },
    passos: {
      for (final MapEntry(:key, :value)
          in (json['passos'] as Map<String, Object?>? ?? {}).entries)
        key: Contagem.fromJson(value! as Map<String, Object?>),
    },
    horas: {
      for (final MapEntry(:key, :value)
          in (json['horas'] as Map<String, Object?>? ?? {}).entries)
        int.parse(key): value! as int,
    },
    segundos: json['segundos'] as int? ?? 0,
  );

  /// Só a data, sem horas.
  final DateTime dia;
  final int respostas;
  final int certas;

  /// As respostas de cada disciplina (`mat`, `por`…), para o Relatório do
  /// dia. As do estudo com documentos contam só no total.
  ///
  /// A ordem é a do uso: a última jogada fica no fim (o Início abre-a).
  final Map<String, Contagem> disciplinas;

  /// As respostas de cada passo do caminho ([ChavePasso]), para o «Para
  /// amanhã» do Relatório: o passo onde falhou mais.
  final Map<String, Contagem> passos;

  /// Quantas respostas em cada hora do dia (0–23), para «Quando mais
  /// marras».
  final Map<int, int> horas;

  /// O tempo a responder, em segundos (o Relatório e a Meta diária).
  final int segundos;

  int get falhadas => respostas - certas;

  DiaEstudo mais({
    required bool certa,
    String? disciplina,
    String? passo,
    int? hora,
    int segundos = 0,
  }) => DiaEstudo(
    dia: dia,
    respostas: respostas + 1,
    certas: certas + (certa ? 1 : 0),
    disciplinas: disciplina == null
        ? disciplinas
        : _contar(disciplinas, disciplina, certa: certa),
    passos: passo == null ? passos : _contar(passos, passo, certa: certa),
    horas: hora == null ? horas : {...horas, hora: (horas[hora] ?? 0) + 1},
    segundos: this.segundos + segundos,
  );

  /// Conta mais uma em [chave]; sai e volta a entrar no fim, para a mais
  /// recente ser a última.
  static Map<String, Contagem> _contar(
    Map<String, Contagem> contagens,
    String chave, {
    required bool certa,
  }) => {
    for (final MapEntry(:key, :value) in contagens.entries)
      if (key != chave) key: value,
    chave: (contagens[chave] ?? const Contagem()).mais(certa: certa),
  };

  Map<String, Object?> toJson() => {
    'dia':
        '${dia.year.toString().padLeft(4, '0')}-'
        '${dia.month.toString().padLeft(2, '0')}-'
        '${dia.day.toString().padLeft(2, '0')}',
    'respostas': respostas,
    'certas': certas,
    if (disciplinas.isNotEmpty)
      'disciplinas': {
        for (final MapEntry(:key, :value) in disciplinas.entries)
          key: value.toJson(),
      },
    if (passos.isNotEmpty)
      'passos': {
        for (final MapEntry(:key, :value) in passos.entries)
          key: value.toJson(),
      },
    if (horas.isNotEmpty)
      'horas': {
        for (final MapEntry(:key, :value) in horas.entries) '$key': value,
      },
    if (segundos > 0) 'segundos': segundos,
  };
}

/// Quantas respostas e quantas certas (de uma disciplina, num dia).
class Contagem {
  const Contagem({this.respostas = 0, this.certas = 0});

  factory Contagem.fromJson(Map<String, Object?> json) => Contagem(
    respostas: json['respostas']! as int,
    certas: json['certas']! as int,
  );

  final int respostas;
  final int certas;

  int get falhadas => respostas - certas;

  Contagem mais({required bool certa}) =>
      Contagem(respostas: respostas + 1, certas: certas + (certa ? 1 : 0));

  Map<String, Object?> toJson() => {'respostas': respostas, 'certas': certas};
}

/// A chave de um passo do caminho no registo: `mat/basico/2` (o passo 3
/// do nível básico de Matemática).
extension type const ChavePasso(String valor) {
  ChavePasso.de(String disciplina, String nivel, int passo)
    : valor = '$disciplina/$nivel/$passo';

  String get disciplina => valor.split('/').first;
  String get nivel => valor.split('/')[1];
  int get passo => int.parse(valor.split('/').last);
}

/// Os dois períodos do Progresso.
enum Periodo {
  /// Prog7: uma barra por dia.
  semana(7, 'Perguntas por dia'),

  /// Prog30: uma barra por semana (as 4 últimas).
  mes(30, 'Perguntas por semana');

  const Periodo(this.dias, this.tituloGrafico);

  final int dias;
  final String tituloGrafico;
}

/// Uma barra do gráfico.
class Barra {
  const Barra({
    required this.rotulo,
    required this.nome,
    required this.valor,
    this.atual = false,
  });

  /// «S», «T»… ou «S1»…«S4».
  final String rotulo;

  /// Para o leitor de ecrã: «segunda-feira» ou «semana 1».
  final String nome;
  final int valor;

  /// Hoje, ou a semana de hoje: a barra laranja.
  final bool atual;
}

/// As contas de um período, a partir dos dias registados.
class ResumoProgresso {
  const ResumoProgresso({
    required this.periodo,
    required this.perguntas,
    required this.certas,
    required this.diasComMeta,
    required this.barras,
  });

  factory ResumoProgresso.de(
    List<DiaEstudo> dias, {
    required Periodo periodo,
    required DateTime hoje,
    required int meta,
  }) {
    final dataHoje = diaDe(hoje);
    final porDia = {for (final d in dias) diaDe(d.dia): d};
    DiaEstudo? em(int diasAtras) =>
        porDia[DateTime(
          dataHoje.year,
          dataHoje.month,
          dataHoje.day - diasAtras,
        )];

    var perguntas = 0;
    var certas = 0;
    var diasComMeta = 0;
    for (var i = 0; i < periodo.dias; i++) {
      final dia = em(i);
      if (dia == null) continue;
      perguntas += dia.respostas;
      certas += dia.certas;
      if (dia.respostas >= meta) diasComMeta++;
    }

    final barras = switch (periodo) {
      Periodo.semana => [
        for (var i = 6; i >= 0; i--)
          Barra(
            rotulo: _iniciais[_diaDaSemana(dataHoje, i) - 1],
            nome: _nomes[_diaDaSemana(dataHoje, i) - 1],
            valor: em(i)?.respostas ?? 0,
            atual: i == 0,
          ),
      ],
      // 4 barras para 30 dias: a S1 leva também os 2 dias mais antigos,
      // para as barras somarem o número do anel.
      Periodo.mes => [
        for (var semana = 3; semana >= 0; semana--)
          Barra(
            rotulo: 'S${4 - semana}',
            nome: 'semana ${4 - semana}',
            valor: [
              for (
                var d = semana * 7;
                d < (semana == 3 ? periodo.dias : semana * 7 + 7);
                d++
              )
                em(d)?.respostas ?? 0,
            ].fold(0, (soma, n) => soma + n),
            atual: semana == 0,
          ),
      ],
    };

    return ResumoProgresso(
      periodo: periodo,
      perguntas: perguntas,
      certas: certas,
      diasComMeta: diasComMeta,
      barras: barras,
    );
  }

  /// Segunda, Terça, Quarta, Quinta, Sexta, Sábado, Domingo.
  static const _iniciais = ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'];
  static const _nomes = [
    'segunda-feira',
    'terça-feira',
    'quarta-feira',
    'quinta-feira',
    'sexta-feira',
    'sábado',
    'domingo',
  ];

  static int _diaDaSemana(DateTime hoje, int diasAtras) =>
      DateTime(hoje.year, hoje.month, hoje.day - diasAtras).weekday;

  final Periodo periodo;

  /// O número grande do anel.
  final int perguntas;
  final int certas;

  /// Dias do período em que chegou à meta diária.
  final int diasComMeta;
  final List<Barra> barras;

  /// De 0 a 1: o anel.
  double get taxaCertas => perguntas == 0 ? 0 : certas / perguntas;

  /// «72%».
  String get textoCertas => '${(taxaCertas * 100).round()}%';

  /// «5 de 7».
  String get textoMeta => '$diasComMeta de ${periodo.dias}';
}

/// A última disciplina jogada (`mat`…), ou `null` se ainda não jogou
/// nenhuma.
String? ultimaDisciplina(List<DiaEstudo> dias) {
  final ordenados = [...dias]..sort((a, b) => a.dia.compareTo(b.dia));
  for (final dia in ordenados.reversed) {
    if (dia.disciplinas.isNotEmpty) return dia.disciplinas.keys.last;
  }
  return null;
}

/// Quantas respostas houve em cada disciplina, em todos os dias guardados.
Map<String, int> usosPorDisciplina(List<DiaEstudo> dias) {
  final usos = <String, int>{};
  for (final dia in dias) {
    for (final MapEntry(:key, :value) in dia.disciplinas.entries) {
      usos[key] = (usos[key] ?? 0) + value.respostas;
    }
  }
  return usos;
}

/// Os dias seguidos com pelo menos uma resposta, até hoje. Quem ainda não
/// jogou hoje mas jogou ontem continua com a sequência de ontem.
int diasSeguidos(List<DiaEstudo> dias, {required DateTime hoje}) {
  final jogados = {
    for (final dia in dias)
      if (dia.respostas > 0) diaDe(dia.dia),
  };
  final dataHoje = diaDe(hoje);
  DateTime antes(int n) =>
      DateTime(dataHoje.year, dataHoje.month, dataHoje.day - n);
  var n = jogados.contains(dataHoje) ? 0 : 1;
  var seguidos = 0;
  while (jogados.contains(antes(n))) {
    seguidos++;
    n++;
  }
  return seguidos;
}
