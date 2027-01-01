import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../bandeiras/data/banco_bandeiras.dart';
import '../../bandeiras/domain/bandeiras.dart';
import '../../disciplinas/data/repositorio_quiz.dart';
import '../../disciplinas/domain/fonte_ronda.dart';
import '../../disciplinas/domain/pergunta_quiz.dart';
import '../../jogar/domain/jogador.dart';
import '../domain/cultura.dart';
import '../domain/jogo_grupo.dart';
import '../domain/sala.dart';
import 'repositorio_bandeiras.dart';

/// As salas com amigos e os jogos a quatro (salas e Duelo de bandeiras).
///
/// Regras do fluxo: a pontuação e as respostas são do servidor, e o cliente
/// não recebe a resposta certa antes de responder. Sem servidor por agora:
/// [RepositorioSalasFalso] faz esse papel, com colegas simulados.
abstract interface class RepositorioSalas {
  /// Abre uma sala nova com [config]; tu és o anfitrião.
  Future<Sala> criar(ConfigSala config);

  /// Entra na sala de [codigo] (6 algarismos). Sem sala:
  /// [SalaNaoEncontrada]; sem lugar: [SalaCheia].
  Future<Sala> entrar(String codigo);

  /// A sala que a tua turma tem aberta agora; `null` se não há nenhuma.
  Future<SalaTurma?> salaDaTurma();

  /// A sala ao vivo: quem entra, quem sai e quando o jogo começa.
  Stream<Sala> acompanhar(String codigo);

  /// O anfitrião muda quantas carteiras tem a sala (um de
  /// [Sala.opcoesLugares], nunca menos do que as pessoas sentadas).
  Future<void> mudarLugares(String codigo, int lugares);

  /// O anfitrião muda o jogo («Mudar o jogo»).
  Future<void> mudarJogo(String codigo, ConfigSala config);

  /// O anfitrião começa o jogo.
  Future<void> comecar(String codigo);

  /// Sair da sala. Se saiu o anfitrião, a sala passa para quem chegou a
  /// seguir; sem ninguém, fecha.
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

  /// No Duelo de bandeiras, a pergunta de cultura do país da bandeira
  /// [pergunta], que tens de ter acertado; `null` se o país não a tem.
  Future<PerguntaQuiz?> cultura(String jogo, String pergunta);

