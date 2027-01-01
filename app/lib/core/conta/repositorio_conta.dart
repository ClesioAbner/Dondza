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
  Perfil? ler();
  Future<void> guardar(Perfil? perfil);

  /// Envia o código de 6 números para o [email] (no servidor).
  Future<void> enviarCodigo(String email);

  /// `true` se o [codigo] é o que foi enviado para [email].
  Future<bool> confirmarCodigo(String email, String codigo);

  /// O perfil já criado com este email (entrar), se existir.
  Future<Perfil?> procurarPorEmail(String email);

  /// A conta Google ou Facebook (nome e, no Google, o email).
  Future<Perfil> perfilDaRede(RedeSocial rede);

  /// O perfil já criado com esta conta social (entrar), se existir.
  Future<Perfil?> procurarPorRede(RedeSocial rede);

  /// Apaga a conta no servidor (perfil, progresso, pontos, documentos).
  /// Sem rede, lança: a app não apaga nem finge que apagou.
  Future<void> apagar();

  /// Liga outra forma de entrar à conta (`linkWithCredential`): abre a
  /// conta da [rede] e junta-a. Lança se a pessoa desistir.
  Future<void> ligar(RedeSocial rede);
}

/// Sem servidor: qualquer código de 6 números serve; o email e as redes
/// sociais da «Ana Macuácua» dos ecrãs já têm conta. O perfil fica em
/// shared_preferences.
class RepositorioContaFalso implements RepositorioConta {
  RepositorioContaFalso(this._prefs);

  static const chave = 'dondza.account.v1';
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

  /// Só em memória (testes).
  RepositorioContaFalso.emMemoria([this._memoria]) : _prefs = null;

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
  Future<void> enviarCodigo(String email) async {}

  /// O código que os exemplos dão como errado (`12-conta/4-codigo-errado`);
  /// qualquer outro de 6 números está certo.
  static const codigoErrado = '481920';

  @override
  Future<bool> confirmarCodigo(String email, String codigo) async =>
      codigo != codigoErrado && RegExp(r'^\d{6}$').hasMatch(codigo);

  /// O email da Ana já tem conta e entra logo; qualquer outro é uma conta
  /// nova (pede o nome).
  @override
  Future<Perfil?> procurarPorEmail(String email) async =>
      Email.limpo(email) == emailExemplo ? exemplo : null;

  @override
  Future<Perfil> perfilDaRede(RedeSocial rede) async => switch (rede) {
    RedeSocial.google => const Perfil(nome: nomeExemplo, email: emailExemplo),
    RedeSocial.facebook => const Perfil(nome: nomeExemplo),
  };

  /// A conta de exemplo existe com as duas redes.
  @override
  Future<Perfil?> procurarPorRede(RedeSocial rede) async => exemplo;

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
