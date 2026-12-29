import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// O lembrete diário (Permissoes, Notificacao, SemPermissao): pedir a
/// licença do Android, marcar a hora e abrir as definições.
abstract interface class ServicoLembretes {
  /// Mostra o pedido do sistema (Notificacao). `true` se o aluno deixou.
  Future<bool> pedirPermissao();

  /// Se pode mostrar notificações agora, sem perguntar nada ao aluno.
  Future<bool> temPermissao();

  /// Um aviso por dia, à [hora] (0–23).
  Future<void> agendar(int hora);

  Future<void> cancelar();

  /// As definições de notificações da DONDZA no Android.
  Future<void> abrirDefinicoes();
}

/// Fala com `MainActivity.kt` pelo canal `dondza/lembretes`.
class ServicoLembretesAndroid implements ServicoLembretes {
  const ServicoLembretesAndroid();

  static const _canal = MethodChannel('dondza/lembretes');

  @override
  Future<bool> pedirPermissao() async =>
      await _canal.invokeMethod<bool>('pedirPermissao') ?? false;

  @override
  Future<bool> temPermissao() async =>
      await _canal.invokeMethod<bool>('temPermissao') ?? false;

  @override
  Future<void> agendar(int hora) =>
      _canal.invokeMethod<void>('agendar', {'hora': hora});

  @override
  Future<void> cancelar() => _canal.invokeMethod<void>('cancelar');

  @override
  Future<void> abrirDefinicoes() =>
      _canal.invokeMethod<void>('abrirDefinicoes');
}

/// Para os testes: responde o que se lhe disser e lembra-se do que fez.
class ServicoLembretesFalso implements ServicoLembretes {
  ServicoLembretesFalso({this.deixa = true, bool? permitido})
    : permitido = permitido ?? deixa;

  /// A resposta ao pedido do sistema.
  bool deixa;

  /// Se já pode mostrar notificações (muda com o pedido).
  bool permitido;
  int? horaAgendada;
  var definicoesAbertas = 0;

  @override
  Future<bool> pedirPermissao() async => permitido = deixa;

  @override
  Future<bool> temPermissao() async => permitido;

  @override
  Future<void> agendar(int hora) async => horaAgendada = hora;

  @override
  Future<void> cancelar() async => horaAgendada = null;

  @override
  Future<void> abrirDefinicoes() async => definicoesAbertas++;
}

final servicoLembretesProvider = Provider<ServicoLembretes>(
  (_) => const ServicoLembretesAndroid(),
);

/// Se já se perguntou ao aluno pelo lembrete (Permissoes aparece uma vez).
abstract interface class RepositorioLembretes {
  bool get perguntado;

  Future<void> marcarPerguntado();
}

class RepositorioLembretesLocal implements RepositorioLembretes {
  RepositorioLembretesLocal(this._prefs);

  static const chave = 'dondza.lembrete-perguntado.v1';

  final SharedPreferencesWithCache _prefs;

  @override
  bool get perguntado => _prefs.getBool(chave) ?? false;

  @override
  Future<void> marcarPerguntado() => _prefs.setBool(chave, true);
}

/// Em memória: testes, e a app antes de `main.dart` ligar o local.
class RepositorioLembretesMemoria implements RepositorioLembretes {
  RepositorioLembretesMemoria({this.perguntado = false});

  @override
  bool perguntado;

  @override
  Future<void> marcarPerguntado() async => perguntado = true;
}

final repositorioLembretesProvider = Provider<RepositorioLembretes>(
  (_) => RepositorioLembretesMemoria(),
);

/// Um erro do canal não pode parar a lição: fica no registo e segue.
Future<T?> semFalhar<T>(Future<T> Function() accao) async {
  try {
    return await accao();
  } on Object catch (erro) {
    debugPrint('Lembrete: $erro');
    return null;
  }
}

/// Se a app pode mostrar notificações agora (Definições). Sem resposta do
/// Android (canal em falta), conta como sim: vale o que está no perfil.
final permissaoNotificacoesProvider = FutureProvider.autoDispose<bool>(
  (ref) async =>
      await semFalhar(ref.read(servicoLembretesProvider).temPermissao) ?? true,
  retry: (_, _) => null,
);