  /// Manda a resposta da pergunta de cultura. Vale só o carimbo: os pontos
  /// do jogo não mudam.
  Future<RespostaBandeira> responderCultura(
    String jogo,
    String pergunta,
    int escolhida,
  );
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
    RepositorioBandeiras? bandeiras,
    BancoBandeiras? bancoBandeiras,
  }) : _sorte = sorte ?? Random(),
       _bandeiras = bandeiras ?? RepositorioBandeirasLocal(sorte: sorte),
       _bancoBandeiras = bancoBandeiras ?? BancoBandeirasLocal() {
    // Por omissão, a sala do PNG do Codigo_Sala: a Adélia à espera, com o
    // Mário.
    for (final sala in abertas ?? [exemplo]) {
      _salas[sala.codigo] = _SalaViva(sala);
    }
  }

  final RepositorioQuiz _quiz;
  final BancoBandeiras _bancoBandeiras;

  /// A certa de cada bandeira da sala em jogo (do lado do «servidor»).
  final _chaveBandeiras = <String, int>{};
  final RepositorioBandeiras _bandeiras;
  final Random _sorte;
  final Duration chegada;
  final double acerto;

  /// O código da próxima sala criada (para os testes); por omissão, ao
  /// acaso.
  final String Function()? _novoCodigo;

  /// Os colegas de exemplo das salas (os da batalha são outros).
  static const adversarios = [
    Jogador(
      id: 'ad',
      nome: 'Adélia',
      iniciais: 'AD',
      nivel: 'Iniciante',
      vitorias: 9,
    ),
    Jogador(
      id: 'mk',
      nome: 'Mário',
      iniciais: 'MK',
      nivel: 'Iniciante',
      vitorias: 14,
    ),
    Jogador(
      id: 'ne',
      nome: 'Neusa',
      iniciais: 'NE',
      nivel: 'Médio',
      vitorias: 21,
    ),
  ];

  /// Os colegas que entram nas salas que crias, por esta ordem (os nomes
  /// das imagens).
  static const colegas = [
    Jogador(id: 'ne', nome: 'Nelson', iniciais: 'NE'),
    Jogador(id: 'me', nome: 'Mércia', iniciais: 'ME'),
    Jogador(id: 'ce', nome: 'Célia', iniciais: 'CE'),
    Jogador(id: 'ad', nome: 'Adélia', iniciais: 'AD'),
    Jogador(id: 'iv', nome: 'Ivan', iniciais: 'IV'),
    Jogador(id: 'zi', nome: 'Zito', iniciais: 'ZI'),
  ];

  /// Quantos colegas entram numa sala nova: «3 de 4», como na imagem.
  static const quantosEntram = 2;

  /// Uma sala aberta por outra pessoa, para entrar com o código.
  static final exemplo = Sala(
    codigo: '482915',
    config: const ConfigSala(),
    anfitriao: adversarios[0],
    jogadores: [adversarios[0], adversarios[1]],
  );

  final _salas = <String, _SalaViva>{};

  /// A sala aberta da turma (nos testes); por omissão, nenhuma.
  SalaTurma? turmaAJogar;

  @override
  Future<SalaTurma?> salaDaTurma() async => turmaAJogar;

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
      // Um código fixo (testes) que já está aberto daria voltas para sempre.
      if (_novoCodigo != null && _salas.containsKey(codigo)) {
        throw StateError('O código $codigo já está aberto.');
      }
    } while (_salas.containsKey(codigo));
    final viva = _SalaViva(
      Sala(
        codigo: codigo,
        config: config,
        anfitriao: Jogador.tu,
        jogadores: const [Jogador.tu],
      ),
    );
    // Dois colegas aceitam o convite e sentam-se, um de cada vez.
    for (final colega in colegas.take(quantosEntram)) {
      if (bloqueados.contains(colega.id)) continue;
      viva.aSeguir.add((sala) => sala.comJogador(colega));
    }
    _salas[codigo] = viva;
    return viva.sala;
  }

  @override
  Future<Sala> entrar(String codigo) async {
    final viva = _viva(codigo.replaceAll(RegExp(r'\D'), ''));
    if (!viva.sala.jogadores.contains(Jogador.tu)) {
      if (viva.sala.cheia) throw SalaCheia(codigo);
      viva.mudar(viva.sala.comJogador(Jogador.tu));
      // Quem criou a sala começa pouco depois de entrares.
      viva.aSeguir.add((sala) => sala.copyWith(comecou: true));
    }
    return viva.sala;
  }

  @override
  Stream<Sala> acompanhar(String codigo) => _viva(codigo).acompanhar(chegada);

  @override
  Future<void> mudarLugares(String codigo, int lugares) async {
    final viva = _doAnfitriao(codigo);
    if (!Sala.opcoesLugares.contains(lugares) || !viva.sala.cabe(lugares)) {
      throw ArgumentError.value(lugares, 'lugares');
    }
    viva.mudar(viva.sala.copyWith(lugares: lugares));
  }

  @override
  Future<void> mudarJogo(String codigo, ConfigSala config) async {
    final viva = _doAnfitriao(codigo);
    viva.mudar(viva.sala.copyWith(config: config));
  }

  /// Só o anfitrião muda a sala: o servidor recusa os outros.
  _SalaViva _doAnfitriao(String codigo) {
    final viva = _viva(codigo);
    if (!viva.sala.souAnfitriao) {
      throw StateError('Só quem manda na sala a pode mudar.');
    }
    return viva;
  }

  @override
  Future<void> comecar(String codigo) async {
    final viva = _viva(codigo);
    viva.mudar(viva.sala.copyWith(comecou: true));
  }

  @override
  Future<void> sair(String codigo) async {
    final viva = _salas[codigo];
    if (viva == null) return;
    sairJogador(codigo, Jogador.tu.id);
  }

  /// [jogador] sai da sala (também simula um colega a sair, nos testes).
  void sairJogador(String codigo, String jogador) {
    final viva = _salas[codigo];
    if (viva == null) return;
    final fica = viva.sala.semJogador(jogador);
    if (fica == null) {
      _salas.remove(codigo)?.fechar();
    } else {
      viva.mudar(fica);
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
    final fica = viva.sala.semJogador(jogador);
    if (fica != null) viva.mudar(fica);
  }

  @override
  Future<JogoNovo> perguntas(OrigemJogo origem) async {
    final (jogadores, perguntas) = switch (origem) {
      JogoDaSala(:final codigo, :final config) => (
        _jogadoresDaSala(codigo),
        config.bandeiras
            ? await _rondaBandeiras(config.perguntas)
            : await _quiz.novaRonda(
                config.misturadas
                    ? FonteMistura(config.perguntas)
                    : FonteTreino(
                        disciplina: config.disciplina,
                        quantidade: config.perguntas,
                      ),
              ),
      ),
      DueloBandeiras() => (
        [Jogador.tu, ...adversarios],
        await _bandeiras.ronda(DueloBandeiras.rondas),
      ),
    };
    final id = 'grupo-${++_contador}';
    _jogo = _Jogo(
      id: id,
      // Só o Duelo de bandeiras (fase 2) tem a pergunta de cultura.
      bandeiras: origem is DueloBandeiras,
      outros: [
        for (final j in jogadores)
          if (!j.souEu) j.id,
      ],
      perguntas: [for (final p in perguntas) p.id],
    );
    return JogoNovo(id: id, jogadores: jogadores, perguntas: perguntas);
  }

  /// As bandeiras de uma sala (secção 6.1): os dois tipos de pergunta,
  /// misturados. O servidor usará o grupo mais baixo de quem joga; aqui,
  /// sem saber o dos outros, o primeiro.
  Future<List<PerguntaQuiz>> _rondaBandeiras(int quantidade) async {
    final paises = await _bancoBandeiras.paises();
    final perguntas = perguntasDasBandeiras(
      escolherBandeiras(
        paises,
        const ConhecidasBandeiras(),
        _sorte,
        grupo: 1,
      ).take(quantidade).toList(),
      paises,
      _sorte,
    );
    _chaveBandeiras
      ..clear()
      ..addAll({for (final p in perguntas) p.pergunta.id: p.certa});
    return [for (final p in perguntas) p.pergunta];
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
    final certaBandeira = _chaveBandeiras[pergunta];
    final correcao = certaBandeira != null
        ? RespostaBandeira(indiceCerto: certaBandeira)
        : atual.bandeiras
        ? await _bandeiras.verificar(pergunta, escolhida)
        : RespostaBandeira(
            indiceCerto: (await _quiz.verificar(
              pergunta,
              escolhida ?? 0,
            )).indiceCerto,
          );
    if (escolhida == correcao.indiceCerto) atual.certas.add(pergunta);
    // O Duelo de bandeiras fica aberto: depois da última bandeira ainda
    // pode vir a pergunta de cultura.
    if (!atual.bandeiras &&
        atual.respondidas.length == atual.perguntas.length) {
      _jogo = null;
    }
    return RespostaGrupo(
      escolhida: escolhida,
      indiceCerto: correcao.indiceCerto,
      curiosidade: correcao.curiosidade,
      outrosCertos: {
        for (final outro in atual.outros)
          if (_sorte.nextDouble() < acerto) outro,
      },
    );
  }

  @override
  Future<PerguntaQuiz?> cultura(String jogo, String pergunta) async {
    final atual = _jogo;
    if (atual == null || atual.id != jogo || !atual.certas.contains(pergunta)) {
      throw StateError('A bandeira $pergunta não foi acertada neste jogo.');
    }
    final cultura = await _bandeiras.cultura(pergunta);
    if (cultura != null) atual.culturas.add(cultura.id);
    return cultura;
  }

  @override
  Future<RespostaBandeira> responderCultura(
    String jogo,
    String pergunta,
    int escolhida,
  ) async {
    final atual = _jogo;
    if (atual == null ||
        atual.id != jogo ||
        !atual.culturas.contains(pergunta) ||
        !atual.respondidas.add(pergunta)) {
      throw StateError('A pergunta $pergunta não está em jogo.');
    }
    return _bandeiras.verificar(pergunta, escolhida);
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

  /// Quantos estão a ver a sala agora.
  var _aVer = 0;

  void mudar(Sala nova) {
    sala = nova;
    _mudancas.add(nova);
  }

  /// O estado actual e as mudanças. As simuladas só correm com alguém a ver,
  /// e param logo que o último deixa de ver (no próprio `cancel`, sem esperar
  /// por mais nada).
  Stream<Sala> acompanhar(Duration chegada) {
    StreamSubscription<Sala>? escuta;
    late final StreamController<Sala> saida;
    saida = StreamController<Sala>(
      onListen: () {
        _aVer++;
        _relogio ??= Timer.periodic(chegada, (_) => _proxima());
        saida.add(sala);
        escuta = _mudancas.stream.listen(saida.add, onDone: saida.close);
      },
      onCancel: () {
        if (--_aVer == 0) _pararRelogio();
        return escuta?.cancel();
      },
    );
    return saida.stream;
  }

  /// A mudança simulada seguinte; sem mais nenhuma, o relógio pára.
  void _proxima() {
    if (aSeguir.isEmpty) return _pararRelogio();
    mudar(aSeguir.removeAt(0)(sala));
  }

  void _pararRelogio() {
    _relogio?.cancel();
    _relogio = null;
  }

  void fechar() {
    _relogio?.cancel();
    unawaited(_mudancas.close());
  }
}

/// O jogo em curso, do lado do «servidor».
class _Jogo {
  _Jogo({
    required this.id,
    required this.bandeiras,
    required this.outros,
    required this.perguntas,
  });

  final String id;

  /// O Duelo de bandeiras: as perguntas são do [RepositorioBandeiras].
  final bool bandeiras;
  final List<String> outros;
  final List<String> perguntas;
  final respondidas = <String>{};

  /// As que acertaste: só essas dão a pergunta de cultura.
  final certas = <String>{};

  /// As perguntas de cultura dadas.
  final culturas = <String>{};
}

final repositorioSalasProvider = Provider<RepositorioSalas>(
  (ref) => RepositorioSalasFalso(quiz: ref.watch(repositorioQuizProvider)),
);

/// «A tua turma está a jogar»: a sala aberta da turma, se houver. Se
/// falhar, não aparece.
final salaDaTurmaProvider = FutureProvider.autoDispose<SalaTurma?>(
  (ref) => ref.watch(repositorioSalasProvider).salaDaTurma(),
  retry: (_, _) => null,
);

/// A sala de espera de [codigo], ao vivo.
final salaProvider = StreamProvider.autoDispose.family<Sala, String>(
  (ref, codigo) => ref.watch(repositorioSalasProvider).acompanhar(codigo),
  retry: (_, _) => null,
);
