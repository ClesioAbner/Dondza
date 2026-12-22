import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'perfil.dart';
import 'telemovel.dart';

/// Contas sociais aceites no A03 / A05.
enum RedeSocial { google, facebook }

/// Conta e autenticação. Sem backend: [RepositorioContaFalso].
abstract interface class RepositorioConta {
  /// O perfil guardado no telemóvel, ou `null` (convidado).
  Perfil? load();
  Future<void> save(Perfil? profile);

  /// Envia o código de 6 números por SMS.
  Future<void> sendCode(String phone);

  /// `true` se o [code] é o que foi enviado para [phone].
  Future<bool> checkCode(String phone, String code);

  /// O perfil já criado com este número (entrar), se existir.
  Future<Perfil?> findByPhone(String phone);

  /// Nome da conta Google ou Facebook.
  Future<String> socialName(RedeSocial provider);
}

/// Sem servidor: qualquer código de 6 números serve e todas as contas
/// são a «Ana Macuácua» dos ecrãs. O perfil fica em shared_preferences.
class RepositorioContaFalso implements RepositorioConta {
  RepositorioContaFalso(this._prefs);

  static const key = 'dondza.account.v1';
  static const sampleName = 'Ana Macuácua';

  final SharedPreferencesWithCache? _prefs;
  Perfil? _memory;

  /// Só em memória (testes).
  RepositorioContaFalso.inMemory([this._memory]) : _prefs = null;

  @override
  Perfil? load() {
    final prefs = _prefs;
    if (prefs == null) return _memory;
    final raw = prefs.getString(key);
    if (raw == null) return null;
    try {
      return Perfil.fromJson(jsonDecode(raw) as Map<String, Object?>);
    } on Object catch (error) {
      debugPrint('Perfil inválido, a ignorar: $error');
      return null;
    }
  }

  @override
  Future<void> save(Perfil? profile) async {
    final prefs = _prefs;
    if (prefs == null) {
      _memory = profile;
    } else if (profile == null) {
      await prefs.remove(key);
    } else {
      await prefs.setString(key, jsonEncode(profile.toJson()));
    }
  }

  @override
  Future<void> sendCode(String phone) async {}

  @override
  Future<bool> checkCode(String phone, String code) async =>
      RegExp(r'^\d{6}$').hasMatch(code);

  @override
  Future<Perfil?> findByPhone(String phone) async =>
      Perfil(name: sampleName, phone: Telemovel.digits(phone));

  @override
  Future<String> socialName(RedeSocial provider) async => sampleName;
}

/// Tem de ser substituído no arranque (ver `main.dart`).
final repositorioContaProvider = Provider<RepositorioConta>(
  (_) => throw UnimplementedError('repositorioContaProvider sem override'),
);
