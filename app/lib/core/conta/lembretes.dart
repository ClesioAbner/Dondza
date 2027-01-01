import 'package:flutter/foundation.dart';

/// O que a pessoa escolheu em «Lembretes» (`2-lembretes`): a hora, os dias
/// e os outros avisos («Avisa-me também»). Fica no perfil, para um
/// telemóvel novo os receber (`PATCH /eu`).
///
/// Os dias são os de [DateTime.weekday]: 1 é segunda, 7 é domingo.
@immutable
class Lembretes {
  const Lembretes({
    this.ligado = true,
    this.hora = 19,
    this.minuto = 0,
    this.dias = segundaASabado,
    this.desafios = true,
    this.turma = true,
    this.fimDesafio = false,
  }) : assert(hora >= 0 && hora < 24),
       assert(minuto >= 0 && minuto < 60);

  /// Lê o que as versões anteriores guardaram: `reminder`, `reminderHour`
  /// e `avisosDesafios` são as chaves de antes; as outras são novas.
  factory Lembretes.fromJson(Map<String, Object?> json) => Lembretes(
    ligado: json['reminder'] as bool? ?? true,
    hora: json['reminderHour'] as int? ?? 19,
    minuto: json['reminderMinute'] as int? ?? 0,
    dias: switch (json['reminderDays']) {
      final List<Object?> lista => {...lista.whereType<int>()},
      _ => segundaASabado,
    },
    desafios: json['avisosDesafios'] as bool? ?? true,
    turma: json['avisosTurma'] as bool? ?? true,
    fimDesafio: json['avisosFimDesafio'] as bool? ?? false,
  );

  /// À partida: de segunda a sábado.
  static const segundaASabado = {1, 2, 3, 4, 5, 6};

  /// Os nomes dos dias, de segunda (1) a domingo (7).
  static const nomesDias = [
    'segunda',
    'terça',
    'quarta',
    'quinta',
    'sexta',
    'sábado',
    'domingo',
  ];

  /// As letras dos botões dos dias: S T Q Q S S D.
  static const letrasDias = ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'];

  /// O interruptor do cartão da hora.
  final bool ligado;
  final int hora;

  /// De 5 em 5 (`3-mudar-a-hora`).
  final int minuto;
  final Set<int> dias;

  /// «Quando me desafiam».
  final bool desafios;

  /// «Quando a turma vai jogar».
  final bool turma;

  /// «Quando acaba um desafio».
  final bool fimDesafio;

  /// Sem nenhum dia escolhido, o lembrete desliga-se.
  bool get activo => ligado && dias.isNotEmpty;

  /// «18:00».
  String get textoHora =>
      '${hora.toString().padLeft(2, '0')}:${minuto.toString().padLeft(2, '0')}';

  /// A frase por cima da hora: «Todos os dias», «Segunda a sexta»,
  /// «Segunda, quarta e sexta». Três dias seguidos ou mais dizem-se «de…
  /// a…».
  String get frase {
    final ordem = dias.toList()..sort();
    if (ordem.isEmpty) return 'Nenhum dia';
    if (ordem.length == 7) return 'Todos os dias';
    final seguidos = ordem.last - ordem.first == ordem.length - 1;
    final nomes = ordem.map(_nome).toList();
    final texto = seguidos && ordem.length >= 3
        ? '${nomes.first} a ${nomes.last}'
        : nomes.length == 1
        ? nomes.single
        : '${nomes.sublist(0, nomes.length - 1).join(', ')} e ${nomes.last}';
    return texto[0].toUpperCase() + texto.substring(1);
  }

  /// A linha das Definições: «Segunda a sábado, 18:00» ou «Desligados».
  String get resumo => activo ? '$frase, $textoHora' : 'Desligados';

  static String _nome(int dia) => nomesDias[dia - 1];

  Lembretes copyWith({
    bool? ligado,
    int? hora,
    int? minuto,
    Set<int>? dias,
    bool? desafios,
    bool? turma,
    bool? fimDesafio,
  }) => Lembretes(
    ligado: ligado ?? this.ligado,
    hora: hora ?? this.hora,
    minuto: minuto ?? this.minuto,
    dias: dias ?? this.dias,
    desafios: desafios ?? this.desafios,
    turma: turma ?? this.turma,
    fimDesafio: fimDesafio ?? this.fimDesafio,
  );

  /// Tira ou põe um [dia].
  Lembretes comDia(int dia) => copyWith(
    dias: dias.contains(dia) ? ({...dias}..remove(dia)) : {...dias, dia},
  );

  Map<String, Object?> toJson() => {
    'reminder': ligado,
    'reminderHour': hora,
    'reminderMinute': minuto,
    'reminderDays': dias.toList()..sort(),
    'avisosDesafios': desafios,
    'avisosTurma': turma,
    'avisosFimDesafio': fimDesafio,
  };

  @override
  bool operator ==(Object other) =>
      other is Lembretes &&
      other.ligado == ligado &&
      other.hora == hora &&
      other.minuto == minuto &&
      setEquals(other.dias, dias) &&
      other.desafios == desafios &&
      other.turma == turma &&
      other.fimDesafio == fimDesafio;

  @override
  int get hashCode => Object.hash(
    ligado,
    hora,
    minuto,
    Object.hashAllUnordered(dias),
    desafios,
    turma,
    fimDesafio,
  );
}
