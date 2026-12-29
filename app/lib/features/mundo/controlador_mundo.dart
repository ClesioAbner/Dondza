import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/relogio.dart';
import 'data/repositorio_mundo.dart';
import 'domain/dicas.dart';
import 'domain/lugar.dart';
import 'domain/marcas.dart';
import 'domain/passaporte.dart';
import 'domain/volta.dart';

/// A Volta ao mundo de quem está na sessão: lê os lugares e o progresso, e
/// guarda cada lugar feito e cada carimbo ganho.
class ControladorVolta extends AsyncNotifier<VoltaAoMundo> {
  RepositorioMundo get _repositorio => ref.read(repositorioMundoProvider);

  @override
  Future<VoltaAoMundo> build() async {
    final repositorio = ref.watch(repositorioMundoProvider);
    final lugares = await repositorio.lugares();
    final progresso = repositorio.progresso();
    return VoltaAoMundo(
      lugares: lugares,
      feitos: progresso.feitos,
      carimbos: progresso.carimbos,
    );
  }

  /// O fim das perguntas de [lugar]: com 3 certas ou mais, fica feito e
  /// ganha o carimbo. Devolve a volta como ficou.
  Future<VoltaAoMundo?> registar(Lugar lugar, int certas) async {
    final volta = await future;
    return _guardar(volta.comResultado(lugar, certas));
  }

  /// Um carimbo ganho noutro sítio (o país do Duelo de bandeiras).
  Future<void> carimbar(String carimbo) async {
    final volta = await future;
    if (volta.temCarimbo(carimbo)) return;
    await _guardar(volta.comCarimbo(carimbo));
  }

  Future<VoltaAoMundo> _guardar(VoltaAoMundo nova) async {
    state = AsyncData(nova);
    await _repositorio.guardarProgresso(
      feitos: nova.feitos,
      carimbos: nova.carimbos,
    );
    return nova;
  }
}

final voltaProvider = AsyncNotifierProvider<ControladorVolta, VoltaAoMundo>(
  ControladorVolta.new,
  retry: (_, _) => null,
);

/// As 3 dicas do dia. O dia é o de Maputo, pelo relógio da app: à
/// meia-noite de Maputo voltam todas, mude-se ou não a hora do telemóvel.
class ControladorDicas extends Notifier<DicasDoDia> {
  RepositorioMundo get _repositorio => ref.read(repositorioMundoProvider);

  String get _hoje => DicasDoDia.diaEmMaputo(ref.read(relogioProvider)());

  @override
  DicasDoDia build() => ref.watch(repositorioMundoProvider).dicas().em(_hoje);

  /// As de hoje (se passou a meia-noite com o ecrã aberto, voltam todas).
  DicasDoDia get hoje {
    final atual = state.em(_hoje);
    if (!identical(atual, state)) state = atual;
    return atual;
  }

  /// Mostra a dica de [idPergunta]: a mesma outra vez não gasta; sem
  /// dicas, `null`.
  String? pedir(String idPergunta, String texto) {
    final dicas = hoje;
    if (dicas.daPergunta(idPergunta) case final ja?) return ja;
    if (!dicas.podePedir(idPergunta)) return null;
    final nova = dicas.comDica(idPergunta, texto);
    state = nova;
    _repositorio.guardarDicas(nova).ignore();
    return texto;
  }
}

final dicasProvider = NotifierProvider<ControladorDicas, DicasDoDia>(
  ControladorDicas.new,
);

/// As línguas e os marcos da história do mapa.
final linguasHistoriaProvider = FutureProvider<LinguasHistoria>(
  (ref) => ref.watch(repositorioMundoProvider).linguasHistoria(),
  retry: (_, _) => null,
);

/// Os créditos das fotografias (Privacidade e dados).
final creditosProvider = FutureProvider<List<CreditoFoto>>(
  (ref) => ref.watch(repositorioMundoProvider).creditos(),
  retry: (_, _) => null,
);

/// O passaporte: os carimbos da volta e os países das bandeiras da app.
final passaporteProvider = FutureProvider<Passaporte>((ref) async {
  final paises = await ref.watch(repositorioMundoProvider).paises();
  final volta = await ref.watch(voltaProvider.future);
  return Passaporte(carimbos: volta.carimbos, paises: paises);
}, retry: (_, _) => null);
