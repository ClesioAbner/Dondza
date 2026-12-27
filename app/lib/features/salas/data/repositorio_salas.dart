import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../disciplinas/data/repositorio_quiz.dart';
import '../../disciplinas/domain/fonte_ronda.dart';
import '../../jogar/data/repositorio_duelos.dart';
import '../../jogar/domain/jogador.dart';
import '../domain/jogo_grupo.dart';
import '../domain/sala.dart';

/// As salas com amigos e os jogos a quatro (salas e Duelo de bandeiras).
///
/// Regras do fluxo: a pontuação e as respostas são do servidor, e o cliente
/// não recebe a resposta certa antes de responder. Sem servidor por agora:
/// [RepositorioSalasFalso] faz esse papel, com colegas simulados.
abstract interface class RepositorioSalas {
  /// Abre uma sala nova com [config]; tu és o anfitrião.
  Future<Sala> criar(ConfigSala config);

  /// Entra na sala de [codigo] (6 algarismos). Sem sala:
  /// [SalaNaoEncontrada].
  Future<Sala> entrar(String codigo);

  /// A sala ao vivo: quem entra, quem sai e quando o jogo começa.
  Stream<Sala> acompanhar(String codigo);

  /// O anfitrião começa o jogo.
  Future<void> comecar(String codigo);

  /// Sair da sala (o anfitrião fecha-a).
  Future<void> sair(String codigo);

  /// Reportar o nome ou o comportamento de [jogador].
  Future<void> reportar(String codigo, String jogador);

  /// Tira [jogador] da sala; não voltam a jogar juntos.
  Future<void> bloquear(String codigo, String jogador);

  /// As perguntas do jogo de [origem], sem a resposta certa.
  Future<JogoNovo> perguntas(OrigemJogo origem);

  /// Manda a resposta da pergunta [pergunta]; [escolhida] é `null` se o
  /// tempo acabou. Devolve a correcção e quem mais acertou.
  Future<RespostaGrupo> responder(String jogo, String pergunta, int? escolhida);
}

/// Sem servidor: as perguntas vêm do banco do quiz; os colegas entram na
/// sala de [chegada] em [chegada] e acertam cada pergunta com a
/// probabilidade [acerto].
class RepositorioSalasFalso implements RepositorioSalas {
  RepositorioSalasFalso({
    required this._quiz,
    Random? sorte,
    this.chegada = const Duration(milliseconds: 1500),
    this.acerto = 0.6,
    List<Sala>? abertas,
    this._novoCodigo,
  }) : _sorte = sorte ?? Random() {
    // Por omissão, a sala do PNG do Codigo_Sala: a Adélia à espera, com o
    // Mário.
    for (final sala in abertas ?? [exemplo]) {
      _salas[sala.codigo] = _SalaViva(sala);
    }
  }

  final RepositorioQuiz _quiz;
  final Random _sorte;
  final Duration chegada;
  final double acerto;

  /// O código da próxima sala criada (para os testes); por omissão, ao
  /// acaso.
  final String Function()? _novoCodigo;

  static const _colegas = RepositorioDuelosFalso.adversarios;

  /// Uma sala aberta por outra pessoa, para entrar com o código.
  static final exemplo = Sala(
    codigo: '482915',
    config: const ConfigSala(),
    anfitriao: _colegas[0],
    jogadores: [_colegas[0], _colegas[1]],
  );

  final _salas = <String, _SalaViva>{};

  /// O que se reportou e quem se bloqueou (para os testes).
  final reportados = <String>[];
  final bloqueados = <String>{};

  var _contador = 0;
  _Jogo? _jogo;

  _SalaViva _viva(String codigo) =>
      _salas[codigo] ?? (throw SalaNaoEncontrada(codigo));

  @override
  Future<Sala> criar(ConfigSala config) async {
    String codigo;
    do {
      codigo = _novoCodigo?.call() ?? '${100000 + _sorte.nextInt(900000)}';
    } while (_salas.containsKey(codigo));
    final viva = _SalaViva(
      Sala(
        codigo: codigo,
        config: config,
        anfitriao: Jogador.tu,
        jogadores: const [Jogador.tu],
      ),
    );
    // Dois colegas aceitam o convite: «3 de 4 jogadores», como no PNG.
    for (final colega in _colegas.take(2)) {
      if (bloqueados.contains(colega.id)) continue;
      viva.aSeguir.add(
        (sala) => sala.copyWith(jogadores: [...sala.jogadores, colega]),
      );
    }
    _salas[codigo] = viva;
    return viva.sala;
  }

  @override
  Future<Sala> entrar(String codigo) async {
    final viva = _viva(codigo.replaceAll(RegExp(r'\D'), ''));
    if (!viva.sala.jogadores.contains(Jogador.tu)) {
      if (viva.sala.cheia) throw SalaNaoEncontrada(codigo);
      viva.mudar(
        viva.sala.copyWith(jogadores: [...viva.sala.jogadores, Jogador.tu]),
      );
      // Quem criou a sala começa pouco depois de entrares.
      viva.aSeguir.add((sala) => sala.copyWith(comecou: true));
    }
    return viva.sala;
  }

  @override
  Stream<Sala> acompanhar(String codigo) => _viva(codigo).acompanhar(chegada);

