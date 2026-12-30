import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../design/design.dart';
import '../disciplinas/domain/pergunta_quiz.dart';
import '../disciplinas/domain/ronda.dart';
import '../jogar/domain/duelo.dart';
import 'data/banco_bandeiras.dart';
import 'data/repositorio_progresso_bandeiras.dart';
import 'domain/bandeiras.dart';

/// Com quem se joga às Bandeiras sem servidor.
enum ModoBandeiras {
  /// Sem relógio e sem adversário: tocar responde logo e a folha de baixo
  /// diz se está certa.
  sozinho('sozinho'),

  /// 15 segundos por bandeira, contra o Dondo do telemóvel.
  dondo('dondo');

  const ModoBandeiras(this.caminho);

  /// Na rota (`/jogar/bandeiras/dondo`).
  final String caminho;

  static ModoBandeiras deCaminho(String? caminho) =>
      values.where((m) => m.caminho == caminho).firstOrNull ?? sozinho;
}

/// Um jogo das Bandeiras em curso.
class JogoBandeiras {
  const JogoBandeiras({
    required this.modo,
    required this.perguntas,
    this.dondo = const [],
    this.indice = 0,
    this.respostas = const [],
    this.escolhida,
    this.esgotada = false,
    this.dondoRespondeu = false,
    this.revelada = false,
  });

  final ModoBandeiras modo;
  final List<PerguntaComCerta> perguntas;

  /// As respostas do Dondo, sorteadas antes do jogo (vazio no Sozinho).
  final List<RespostaDondo> dondo;

  /// A pergunta em jogo; igual a [total] no fim.
  final int indice;

  /// As tuas respostas das já corrigidas (`null`: o tempo acabou).
  final List<int?> respostas;

  /// A que tocaste nesta pergunta.
  final int? escolhida;

  /// O tempo desta acabou sem resposta.
  final bool esgotada;

  /// O Dondo já respondeu a esta (só se vê depois de corrigida).
  final bool dondoRespondeu;

  /// A certa está à vista.
  final bool revelada;

  int get total => perguntas.length;
  bool get terminada => indice >= total;
  PerguntaComCerta get atual => perguntas[indice];
  bool get contraDondo => modo == ModoBandeiras.dondo;

  /// Já respondeste (ou acabou o tempo) e falta o Dondo.
  bool get aEsperar => !revelada && (escolhida != null || esgotada);

  List<bool> get marcasTu => [
    for (final (i, r) in respostas.indexed) r == perguntas[i].certa,
  ];

  List<bool> get marcasDondo => [
    for (var i = 0; i < respostas.length && i < dondo.length; i++)
      dondo[i].escolhida == perguntas[i].certa,
  ];

  int get pontosTu => marcasTu.where((c) => c).length;
  int get pontosDondo => marcasDondo.where((c) => c).length;

  /// Os países que acertaste.
  Set<String> get acertadas => {
    for (final (i, certa) in marcasTu.indexed)
      if (certa) perguntas[i].codigo,
  };

  /// As que falhaste, já corrigidas (para «Rever»).
  List<RespostaDada> get erradas => [
    for (final (i, r) in respostas.indexed)
      if (r != perguntas[i].certa)
        RespostaDada(
          pergunta: perguntas[i].pergunta,
          correcao: Correcao(
            escolhida: r ?? -1,
            indiceCerto: perguntas[i].certa,
          ),
        ),
  ];

  /// A escolha do Dondo nesta pergunta, quando já se vê.
  int? get escolhaDondo =>
      contraDondo && revelada ? dondo[indice].escolhida : null;

  EstadoOpcao estadoDe(int opcao) {
    if (!revelada) {
      return opcao == escolhida ? EstadoOpcao.escolhida : EstadoOpcao.normal;
    }
    if (opcao == atual.certa) return EstadoOpcao.certa;
    if (opcao == escolhida) return EstadoOpcao.errada;
    return EstadoOpcao.normal;
  }

  JogoBandeiras copyWith({
    int? indice,
    List<int?>? respostas,
    int? Function()? escolhida,
    bool? esgotada,
    bool? dondoRespondeu,
    bool? revelada,
  }) => JogoBandeiras(
    modo: modo,
    perguntas: perguntas,
    dondo: dondo,
    indice: indice ?? this.indice,
    respostas: respostas ?? this.respostas,
    escolhida: escolhida == null ? this.escolhida : escolhida(),
    esgotada: esgotada ?? this.esgotada,
    dondoRespondeu: dondoRespondeu ?? this.dondoRespondeu,
    revelada: revelada ?? this.revelada,
  );
}

/// O acaso das Bandeiras (fixo nos testes).
final sorteBandeirasProvider = Provider<Random>((_) => Random());

