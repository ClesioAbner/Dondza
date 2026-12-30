import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/relogio.dart';
import '../progresso/data/repositorio_mapa.dart';
import '../progresso/domain/mapa_mocambique.dart';
import 'data/repositorio_mundo.dart';
import 'domain/dicas.dart';
import 'domain/lugar.dart';
import 'domain/marcas.dart';
import 'domain/volta.dart';

/// A Volta ao mundo de quem está na sessão: lê os lugares, as zonas e o
/// progresso, e guarda cada pergunta acertada (as certas ficam, mesmo que
/// saia a meio) e cada carimbo ganho.
class ControladorVolta extends AsyncNotifier<VoltaAoMundo> {
  RepositorioMundo get _repositorio => ref.read(repositorioMundoProvider);

  @override
  Future<VoltaAoMundo> build() async {
    final repositorio = ref.watch(repositorioMundoProvider);
    final (lugares, zonas) = await (
      repositorio.lugares(),
      repositorio.zonas(),
    ).wait;
    final progresso = repositorio.progresso();
    return VoltaAoMundo(
      lugares: lugares,
      zonas: zonas,
      certas: progresso.certas,
      carimbos: progresso.carimbos,
    );
  }

  /// [pergunta] ficou certa. Devolve a zona, se com ela vier o carimbo
  /// (só uma vez por zona).
  Future<Zona?> acertar(PerguntaLugar pergunta) async {
    final volta = await future;
    final (volta: nova, :carimbo) = volta.comCerta(
      pergunta.id,
      ref.read(relogioProvider)(),
    );
    if (identical(nova, volta)) return null;
    state = AsyncData(nova);
    await _repositorio.guardarProgresso((
      certas: nova.certas,
      carimbos: nova.carimbos,
    ));
    return carimbo;
  }
}

final voltaProvider = AsyncNotifierProvider<ControladorVolta, VoltaAoMundo>(
  ControladorVolta.new,
  retry: (_, _) => null,
);

/// A capa (`0-capa`) aparece uma vez por sessão da app.
class ControladorCapa extends Notifier<bool> {
  @override
  bool build() => false;

  void vista() => state = true;
}

final capaVistaProvider = NotifierProvider<ControladorCapa, bool>(
  ControladorCapa.new,
);

/// Quanto tempo a capa fica antes de seguir sozinha: 3 s na primeira vez
/// (pedido do utilizador: não fica presa à espera de «Embarcar»), 900 ms
/// depois. `null` não segue sozinha (os goldens).
final tempoCapaProvider = Provider<Duration? Function(bool primeiraVez)>(
  (_) =>
      (primeiraVez) => primeiraVez
      ? const Duration(seconds: 3)
      : const Duration(milliseconds: 900),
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

/// O contorno de cada zona, pelo id: as de Moçambique juntam as províncias
/// dos seus lugares (do mapa); as do mundo são o continente. Cada caminho
/// está no seu próprio desenho: quem pinta ajusta-o pelos limites.
final contornosZonasProvider = FutureProvider<Map<String, Path>>((ref) async {
  final repositorio = ref.watch(repositorioMundoProvider);
  final (mapa, lugares, zonas, continentes) = await (
    ref.watch(mapaMocambiqueProvider.future),
    repositorio.lugares(),
    repositorio.zonas(),
    repositorio.continentes(),
  ).wait;
  final porId = {for (final lugar in lugares) lugar.id: lugar};
  return {
    for (final zona in zonas)
      zona.id: zona.emMocambique
          ? _juntar([
              for (final provincia in {
                for (final id in zona.lugares) ?porId[id]?.contorno,
              })
                ?mapa.provincias[provincia],
            ])
          : MapaMocambique.caminho(continentes[zona.id] ?? ''),
  };
}, retry: (_, _) => null);

Path _juntar(List<Path> caminhos) {
  final junto = Path();
  for (final caminho in caminhos) {
    junto.addPath(caminho, Offset.zero);
  }
  return junto;
}
