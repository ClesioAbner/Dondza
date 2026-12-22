import 'package:flutter/foundation.dart';

/// Onde está uma batalha por turnos (K01).
enum FaseBatalha {
  /// O adversário já jogou: é a tua vez.
  tuaVez,

  /// Jogaste: à espera do adversário.
  espera,

  /// Acabou.
  terminada,
}

/// Uma batalha 1 contra 1 por turnos. Em cada ronda o adversário joga
/// primeiro; [mine] e [theirs] dizem se cada um acertou (`null`: saltou).
@immutable
class Batalha {
  const Batalha({
    required this.id,
    required this.opponentId,
    required this.category,
    required this.rounds,
    this.mine = const [],
    this.theirs = const [],
    this.sent,
    this.expires,
    this.finished = false,
  });

  factory Batalha.fromJson(Map<String, Object?> json, {required int rounds}) {
    List<bool?> answers(Object? raw) => [...(raw! as List<Object?>).cast()];
    return Batalha(
      id: json['id']! as String,
      opponentId: json['opponent']! as String,
      category: json['category']! as String,
      rounds: rounds,
      mine: answers(json['mine']),
      theirs: answers(json['theirs']),
      sent: json['sent'] as String?,
      expires: json['expires'] as String?,
      finished: json['finished'] as bool? ?? false,
    );
  }

  final String id;
  final String opponentId;

  /// Id do tema (ex.: `matematica`).
  final String category;
  final int rounds;
  final List<bool?> mine;
  final List<bool?> theirs;

  /// À espera: «enviada há 2 h» e o tempo que falta («22 h»).
  final String? sent;
  final String? expires;
  final bool finished;

  FaseBatalha get phase {
    if (finished || mine.length >= rounds) return FaseBatalha.terminada;
    return theirs.length > mine.length
        ? FaseBatalha.tuaVez
        : FaseBatalha.espera;
  }

  /// A ronda que se joga agora (1…[rounds]).
  int get round => (mine.length + 1).clamp(1, rounds);

  /// Pontos nas rondas que os dois já jogaram.
  int get myScore => _score(mine);
  int get theirScore => _score(theirs);

  int _score(List<bool?> answers) {
    final played = mine.length < theirs.length ? mine.length : theirs.length;
    return answers.take(played).where((a) => a ?? false).length;
  }

  bool get won => myScore > theirScore;
}
