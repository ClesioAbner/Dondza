import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'forma_entrada.dart';
import 'perfil.dart';
import 'ultima_conta.dart';

/// As contas sociais das páginas de entrar e de criar conta.
enum RedeSocial {
  google,
  facebook;

  /// A mesma rede, como forma de entrar («Entras com Google»).
  FormaEntrada get forma => FormaEntrada.values.byName(name);
}

/// A conta no telemóvel e no servidor. Entrar e a password são do
/// `ServicoAutenticacao`. Sem backend: [RepositorioContaFalso].
abstract interface class RepositorioConta {
  /// O perfil guardado no telemóvel, ou `null` (sem sessão).
  Perfil? ler();
  Future<void> guardar(Perfil? perfil);

  /// Quem usou este telemóvel da última vez, ou `null`.
  UltimaConta? ultima();

  /// Guarda quem terminou a sessão; `null` esquece («Usar outra conta»).
  Future<void> lembrar(UltimaConta? conta);

  /// Apaga a conta no servidor (perfil, progresso, pontos, documentos).
  /// Sem rede, lança: a app não apaga nem finge que apagou.
  Future<void> apagar();

  /// Liga outra forma de entrar à conta (`linkWithCredential`): abre a
  /// conta da [rede] e junta-a. Lança se a pessoa desistir.
  Future<void> ligar(RedeSocial rede);
}

/// Sem servidor: o perfil e a última conta ficam em shared_preferences.
/// A «Ana Macuácua» é a conta de exemplo dos ecrãs.
class RepositorioContaFalso implements RepositorioConta {
  RepositorioContaFalso(this._prefs);

  static const chave = 'dondza.account.v1';
  static const chaveUltima = 'dondza.ultima-conta.v1';
  static const nomeExemplo = 'Ana Macuácua';
  static const emailExemplo = 'ana.macuacua@gmail.com';

  /// A conta de exemplo dos ecrãs, como se viesse do servidor.
  static const exemplo = Perfil(
    nome: nomeExemplo,
    classe: '10.ª classe',
    provincia: 'Maputo Cidade',
    foto: 's_estudo',
    email: emailExemplo,
    entrada: FormaEntrada.google,
  );

  final SharedPreferencesWithCache? _prefs;
  Perfil? _memoria;
  UltimaConta? _ultimaMemoria;

  /// Só em memória (testes).
  RepositorioContaFalso.emMemoria([this._memoria, this._ultimaMemoria])
    : _prefs = null;

  @override
  Perfil? ler() {
    final prefs = _prefs;
    if (prefs == null) return _memoria;
    final texto = prefs.getString(chave);
    if (texto == null) return null;
    try {
      return Perfil.fromJson(jsonDecode(texto) as Map<String, Object?>);
    } on Object catch (erro) {
      debugPrint('Perfil inválido, a ignorar: $erro');
      return null;
    }
  }

  @override
  Future<void> guardar(Perfil? perfil) async {
    final prefs = _prefs;
    if (prefs == null) {
      _memoria = perfil;
    } else if (perfil == null) {
      await prefs.remove(chave);
    } else {
      await prefs.setString(chave, jsonEncode(perfil.toJson()));
    }
  }

  @override
  UltimaConta? ultima() {
    final prefs = _prefs;
    if (prefs == null) return _ultimaMemoria;
    final texto = prefs.getString(chaveUltima);
    if (texto == null) return null;
    try {
      return UltimaConta.fromJson(jsonDecode(texto) as Map<String, Object?>);
    } on Object catch (erro) {
      debugPrint('Última conta inválida, a ignorar: $erro');
      return null;
    }
  }

  @override
  Future<void> lembrar(UltimaConta? conta) async {
    final prefs = _prefs;
    if (prefs == null) {
      _ultimaMemoria = conta;
    } else if (conta == null) {
      await prefs.remove(chaveUltima);
    } else {
      await prefs.setString(chaveUltima, jsonEncode(conta.toJson()));
    }
  }

  /// Sem servidor, não há nada para apagar lá.
  @override
  Future<void> apagar() async {}

  /// Sem servidor, ligar dá sempre certo.
  @override
  Future<void> ligar(RedeSocial rede) async {}
}

/// Tem de ser substituído no arranque (ver `main.dart`).
final repositorioContaProvider = Provider<RepositorioConta>(
  (_) => throw UnimplementedError('repositorioContaProvider sem override'),
);
