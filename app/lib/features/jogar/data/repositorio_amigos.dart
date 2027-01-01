import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/espera_dados.dart';
import '../../../core/relogio.dart';
import '../domain/amigo.dart';
import '../domain/bloqueada.dart';
import '../domain/desafio.dart';
import '../domain/entre_nos.dart';
import '../domain/jogador.dart';

/// Os amigos, os desafios e o que se faz a uma pessoa (tirar, bloquear,
/// denunciar). Sem servidor por agora: [RepositorioAmigosFalso].
///
/// Só há duas formas de fazer amigos, e nenhuma tem pedidos por aprovar:
/// abrir o link de «Convidar» e jogar na mesma sala. Quem se cruzou numa
/// batalha rápida não fica.
abstract interface class RepositorioAmigos {
  /// Os amigos, com a última batalha de cada um.
  Future<List<Amigo>> amigos();

  /// Manda o desafio com a [frase] (uma das frases prontas). O servidor
  /// manda a notificação. Se o amigo não estiver ligado, o desafio espera
  /// [RegrasDesafio.espera] e quem mandou joga já as 10 perguntas.
  Future<Desafio> desafiar(Amigo amigo, String frase);

  /// Os desafios por responder, o mais antigo primeiro.
  Future<List<Desafio>> recebidos();

  /// «Agora não»: recusa sem avisar o outro.
  Future<void> recusar(String desafio);

  /// «Entre vocês»: as batalhas entre ti e a [pessoa]
  /// (`GET /amigos/{uid}/entre-nos`).
  Future<EntreNos> entreNos(String pessoa);

  /// «Tirar dos amigos»: vale para os dois lados e impede novos desafios.
  Future<void> tirar(String pessoa);

  /// «Bloquear»: essa pessoa deixa de te encontrar, desafiar e entrar nas
  /// tuas salas. [desde] só para «Anular» um desbloqueio: volta a data de
  /// antes.
  Future<void> bloquear(Jogador pessoa, {DateTime? desde});

  /// As pessoas bloqueadas (Privacidade e termos), a última primeiro.
  Future<List<Bloqueada>> bloqueadas();

  /// «Desbloquear»: volta a poder encontrar-te. Não volta aos amigos.
  Future<void> desbloquear(String pessoa);

  /// «Denunciar nome ou fotografia»: o caso vai para o painel do admin.
  Future<void> denunciar(String pessoa);
}

/// Sem servidor: quatro amigos de exemplo e nenhum ligado.
class RepositorioAmigosFalso implements RepositorioAmigos {
  RepositorioAmigosFalso({
    List<Amigo>? amigos,
    List<Desafio> recebidos = const [],
    List<Bloqueada> bloqueadas = const [],
    this.entreNosExemplo = const {},
    DateTime Function()? relogio,
  }) : _amigos = [...(amigos ?? exemplo)],
       _recebidos = [...recebidos],
       _bloqueadas = [...bloqueadas],
       _relogio = relogio ?? DateTime.now;

  final List<Amigo> _amigos;
  final List<Desafio> _recebidos;
  final DateTime Function() _relogio;

  /// O que se mandou e fez (para os testes).
  final enviados = <({String amigo, String frase})>[];
  final recusados = <String>[];
  final List<Bloqueada> _bloqueadas;

  /// «Entre vocês» já conhecido, por pessoa (para os testes).
  final Map<String, EntreNos> entreNosExemplo;
  final denunciados = <String>[];

  var _contador = 0;

  static const exemplo = [
    Amigo(
      jogador: Jogador(id: 'ad', nome: 'Adélia', iniciais: 'AD'),
      ultima: (tu: 6, ele: 4),
    ),
    Amigo(
      jogador: Jogador(id: 'ne', nome: 'Nelson', iniciais: 'NE'),
      ultima: (tu: 4, ele: 5),
    ),
    Amigo(
      jogador: Jogador(id: 'ce', nome: 'Célia', iniciais: 'CE'),
      ultima: (tu: 3, ele: 3),
    ),
    Amigo(
      jogador: Jogador(id: 'iv', nome: 'Ivan', iniciais: 'IV'),
    ),
  ];

  @override
  Future<List<Amigo>> amigos() async => List.unmodifiable(_amigos);

  @override
  Future<Desafio> desafiar(Amigo amigo, String frase) async {
    enviados.add((amigo: amigo.jogador.id, frase: frase));
    // Sem servidor, ninguém está ligado: o desafio fica à espera.
    return Desafio(
      id: 'desafio-${++_contador}',
      amigo: amigo.jogador,
      frase: frase,
      prazo: _relogio().add(RegrasDesafio.espera),
    );
  }

