import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/conta/controlador_conta.dart';
import '../../core/relogio.dart';
import '../../core/versao_app.dart';
import 'data/repositorio_estado.dart';
import 'domain/estado_servico.dart';

/// O `estado.json`: lê-se ao abrir a app e ao voltar a ela, no máximo uma
/// vez por hora, sem atrasar o arranque. Entre leituras vale a última
/// guardada; se falhar, segue como se nada fosse.
class ControladorEstado extends Notifier<EstadoServico> {
  /// Quanto tempo vale uma leitura.
  static const validade = Duration(hours: 1);

  @override
  EstadoServico build() {
    final guardada = ref.read(repositorioAvisosProvider).ultimaLeitura;
    return guardada == null
        ? EstadoServico.normal
        : EstadoServico.fromJson(guardada.json);
  }

  /// Lê outra vez se a última leitura já tem mais de [validade] (ou
  /// sempre, com [forcar]: a manutenção pergunta de minuto a minuto).
  Future<void> actualizar({bool forcar = false}) async {
    final avisos = ref.read(repositorioAvisosProvider);
    final agora = ref.read(relogioProvider)();
    final ultima = avisos.ultimaLeitura;
    if (!forcar &&
        ultima != null &&
        agora.difference(ultima.em) < validade &&
        !agora.isBefore(ultima.em)) {
      return;
    }
    try {
      final json = await ref.read(repositorioEstadoProvider).ler();
      await avisos.guardarLeitura(agora, json);
      if (ref.mounted) state = EstadoServico.fromJson(json);
    } on Object catch (erro) {
      debugPrint('estado.json por ler: $erro');
    }
  }
}

final estadoServicoProvider =
    NotifierProvider<ControladorEstado, EstadoServico>(ControladorEstado.new);

/// O aviso de versão nova: compara o número instalado com o `estado.json`
/// e o «Mais tarde» guardado.
final situacaoVersaoProvider = Provider<SituacaoVersao>((ref) {
  final instalada = ref.watch(numeroVersaoProvider).value;
  if (instalada == null) return SituacaoVersao.emDia;
  return ref
      .watch(estadoServicoProvider)
      .versao(
        instalada,
        agora: ref.watch(relogioProvider)(),
        caladaAte: ref.watch(versaoCaladaProvider),
      );
});

/// Até quando a versão nova está calada («Mais tarde»).
class ControladorVersaoCalada extends Notifier<DateTime?> {
  /// «Mais tarde» cala o aviso durante 7 dias.
  static const pausa = Duration(days: 7);

  @override
  DateTime? build() => ref.read(repositorioAvisosProvider).versaoCaladaAte;

  Future<void> calar() async {
    final ate = ref.read(relogioProvider)().add(pausa);
    state = ate;
    await ref.read(repositorioAvisosProvider).calarVersao(ate);
  }
}

final versaoCaladaProvider =
    NotifierProvider<ControladorVersaoCalada, DateTime?>(
      ControladorVersaoCalada.new,
    );

/// A manutenção: o servidor respondeu `503 manutencao`. Quem fala com o
/// servidor chama [entrar]; a página pergunta de minuto a minuto (e ao
/// voltar à app) se já voltou, e fecha-se sozinha.
class ControladorManutencao extends Notifier<bool> {
  @override
  bool build() => false;

  void entrar() => state = true;

  /// Volta a perguntar ao servidor; se respondeu, acaba a manutenção.
  Future<bool> verificar() async {
    unawaited(
      ref.read(estadoServicoProvider.notifier).actualizar(forcar: true),
    );
    final aberto = await ref.read(servicoAbertoProvider)();
    if (aberto && ref.mounted) state = false;
    return aberto;
  }
}

final manutencaoProvider = NotifierProvider<ControladorManutencao, bool>(
  ControladorManutencao.new,
);

/// Pergunta ao servidor se já saiu da manutenção. Até haver servidor,
/// responde sempre que sim.
final servicoAbertoProvider = Provider<Future<bool> Function()>(
  (_) =>
      () async => true,
);

/// Liga os avisos à app: lê o estado ao abrir e ao voltar, abre a
/// manutenção e a versão nova quando é caso disso (sem tapar um quiz a
/// meio), e sai do tópico «voltamos» ao abrir.
class SincroniaAvisos {
  SincroniaAvisos(this._ref, {required this.abrir, required this.ondeEsta});

  final WidgetRef _ref;

  /// Abre um ecrã por cima (`push`).
  final void Function(String rota) abrir;

  /// O caminho do ecrã que se vê.
  final String Function() ondeEsta;

  final _escutas = <ProviderSubscription<Object?>>[];
  AppLifecycleListener? _ciclo;

  /// A versão nova aparece uma vez por sessão (a obrigatória, sempre).
  var _versaoMostrada = false;

  void iniciar() {
    unawaited(_aoAbrir());
    _ciclo = AppLifecycleListener(onResume: _aoAbrir);
    _escutas
      ..add(
        _ref.listenManual<bool>(manutencaoProvider, (_, emManutencao) {
          if (emManutencao) _mostrar(Rotas.manutencao);
        }),
      )
      ..add(
        _ref.listenManual<SituacaoVersao>(situacaoVersaoProvider, (
          _,
          situacao,
        ) {
          if (situacao == SituacaoVersao.emDia) return;
          if (_versaoMostrada && situacao == SituacaoVersao.nova) return;
          _versaoMostrada = true;
          _mostrar(Rotas.versaoNova);
        }, fireImmediately: true),
      );
  }

  Future<void> _aoAbrir() async {
    final avisos = _ref.read(repositorioAvisosProvider);
    if (avisos.esperaRegresso) {
      await avisos.marcarEspera(false);
      await _ref.read(topicoVoltamosProvider).sair();
    }
    await _ref.read(estadoServicoProvider.notifier).actualizar();
  }

  void _mostrar(String rota) {
    final onde = ondeEsta();
    if (!_ref.read(contaProvider).entrou) return;
    if (onde == rota || Rotas.aMeioDeUmQuiz(onde)) return;
    abrir(rota);
  }

  void dispose() {
    for (final escuta in _escutas) {
      escuta.close();
    }
    _ciclo?.dispose();
  }
}
