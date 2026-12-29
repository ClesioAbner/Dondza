import 'package:flutter/foundation.dart';

import 'forma_entrada.dart';
import 'objectivo.dart';

/// O perfil de quem criou conta (Nome) ou entrou (Google, Facebook, email).
@immutable
class Perfil {
  const Perfil({
    required this.name,
    this.grade,
    this.province,
    this.photo,
    this.email,
    this.reminder = true,
    this.reminderHour = 19,
    this.school,
    this.city,
    this.objective,
    this.dailyQuestions = 10,
    this.photoPath,
    this.entrada,
    this.avisosDesafios = true,
  });

  factory Perfil.fromJson(Map<String, Object?> json) => Perfil(
    name: json['name']! as String,
    grade: json['grade'] as String?,
    province: json['province'] as String?,
    photo: json['photo'] as String?,
    email: json['email'] as String?,
    reminder: json['reminder'] as bool? ?? true,
    reminderHour: json['reminderHour'] as int? ?? 19,
    school: json['school'] as String?,
    city: json['city'] as String?,
    objective: Objectivo.fromName(json['objective'] as String?),
    dailyQuestions: json['dailyQuestions'] as int? ?? 10,
    photoPath: json['photoPath'] as String?,
    entrada: FormaEntrada.deNome(json['entrada'] as String?),
    avisosDesafios: json['avisosDesafios'] as bool? ?? true,
  );

  /// Nome completo (ex.: «Ana Macuácua»).
  final String name;

  /// Ex.: «10.ª classe» (opcional).
  final String? grade;

  /// Ex.: «Maputo Cidade» (opcional).
  final String? province;

  /// Foto de exemplo em `assets/img/<photo>.jpg`; `null` mostra as iniciais.
  final String? photo;

  /// O email com que entrou (Google, Facebook ou o código por email).
  final String? email;

  /// Lembrete diário ligado (Definições).
  final bool reminder;
  final int reminderHour;

  /// Escola (opcional) e cidade, escritas no EditarPerfil.
  final String? school;
  final String? city;

  /// O que quer melhorar primeiro (Objectivo).
  final Objectivo? objective;

  /// Meta diária em perguntas (10 numa conta nova).
  final int dailyQuestions;

  /// A fotografia escolhida no EditarPerfil: o caminho da cópia guardada na
  /// pasta da app. Tem prioridade sobre [photo].
  final String? photoPath;

  /// Como entrou nesta sessão (Google, Facebook ou email); `null` nos
  /// perfis guardados antes de se saber.
  final FormaEntrada? entrada;

  /// Avisar quando um amigo o desafia (Definições → «Desafios dos amigos»).
  final bool avisosDesafios;

  /// Primeiro nome (ex.: «Ana»).
  String get firstName => _words.first;

  /// O que identifica a pessoa e escolhe o bicho do avatar. Até haver
  /// servidor (que dará um id próprio), é o email com que entrou.
  String get identificador => email ?? name;

  List<String> get _words => name.trim().split(RegExp(r'\s+'));

  Perfil copyWith({
    String? name,
    String? grade,
    String? province,
    String? photo,
    String? email,
    bool? reminder,
    int? reminderHour,
    String? school,
    String? city,
    Objectivo? objective,
    int? dailyQuestions,
    String? photoPath,
    FormaEntrada? entrada,
    bool? avisosDesafios,
  }) {
    return Perfil(
      name: name ?? this.name,
      grade: grade ?? this.grade,
      province: province ?? this.province,
      photo: photo ?? this.photo,
      email: email ?? this.email,
      reminder: reminder ?? this.reminder,
      reminderHour: reminderHour ?? this.reminderHour,
      school: school ?? this.school,
      city: city ?? this.city,
      objective: objective ?? this.objective,
      dailyQuestions: dailyQuestions ?? this.dailyQuestions,
      photoPath: photoPath ?? this.photoPath,
      entrada: entrada ?? this.entrada,
      avisosDesafios: avisosDesafios ?? this.avisosDesafios,
    );
  }

  Map<String, Object?> toJson() => {
    'name': name,
    'grade': grade,
    'province': province,
    'photo': photo,
    'email': email,
    'reminder': reminder,
    'reminderHour': reminderHour,
    'school': school,
    'city': city,
    'objective': objective?.name,
    'dailyQuestions': dailyQuestions,
    'photoPath': photoPath,
    'entrada': entrada?.name,
    'avisosDesafios': avisosDesafios,
  };
}
