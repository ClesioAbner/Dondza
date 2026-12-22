import 'package:flutter/foundation.dart';

import 'meta_diaria.dart';

/// O perfil de quem criou conta (A04 / A09) ou entrou (A05).
@immutable
class Perfil {
  const Perfil({
    required this.name,
    this.phone,
    this.goal = MetaDiaria.normal,
    this.reminder = true,
    this.reminderHour = 19,
  });

  factory Perfil.fromJson(Map<String, Object?> json) => Perfil(
    name: json['name']! as String,
    phone: json['phone'] as String?,
    goal: MetaDiaria.fromName(json['goal'] as String?),
    reminder: json['reminder'] as bool? ?? true,
    reminderHour: json['reminderHour'] as int? ?? 19,
  );

  /// Nome completo (ex.: «Ana Macuácua»).
  final String name;

  /// Só os 9 algarismos, sem +258. `null` se entrou com Google/Facebook.
  final String? phone;

  final MetaDiaria goal;

  /// Lembrete diário ligado (H38, E26).
  final bool reminder;
  final int reminderHour;

  /// Primeiro nome (ex.: «Ana»).
  String get firstName => name.trim().split(RegExp(r'\s+')).first;

  /// Iniciais para o avatar (ex.: «AM»).
  String get initials {
    final words = name.trim().split(RegExp(r'\s+'));
    final letters = [words.first, if (words.length > 1) words.last];
    return letters.map((w) => w.isEmpty ? '' : w[0].toUpperCase()).join();
  }

  Perfil copyWith({
    String? name,
    String? phone,
    MetaDiaria? goal,
    bool? reminder,
    int? reminderHour,
  }) {
    return Perfil(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      goal: goal ?? this.goal,
      reminder: reminder ?? this.reminder,
      reminderHour: reminderHour ?? this.reminderHour,
    );
  }

  Map<String, Object?> toJson() => {
    'name': name,
    'phone': phone,
    'goal': goal.name,
    'reminder': reminder,
    'reminderHour': reminderHour,
  };
}
