import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'domain/agenda_lembretes.dart';

/// Os lembretes (`2-lembretes`): pedir a licença do Android, marcar os
/// próximos avisos ([AgendaLembretes]) e abrir as definições. Usa alarmes
/// inexactos (sem a licença de alarme exacto); o telemóvel volta a marcá-los
/// depois de reiniciar e quando muda o fuso.
abstract interface class ServicoLembretes {
  /// Mostra o pedido do sistema (Notificacao). `true` se o aluno deixou.
  Future<bool> pedirPermissao();

  /// Se pode mostrar notificações agora, sem perguntar nada ao aluno.
  Future<bool> temPermissao();

  /// Troca os avisos marcados por [avisos] (vazio: apaga-os todos).
  Future<void> marcar(List<AvisoMarcado> avisos);

  /// As definições de notificações da DONDZA no Android.
  Future<void> abrirDefinicoes();

  /// `true` uma vez, se a app abriu por «Marrar agora» num aviso.
  Future<bool> abriuPorAviso();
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
  Future<void> marcar(List<AvisoMarcado> avisos) =>
      _canal.invokeMethod<void>('marcar', {
        'avisos': [for (final aviso in avisos) aviso.toJson()],
      });

  @override
  Future<void> abrirDefinicoes() =>
      _canal.invokeMethod<void>('abrirDefinicoes');

  @override
  Future<bool> abriuPorAviso() async =>
      await _canal.invokeMethod<String>('abertura') == 'passo';
}

/// Para os testes: responde o que se lhe disser e lembra-se do que fez.
class ServicoLembretesFalso implements ServicoLembretes {
  ServicoLembretesFalso({this.deixa = true, bool? permitido})
    : permitido = permitido ?? deixa;

  /// A resposta ao pedido do sistema.
  bool deixa;

  /// Se já pode mostrar notificações (muda com o pedido).
  bool permitido;

  /// Os avisos marcados agora.
  var avisos = const <AvisoMarcado>[];
  var definicoesAbertas = 0;

  @override
  Future<bool> pedirPermissao() async => permitido = deixa;

  @override
  Future<bool> temPermissao() async => permitido;

  @override
  Future<void> marcar(List<AvisoMarcado> avisos) async => this.avisos = avisos;

  @override
  Future<void> abrirDefinicoes() async => definicoesAbertas++;

  /// Se a próxima pergunta diz que a app abriu por «Marrar agora».
  bool porAviso = false;

  @override
  Future<bool> abriuPorAviso() async {
    final era = porAviso;
    porAviso = false;
    return era;
  }
}

final servicoLembretesProvider = Provider<ServicoLembretes>(
  (_) => const ServicoLembretesAndroid(),
);

/// Se já se perguntou pelo lembrete (`1-depois-do-primeiro-passo` aparece
/// uma vez).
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
