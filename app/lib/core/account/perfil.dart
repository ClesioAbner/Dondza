import 'package:flutter/foundation.dart';

import 'meta_diaria.dart';
import 'objectivo.dart';

/// O perfil de quem criou conta (A04 / A09) ou entrou (A05).
@immutable
class Perfil {
  const Perfil({
    required this.name,
    this.phone,
    this.username,
    this.grade,
    this.province,
    this.photo,
    this.email,
    this.goal = MetaDiaria.normal,
    this.reminder = true,
    this.reminderHour = 19,
    this.school,
    this.city,
    this.objective,
    this.dailyQuestions = 10,
    this.photoPath,
  });

  factory Perfil.fromJson(Map<String, Object?> json) => Perfil(
    name: json['name']! as String,
    phone: json['phone'] as String?,
    username: json['username'] as String?,
    grade: json['grade'] as String?,
    province: json['province'] as String?,
    photo: json['photo'] as String?,
    email: json['email'] as String?,
    goal: MetaDiaria.fromName(json['goal'] as String?),
    reminder: json['reminder'] as bool? ?? true,
    reminderHour: json['reminderHour'] as int? ?? 19,
    school: json['school'] as String?,
    city: json['city'] as String?,
    objective: Objectivo.fromName(json['objective'] as String?),
    dailyQuestions: json['dailyQuestions'] as int? ?? 10,
    photoPath: json['photoPath'] as String?,
  );

  /// Nome completo (ex.: «Ana Macuácua»).
  final String name;

  /// Só os 9 algarismos, sem +258. `null` se entrou com Google/Facebook.
  final String? phone;

  /// Sem o «@». Se faltar, usa-se [suggestedUsername].
  final String? username;

  /// Ex.: «10ª classe» (opcional).
  final String? grade;

  /// Ex.: «Maputo Cidade» (opcional).
  final String? province;

  /// Foto de exemplo em `assets/img/<photo>.jpg`; `null` mostra as iniciais.
  final String? photo;

  /// Conta Google ligada (E27).
  final String? email;

  final MetaDiaria goal;

  /// Lembrete diário ligado (H38, E26).
  final bool reminder;
  final int reminderHour;

  /// Escola (opcional) e cidade, do registo novo (CriarPerfil).
  final String? school;
  final String? city;

  /// O que quer melhorar primeiro (Objectivo).
  final Objectivo? objective;

  /// Meta diária em perguntas (Dados, Plano).
  final int dailyQuestions;

  /// A fotografia escolhida no EditarPerfil: o caminho da cópia guardada na
  /// pasta da app. Tem prioridade sobre [photo].
  final String? photoPath;

  /// Primeiro nome (ex.: «Ana»).
  String get firstName => _words.first;

  /// Iniciais para o avatar (ex.: «AM»).
  String get initials {
    final letters = [_words.first, if (_words.length > 1) _words.last];
    return letters.map((w) => w.isEmpty ? '' : w[0].toUpperCase()).join();
  }

  /// «ana.macuacua»: primeiro e último nome, sem acentos.
  String get suggestedUsername {
    final parts = [_words.first, if (_words.length > 1) _words.last];
    return parts.map(_plain).join('.');
  }

  /// O nome de utilizador a mostrar, sem o «@».
  String get handle => username ?? suggestedUsername;

  List<String> get _words => name.trim().split(RegExp(r'\s+'));

  static const _accents = {
    'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'é': 'e', 'ê': 'e', //
    'í': 'i', 'ó': 'o', 'ô': 'o', 'õ': 'o', 'ú': 'u', 'ç': 'c',
  };

  static String _plain(String word) => word
      .toLowerCase()
      .split('')
      .map((c) => _accents[c] ?? c)
      .where((c) => RegExp('[a-z0-9]').hasMatch(c))
      .join();

  Perfil copyWith({
    String? name,
    String? phone,
    String? username,
    String? grade,
    String? province,
    String? photo,
    String? email,
    MetaDiaria? goal,
    bool? reminder,
    int? reminderHour,
    String? school,
    String? city,
    Objectivo? objective,
    int? dailyQuestions,
    String? photoPath,
  }) {
    return Perfil(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      username: username ?? this.username,
      grade: grade ?? this.grade,
      province: province ?? this.province,
      photo: photo ?? this.photo,
      email: email ?? this.email,
      goal: goal ?? this.goal,
      reminder: reminder ?? this.reminder,
      reminderHour: reminderHour ?? this.reminderHour,
      school: school ?? this.school,
      city: city ?? this.city,
      objective: objective ?? this.objective,
      dailyQuestions: dailyQuestions ?? this.dailyQuestions,
      photoPath: photoPath ?? this.photoPath,
    );
  }

  Map<String, Object?> toJson() => {
    'name': name,
    'phone': phone,
    'username': username,
    'grade': grade,
    'province': province,
    'photo': photo,
    'email': email,
    'goal': goal.name,
    'reminder': reminder,
    'reminderHour': reminderHour,
    'school': school,
    'city': city,
    'objective': objective?.name,
    'dailyQuestions': dailyQuestions,
    'photoPath': photoPath,
  };
}