  @override
  Future<List<Desafio>> recebidos() async => List.unmodifiable(_recebidos);

  @override
  Future<EntreNos> entreNos(String pessoa) async {
    if (entreNosExemplo[pessoa] case final entre?) return entre;
    // Sem servidor: só a última batalha que se sabe (a dos amigos).
    final ultima = _amigos
        .where((a) => a.jogador.id == pessoa)
        .firstOrNull
        ?.ultima;
    if (ultima == null) return EntreNos.nenhum;
    return EntreNos(
      ganhasEle: ultima.ele > ultima.tu ? 1 : 0,
      ganhasTu: ultima.tu > ultima.ele ? 1 : 0,
      empates: ultima.tu == ultima.ele ? 1 : 0,
      ultima: (
        quando: _relogio().subtract(const Duration(days: 1)),
        ele: ultima.ele,
        tu: ultima.tu,
      ),
    );
  }

  @override
  Future<void> recusar(String desafio) async {
    recusados.add(desafio);
    _recebidos.removeWhere((d) => d.id == desafio);
  }

  @override
  Future<void> tirar(String pessoa) async =>
      _amigos.removeWhere((a) => a.jogador.id == pessoa);

  /// Os ids das pessoas bloqueadas, pela ordem (para os testes).
  List<String> get bloqueados => [for (final b in _bloqueadas) b.pessoa.id];

  @override
  Future<void> bloquear(Jogador pessoa, {DateTime? desde}) async {
    _bloqueadas
      ..removeWhere((b) => b.pessoa == pessoa)
      ..add(Bloqueada(pessoa, desde: desde ?? _relogio()));
    _bloqueadas.sort((a, b) => a.desde.compareTo(b.desde));
    await tirar(pessoa.id);
    _recebidos.removeWhere((d) => d.amigo.id == pessoa.id);
  }

  @override
  Future<List<Bloqueada>> bloqueadas() async =>
      List.unmodifiable(_bloqueadas.reversed);

  @override
  Future<void> desbloquear(String pessoa) async =>
      _bloqueadas.removeWhere((b) => b.pessoa.id == pessoa);

  @override
  Future<void> denunciar(String pessoa) async => denunciados.add(pessoa);
}

final repositorioAmigosProvider = Provider<RepositorioAmigos>(
  (ref) => RepositorioAmigosFalso(relogio: ref.watch(relogioProvider)),
);

/// Os desafios por responder: o primeiro abre por cima de Jogar.
final desafiosRecebidosProvider = FutureProvider.autoDispose<List<Desafio>>(
  (ref) => comEspera(ref.watch(repositorioAmigosProvider).recebidos()),
  retry: (_, _) => null,
);

/// Os desafios recebidos que já se abriram por cima de Jogar: o × fecha
/// sem recusar, e o mesmo desafio não volta a abrir sozinho.
class ControladorDesafiosVistos extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void ver(String desafio) => state = {...state, desafio};
}

final desafiosVistosProvider =
    NotifierProvider<ControladorDesafiosVistos, Set<String>>(
      ControladorDesafiosVistos.new,
    );

/// As pessoas que denunciaste: a fotografia delas fica logo escondida
/// para ti.
class ControladorEscondidas extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void esconder(String pessoa) => state = {...state, pessoa};
}

final escondidasProvider = NotifierProvider<ControladorEscondidas, Set<String>>(
  ControladorEscondidas.new,
);

/// Os amigos, já com quem te ganhou primeiro.
final amigosProvider = FutureProvider.autoDispose<List<Amigo>>(
  (ref) async => Amigo.ordenar(
    await comEspera(ref.watch(repositorioAmigosProvider).amigos()),
  ),
  retry: (_, _) => null,
);

/// «Entre vocês» com uma pessoa (Desafio recebido). Se falhar, não aparece.
final entreNosProvider = FutureProvider.autoDispose.family<EntreNos, String>(
  (ref, pessoa) => ref.watch(repositorioAmigosProvider).entreNos(pessoa),
  retry: (_, _) => null,
);

/// As pessoas bloqueadas (Privacidade e termos).
final bloqueadasProvider = FutureProvider.autoDispose<List<Bloqueada>>(
  (ref) => comEspera(ref.watch(repositorioAmigosProvider).bloqueadas()),
  retry: (_, _) => null,
);

/// As frases prontas, lidas uma vez.
final frasesDesafioProvider = FutureProvider<FrasesDesafio>((ref) async {
  final texto = await rootBundle.loadString(
    'assets/data/jogar/frases_desafio.json',
  );
  return FrasesDesafio.fromJson(jsonDecode(texto) as Map<String, Object?>);
}, retry: (_, _) => null);
