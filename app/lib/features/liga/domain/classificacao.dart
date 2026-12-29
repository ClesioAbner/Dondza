import 'package:flutter/foundation.dart';

/// Que classificação se vê na Liga.
enum Ambito {
  liga('Liga'),
  turma('Turma'),
  escola('Escola');

  const Ambito(this.texto);

  final String texto;
}

/// Uma linha de uma classificação (pessoa ou, na escola, turma).
@immutable
class Lugar {
  const Lugar({
    required this.nome,
    required this.pontos,
    this.foto,
    this.souEu = false,
  });

  factory Lugar.fromJson(Map<String, Object?> json) => Lugar(
    nome: json['name']! as String,
    pontos: json['points']! as int,
    foto: json['photo'] as String?,
    souEu: json['me'] as bool? ?? false,
  );

  final String nome;
  final int pontos;

  /// Foto de exemplo (`assets/img/<foto>.jpg`); `null` mostra a inicial.
  final String? foto;

  /// É a própria pessoa (ou a turma dela).
  final bool souEu;

  /// Nome na lista da Liga: a própria pessoa leva «(tu)».
  String get texto => souEu ? '$nome (tu)' : nome;

  Lugar copyWith({String? nome, String? foto}) => Lugar(
    nome: nome ?? this.nome,
    pontos: pontos,
    foto: foto ?? this.foto,
    souEu: souEu,
  );
}

/// A liga da semana e as três classificações (liga, turma e escola).
/// Sem backend vem de `assets/data/liga.json`.
@immutable
class Liga {
  const Liga({
    required this.nome,
    required this.ligaSeguinte,
    required this.diasQueFaltam,
    required this.sobem,
    required this.turma,
    required this.classificacoes,
  });

  factory Liga.fromJson(Map<String, Object?> json) {
    final classificacoes = json['rankings']! as Map<String, Object?>;
    return Liga(
      nome: json['league']! as String,
      ligaSeguinte: json['nextLeague']! as String,
      diasQueFaltam: json['endsInDays']! as int,
      sobem: json['promoted']! as int,
      turma: json['className']! as String,
      classificacoes: {
        for (final ambito in Ambito.values)
          ambito: [
            for (final item in classificacoes[ambito.name]! as List<Object?>)
              Lugar.fromJson(item! as Map<String, Object?>),
          ]..sort((a, b) => b.pontos.compareTo(a.pontos)),
      },
    );
  }

  /// Ex.: «Liga Ouro».
  final String nome;

  /// A liga para onde sobem os primeiros (ex.: «Diamante»).
  final String ligaSeguinte;
  final int diasQueFaltam;

  /// Quantos sobem no fim da semana.
  final int sobem;

  /// A turma da pessoa (ex.: «10.ª B»).
  final String turma;

  /// Cada classificação, já ordenada do primeiro para o último.
  final Map<Ambito, List<Lugar>> classificacoes;

  /// «Termina em 3 dias. Os 5 primeiros sobem para Diamante.»
  String get resumo {
    final dias = switch (diasQueFaltam) {
      0 => 'Termina hoje',
      1 => 'Termina amanhã',
      final n => 'Termina em $n dias',
    };
    return '$dias. Os $sobem primeiros sobem para $ligaSeguinte.';
  }
}
