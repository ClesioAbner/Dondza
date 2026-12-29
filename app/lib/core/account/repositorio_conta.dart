import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'email.dart';
import 'forma_entrada.dart';
import 'perfil.dart';

/// As contas sociais da folha de entrar.
enum RedeSocial {
  google,
  facebook;

  /// A mesma rede, como forma de entrar («Entras com Google»).
  FormaEntrada get forma => FormaEntrada.values.byName(name);
}

/// Conta e autenticação. Sem backend: [RepositorioContaFalso].
abstract interface class RepositorioConta {
  /// O perfil guardado no telemóvel, ou `null` (sem sessão).
  Perfil? load();
  Future<void> save(Perfil? profile);

  /// Envia o código de 6 números para o [email] (no servidor).
  Future<void> sendCode(String email);

  /// `true` se o [code] é o que foi enviado para [email].
  Future<bool> checkCode(String email, String code);

  /// O perfil já criado com este email (entrar), se existir.
  Future<Perfil?> findByEmail(String email);

  /// A conta Google ou Facebook (nome e, no Google, o email).
  Future<Perfil> socialProfile(RedeSocial provider);

  /// O perfil já criado com esta conta social (entrar), se existir.
  Future<Perfil?> findBySocial(RedeSocial provider);
}

/// Sem servidor: qualquer código de 6 números serve; o email e as redes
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
    grade: '10.ª classe',
    province: 'Maputo Cidade',
    photo: 's_estudo',
    email: sampleEmail,
    entrada: FormaEntrada.google,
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
  Future<void> sendCode(String email) async {}

  @override
  Future<bool> checkCode(String email, String code) async =>
      RegExp(r'^\d{6}$').hasMatch(code);

  /// O email da Ana já tem conta e entra logo; qualquer outro é uma conta
  /// nova (pede o nome).
  @override
  Future<Perfil?> findByEmail(String email) async =>
      Email.limpo(email) == sampleEmail ? sample : null;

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
