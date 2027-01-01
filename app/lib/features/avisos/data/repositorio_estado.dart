import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Onde se lê o `estado.json` (o endereço do site, dado ao compilar com
/// `--dart-define=DONDZA_ESTADO_URL=…`). Sem endereço, o estado é sempre
/// o normal. Devolve o JSON tal como veio, para se guardar no telemóvel.
abstract interface class RepositorioEstado {
  Future<Map<String, Object?>> ler();
}

/// Lê o `estado.json` com o `HttpClient` do Dart, em poucos segundos.
class RepositorioEstadoHttp implements RepositorioEstado {
  const RepositorioEstadoHttp(this.endereco);

  final Uri endereco;

  static const _espera = Duration(seconds: 8);

  @override
  Future<Map<String, Object?>> ler() async {
    final cliente = HttpClient()..connectionTimeout = _espera;
    try {
      final pedido = await cliente.getUrl(endereco);
      final resposta = await pedido.close().timeout(_espera);
      final texto = await resposta
          .transform(utf8.decoder)
          .join()
          .timeout(_espera);
      if (resposta.statusCode != HttpStatus.ok) {
        throw HttpException('estado.json: ${resposta.statusCode}');
      }
      final json = jsonDecode(texto);
      if (json is! Map<String, Object?>) {
        throw const FormatException('estado.json inválido');
      }
      return json;
    } finally {
      cliente.close(force: true);
    }
  }
}

/// Sem site: o JSON que se lhe der (nos testes, a hora de voltar ou uma
/// versão nova); vazio, tudo normal.
class RepositorioEstadoFalso implements RepositorioEstado {
  RepositorioEstadoFalso([this.json = const {}]);

  Map<String, Object?> json;
  var lidas = 0;

  @override
  Future<Map<String, Object?>> ler() async {
    lidas++;
    return json;
  }
}

final repositorioEstadoProvider = Provider<RepositorioEstado>((ref) {
  const endereco = String.fromEnvironment('DONDZA_ESTADO_URL');
  return endereco.isEmpty
      ? RepositorioEstadoFalso()
      : RepositorioEstadoHttp(Uri.parse(endereco));
});

/// O que os avisos guardam no telemóvel: a última leitura do estado (para
/// ler no máximo uma vez por hora) e até quando a versão nova está calada.
abstract interface class RepositorioAvisos {
  ({DateTime em, Map<String, Object?> json})? get ultimaLeitura;
  Future<void> guardarLeitura(DateTime em, Map<String, Object?> json);

  DateTime? get versaoCaladaAte;
  Future<void> calarVersao(DateTime ate);

  /// Se está inscrito no tópico «voltamos» (para sair ao abrir).
  bool get esperaRegresso;
  Future<void> marcarEspera(bool espera);
}

class RepositorioAvisosLocal implements RepositorioAvisos {
  RepositorioAvisosLocal(this._prefs);

  static const chave = 'dondza.avisos.v1';

  final SharedPreferencesWithCache _prefs;

  Map<String, Object?> get _dados {
    final texto = _prefs.getString(chave);
    if (texto == null) return {};
    try {
      final json = jsonDecode(texto);
      return json is Map<String, Object?> ? json : {};
    } on FormatException {
      return {};
    }
  }

  Future<void> _mudar(void Function(Map<String, Object?> dados) mudar) {
    final dados = _dados;
    mudar(dados);
    return _prefs.setString(chave, jsonEncode(dados));
  }

  DateTime? _data(Object? valor) =>
      valor is int ? DateTime.fromMillisecondsSinceEpoch(valor) : null;

  @override
  ({DateTime em, Map<String, Object?> json})? get ultimaLeitura {
    final dados = _dados;
    final em = _data(dados['lidoEm']);
    final json = dados['estado'];
    if (em == null || json is! Map<String, Object?>) return null;
    return (em: em, json: json);
  }

  @override
  Future<void> guardarLeitura(DateTime em, Map<String, Object?> json) =>
      _mudar((dados) {
        dados['lidoEm'] = em.millisecondsSinceEpoch;
        dados['estado'] = json;
      });

  @override
  DateTime? get versaoCaladaAte => _data(_dados['versaoCaladaAte']);

  @override
  Future<void> calarVersao(DateTime ate) =>
      _mudar((dados) => dados['versaoCaladaAte'] = ate.millisecondsSinceEpoch);

  @override
  bool get esperaRegresso => _dados['esperaRegresso'] == true;

  @override
  Future<void> marcarEspera(bool espera) =>
      _mudar((dados) => dados['esperaRegresso'] = espera);
}

/// Em memória: testes, e a app antes de `main.dart` ligar o local.
class RepositorioAvisosMemoria implements RepositorioAvisos {
  @override
  ({DateTime em, Map<String, Object?> json})? ultimaLeitura;

  @override
  DateTime? versaoCaladaAte;

  @override
  bool esperaRegresso = false;

  @override
  Future<void> guardarLeitura(DateTime em, Map<String, Object?> json) async =>
      ultimaLeitura = (em: em, json: json);

  @override
  Future<void> calarVersao(DateTime ate) async => versaoCaladaAte = ate;

  @override
  Future<void> marcarEspera(bool espera) async => esperaRegresso = espera;
}

final repositorioAvisosProvider = Provider<RepositorioAvisos>(
  (_) => RepositorioAvisosMemoria(),
);

/// «Avisa-me quando voltar»: o tópico `voltamos` do Cloud Messaging. Até
/// haver Firebase, [TopicoVoltamosFalso] só guarda o pedido.
abstract interface class TopicoVoltamos {
  Future<void> subscrever();
  Future<void> sair();
}

class TopicoVoltamosFalso implements TopicoVoltamos {
  var inscrito = false;

  @override
  Future<void> subscrever() async => inscrito = true;

  @override
  Future<void> sair() async => inscrito = false;
}

final topicoVoltamosProvider = Provider<TopicoVoltamos>(
  (_) => TopicoVoltamosFalso(),
);