/// Joga às Bandeiras no telemóvel: escolhe as 10 (7 novas e 3 para rever),
/// faz as perguntas e, contra o Dondo, faz-o responder às horas que
/// sorteou. No fim guarda as que acertou e o nível do Dondo. Sair a meio
/// não conta.
class ControladorBandeiras extends AsyncNotifier<JogoBandeiras> {
  ControladorBandeiras(this.modo);

  final ModoBandeiras modo;

  Timer? _dondo;
  Timer? _seguinte;

  /// O fim já contou: «Jogar outra vez» começa outro.
  var _contado = false;

  @override
  Future<JogoBandeiras> build() async {
    ref.onDispose(_parar);
    _parar();
    _contado = false;
    final paises = await ref.watch(paisesBandeirasProvider.future);
    final progresso = ref.read(progressoBandeirasProvider);
    final sorte = ref.read(sorteBandeirasProvider);
    final escolhidas = escolherBandeiras(
      paises,
      progresso.conhecidas,
      sorte,
      grupo: grupoAtual(paises, progresso.conhecidas),
    );
    final perguntas = perguntasDasBandeiras(escolhidas, paises, sorte);
    final jogo = JogoBandeiras(
      modo: modo,
      perguntas: perguntas,
      dondo: modo == ModoBandeiras.dondo
          ? sortearDondo(progresso.nivelDondo, perguntas, sorte)
          : const [],
    );
    if (jogo.contraDondo) _esperarDondo(jogo);
    return jogo;
  }

  JogoBandeiras? get _jogo => state.value;

  void _parar() {
    _dondo?.cancel();
    _seguinte?.cancel();
  }

  /// Toca numa resposta: vai logo. Sozinho, corrige já; contra o Dondo,
  /// corrige quando ele também tiver respondido.
  void responder(int opcao) {
    final jogo = _jogo;
    if (jogo == null || jogo.terminada || jogo.aEsperar || jogo.revelada) {
      return;
    }
    final escolheu = jogo.copyWith(escolhida: () => opcao);
    state = AsyncData(escolheu);
    if (!jogo.contraDondo || escolheu.dondoRespondeu) _revelar();
  }

  /// O tempo acabou sem resposta (contra o Dondo).
  Future<void> esgotar() async {
    final jogo = _jogo;
    if (jogo == null || jogo.terminada || jogo.aEsperar || jogo.revelada) {
      return;
    }
    state = AsyncData(jogo.copyWith(esgotada: true));
    if (jogo.dondoRespondeu) _revelar();
  }

  /// «Próxima» (Sozinho) ou, contra o Dondo, sozinho 1,5 s depois da
  /// certa.
  void seguinte() {
    final jogo = _jogo;
    if (jogo == null || !jogo.revelada) return;
    _seguinte?.cancel();
    final depois = JogoBandeiras(
      modo: jogo.modo,
      perguntas: jogo.perguntas,
      dondo: jogo.dondo,
      indice: jogo.indice + 1,
      respostas: jogo.respostas,
    );
    state = AsyncData(depois);
    if (depois.terminada) {
      unawaited(_contar(depois));
    } else if (depois.contraDondo) {
      _esperarDondo(depois);
    }
  }

  /// Outro jogo, com o mesmo adversário.
  void jogarOutraVez() => ref.invalidateSelf();

  void _esperarDondo(JogoBandeiras jogo) {
    _dondo?.cancel();
    final indice = jogo.indice;
    _dondo = Timer(jogo.dondo[indice].tempo, () {
      final agora = _jogo;
      if (agora == null || agora.indice != indice) return;
      final respondeu = agora.copyWith(dondoRespondeu: true);
      state = AsyncData(respondeu);
      if (respondeu.escolhida != null || respondeu.esgotada) _revelar();
    });
  }

  void _revelar() {
    final jogo = _jogo;
    if (jogo == null || jogo.revelada) return;
    state = AsyncData(
      jogo.copyWith(
        revelada: true,
        respostas: [...jogo.respostas, jogo.escolhida],
      ),
    );
    if (jogo.contraDondo) {
      _seguinte = Timer(RegrasDuelo.mostrarCerta, seguinte);
    }
  }

  Future<void> _contar(JogoBandeiras jogo) async {
    if (_contado) return;
    _contado = true;
    await ref
        .read(progressoBandeirasProvider.notifier)
        .registar(
          acertadas: jogo.acertadas,
          contraDondo: jogo.contraDondo
              ? (tu: jogo.pontosTu, dondo: jogo.pontosDondo)
              : null,
        );
  }
}

final controladorBandeirasProvider = AsyncNotifierProvider.autoDispose
    .family<ControladorBandeiras, JogoBandeiras, ModoBandeiras>(
      ControladorBandeiras.new,
    );