  @override
  Future<void> comecar(String codigo) async {
    final viva = _viva(codigo);
    viva.mudar(viva.sala.copyWith(comecou: true));
  }

  @override
  Future<void> sair(String codigo) async {
    final viva = _salas[codigo];
    if (viva == null) return;
    if (viva.sala.souAnfitriao) {
      _salas.remove(codigo)?.fechar();
    } else {
      viva.mudar(
        viva.sala.copyWith(
          jogadores: [
            for (final j in viva.sala.jogadores)
              if (!j.souEu) j,
          ],
        ),
      );
    }
  }

  @override
  Future<void> reportar(String codigo, String jogador) async {
    _viva(codigo);
    reportados.add(jogador);
  }

  @override
  Future<void> bloquear(String codigo, String jogador) async {
    final viva = _viva(codigo);
    bloqueados.add(jogador);
    viva.mudar(
      viva.sala.copyWith(
        jogadores: [
          for (final j in viva.sala.jogadores)
            if (j.id != jogador) j,
        ],
      ),
    );
  }

  @override
  Future<JogoNovo> perguntas(OrigemJogo origem) async {
    final (jogadores, perguntas) = switch (origem) {
      JogoDaSala(:final codigo, :final config) => (
        _jogadoresDaSala(codigo),
        await _quiz.novaRonda(
          FonteTreino(
            disciplina: config.disciplina,
            quantidade: config.perguntas,
          ),
        ),
      ),
      DueloBandeiras() => (
        [Jogador.tu, ..._colegas],
        (await _quiz.novaRonda(const FonteGeo(ModoGeo.escolhe)))
            .take(DueloBandeiras.rondas)
            .toList(),
      ),
    };
    final id = 'grupo-${++_contador}';
    _jogo = _Jogo(
      id: id,
      outros: [
        for (final j in jogadores)
          if (!j.souEu) j.id,
      ],
      perguntas: [for (final p in perguntas) p.id],
    );
    return JogoNovo(id: id, jogadores: jogadores, perguntas: perguntas);
  }

  /// Tu primeiro, e a sala volta a esperar (para «Jogar de novo»).
  List<Jogador> _jogadoresDaSala(String codigo) {
    final viva = _viva(codigo);
    viva.mudar(viva.sala.copyWith(comecou: false));
    return [
      Jogador.tu,
      for (final j in viva.sala.jogadores)
        if (!j.souEu) j,
    ];
  }

  @override
  Future<RespostaGrupo> responder(
    String jogo,
    String pergunta,
    int? escolhida,
  ) async {
    final atual = _jogo;
    if (atual == null ||
        atual.id != jogo ||
        !atual.perguntas.contains(pergunta) ||
        !atual.respondidas.add(pergunta)) {
      throw StateError('A pergunta $pergunta não está em jogo.');
    }
    // A chave fica no banco: pede-se a correcção como o servidor faria.
    final correcao = await _quiz.verificar(pergunta, escolhida ?? 0);
    if (atual.respondidas.length == atual.perguntas.length) _jogo = null;
    return RespostaGrupo(
      escolhida: escolhida,
      indiceCerto: correcao.indiceCerto,
      outrosCertos: {
        for (final outro in atual.outros)
          if (_sorte.nextDouble() < acerto) outro,
      },
    );
  }
}

/// Uma sala aberta, do lado do «servidor»: o estado e o que vai acontecer
/// enquanto alguém a acompanha.
class _SalaViva {
  _SalaViva(this.sala);

  Sala sala;

  /// As mudanças simuladas, uma de cada vez (alguém entra, o jogo começa).
  final aSeguir = <Sala Function(Sala)>[];

  final _mudancas = StreamController<Sala>.broadcast();
  Timer? _relogio;

  void mudar(Sala nova) {
    sala = nova;
    _mudancas.add(nova);
  }

  /// O estado actual e as mudanças. As simuladas só correm com alguém a ver,
  /// e param quando deixa de ver.
  Stream<Sala> acompanhar(Duration chegada) async* {
    _relogio ??= Timer.periodic(chegada, (_) {
      if (aSeguir.isEmpty) {
        _relogio?.cancel();
        _relogio = null;
        return;
      }
      mudar(aSeguir.removeAt(0)(sala));
    });
    try {
      yield sala;
      yield* _mudancas.stream;
    } finally {
      if (!_mudancas.hasListener) {
        _relogio?.cancel();
        _relogio = null;
      }
    }
  }

  void fechar() {
    _relogio?.cancel();
    unawaited(_mudancas.close());
  }
}

/// O jogo em curso, do lado do «servidor».
class _Jogo {
  _Jogo({required this.id, required this.outros, required this.perguntas});

  final String id;
  final List<String> outros;
  final List<String> perguntas;
  final respondidas = <String>{};
}

final repositorioSalasProvider = Provider<RepositorioSalas>(
  (ref) => RepositorioSalasFalso(quiz: ref.watch(repositorioQuizProvider)),
);

/// A sala de espera de [codigo], ao vivo.
final salaProvider = StreamProvider.autoDispose.family<Sala, String>(
  (ref, codigo) => ref.watch(repositorioSalasProvider).acompanhar(codigo),
  retry: (_, _) => null,
);
