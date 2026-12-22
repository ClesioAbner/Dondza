import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'perfil.dart';
import 'telemovel.dart';

/// Contas sociais aceites no A05.
enum RedeSocial { google, facebook }

/// Conta e autenticação. Sem backend: [RepositorioContaFalso].
abstract interface class RepositorioConta {
  /// O perfil guardado no telemóvel, ou `null` (sem sessão).
  Perfil? load();
  Future<void> save(Perfil? profile);

  /// Envia o código de 6 números por SMS.
  Future<void> sendCode(String phone);

  /// `true` se o [code] é o que foi enviado para [phone].
  Future<bool> checkCode(String phone, String code);

  /// O perfil já criado com este número (entrar), se existir.
  Future<Perfil?> findByPhone(String phone);

  /// A conta Google ou Facebook (nome e, no Google, o email).
  Future<Perfil> socialProfile(RedeSocial provider);

  /// O perfil já criado com esta conta social (entrar), se existir.
  Future<Perfil?> findBySocial(RedeSocial provider);
}

/// Sem servidor: qualquer código de 6 números serve; o número e as redes
/// sociais da «Ana Macuácua» dos ecrãs já têm conta. O perfil fica em
/// shared_preferences.
class RepositorioContaFalso implements RepositorioConta {
  RepositorioContaFalso(this._prefs);

  static const key = 'dondza.account.v1';
  static const sampleName = 'Ana Macuácua';
  static const sampleEmail = 'ana.macuacua@gmail.com';

  /// A conta de exemplo dos ecrãs, como se viesse do servidor.
  static const sample = Perfil(
    name: sampleName,
    username: 'ana.macuacua',
    grade: '10ª classe',
    province: 'Maputo Cidade',
    photo: 's_estudo',
    email: sampleEmail,
  );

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

  /// O número da Ana nos ecrãs (84 123 4567) já tem conta e entra logo;
  /// qualquer outro é uma conta nova (pede o nome e a meta).
  static const samplePhone = '841234567';

  @override
  Future<Perfil?> findByPhone(String phone) async =>
      Telemovel.digits(phone) == samplePhone
      ? sample.copyWith(phone: samplePhone)
      : null;

  @override
  Future<Perfil> socialProfile(RedeSocial provider) async => switch (provider) {
    RedeSocial.google => const Perfil(name: sampleName, email: sampleEmail),
    RedeSocial.facebook => const Perfil(name: sampleName),
  };

  /// A conta de exemplo existe com as duas redes.
  @override
  Future<Perfil?> findBySocial(RedeSocial provider) async => sample;
}

/// Tem de ser substituído no arranque (ver `main.dart`).
final repositorioContaProvider = Provider<RepositorioConta>(
  (_) => throw UnimplementedError('repositorioContaProvider sem override'),
);
