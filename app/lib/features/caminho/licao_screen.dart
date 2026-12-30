import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/nivel_trilha.dart';
import '../../core/relogio.dart';
import '../../design/design.dart';
import '../denuncias/denunciar.dart';
import '../disciplinas/controlador_ronda.dart';
import '../disciplinas/data/repositorio_quiz.dart';
import '../disciplinas/domain/fonte_ronda.dart';
import '../disciplinas/domain/pergunta_quiz.dart';
import '../disciplinas/domain/ronda.dart';
import '../disciplinas/widgets/accoes_ronda.dart';
import 'controlador_caminho.dart';
import 'domain/caminho.dart';
import 'domain/passo.dart';
import 'widgets/parar_marra.dart';

/// A Marra de um passo (`13-quiz-e-passos`): as 10 perguntas, uma a uma.
/// Escolher → «Confirmar» → o painel com a explicação → «Próxima». Cada
/// resposta fica guardada no telemóvel; o × e o botão voltar perguntam
/// antes de parar. Depois da última, a Marra conta no caminho e abre o
/// resultado.
class EcraLicao extends ConsumerStatefulWidget {
  const EcraLicao({
    super.key,
    required this.disciplina,
    required this.nivel,
    required this.no,
  });

  final String disciplina;
  final NivelTrilha nivel;

  /// O passo, de 0 a 4 (o passo 1 é o 0).
  final int no;

  @override
  ConsumerState<EcraLicao> createState() => _EstadoLicao();
}

class _EstadoLicao extends ConsumerState<EcraLicao> {
  /// Para o tempo da Marra.
  late final DateTime _inicio = ref.read(relogioProvider)();

  /// A Marra já está a ser contada: outro toque não conta outra vez.
  var _aAcabar = false;

  late final ProgressoCaminho _caminho = ref.read(
    caminhoProvider(widget.disciplina),
  );

  /// Um passo fechado não se abre: nem por link, nem pelo botão voltar.
  late final bool _aberto = _caminho.podeJogar(widget.nivel, widget.no + 1);

  /// Lida uma só vez: a tentativa que esta Marra guardar não muda as
  /// perguntas a meio.
  late final FonteLicao _fonte = FonteLicao(
    disciplina: widget.disciplina,
    nivel: widget.nivel,
    passo: widget.no + 1,
    anterior: _caminho.tentativa(widget.nivel, widget.no + 1),
  );

  @override
  void initState() {
    super.initState();
    if (!_aberto) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go(Rotas.caminho(widget.disciplina));
      });
    }
  }

  ControladorRonda get _controlador =>
      ref.read(controladorRondaProvider(_fonte).notifier);

  /// O × e o botão voltar: «Queres parar aqui?». O que já respondeu fica
  /// guardado a cada resposta.
  Future<void> _pedirParar() async {
    final ronda = ref.read(controladorRondaProvider(_fonte)).value;
    final continua = ronda == null
        ? 1
        : (ronda.respostas.length + 1).clamp(1, ronda.total);
    final parar = await perguntarParar(context, continua: continua);
    if (parar && mounted) context.go(Rotas.caminho(widget.disciplina));
  }

  Future<void> _confirmar() async {
    await verificarComAviso(context, _controlador);
    final correcao = ref.read(controladorRondaProvider(_fonte)).value?.correcao;
    if (correcao != null && !correcao.certa) {
      await HapticFeedback.lightImpact();
    }
  }

  /// A bandeirinha. «É ofensiva» esconde logo a pergunta das Marras
  /// seguintes.
  Future<void> _denunciar(PerguntaQuiz pergunta) => denunciarPergunta(
    context,
    ref,
    idPergunta: pergunta.id,
    enunciado: pergunta.enunciado,
    onOfensiva: () => ref.read(repositorioQuizProvider).esconder(pergunta.id),
  );

  /// «Próxima»: a pergunta seguinte, ou o fim da Marra.
  Future<void> _seguinte(Ronda ronda) async {
    if (ronda.indice < ronda.total - 1) {
      _controlador.seguinte();
      return;
    }
    if (_aAcabar) return;
    _aAcabar = true;
    final disciplina = await ref
        .read(disciplinaProvider(widget.disciplina).future)
        .catchError((Object _) => null);
    final erradas = ronda.erros;
    await ref
        .read(caminhosProvider.notifier)
        .concluir(
          disciplina: widget.disciplina,
          nomeDisciplina: disciplina?.nome ?? '',
          nivel: widget.nivel,
          resultado: ResultadoLicao(
            no: widget.no,
            certas: ronda.acertos,
            total: ronda.total,
            tempo: ref.read(relogioProvider)().difference(_inicio),
            tentativa: TentativaPasso(
              vistas: [for (final p in ronda.perguntas) p.id],
              falhadas: {for (final r in erradas) r.pergunta.id},
            ),
          ),
          erradas: erradas,
        );
    await _controlador.esquecer();
    if (mounted) context.go(Rotas.resultadoLicao(widget.disciplina));
  }

  @override
  Widget build(BuildContext context) {
    if (!_aberto) return const Scaffold(body: ACarregar());
    final ronda = ref.watch(controladorRondaProvider(_fonte));
    final nome =
        ref.watch(disciplinaProvider(widget.disciplina)).value?.nome ?? '';
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) _pedirParar();
      },
      child: Scaffold(
        backgroundColor: Cor.fundo,
        body: SafeArea(
          bottom: false,
          child: switch (ronda) {
            AsyncData(:final value) when !value.terminada => _Pergunta(
              ronda: value,
              contexto: '$nome, passo ${widget.no + 1}',
              onEscolher: _controlador.escolher,
              onConfirmar: _confirmar,
              onSeguinte: () => _seguinte(value),
              onDenunciar: () => _denunciar(value.atual),
              onSair: _pedirParar,
            ),
            AsyncError() => ErroCarregar(
              onTentar: () => ref.invalidate(controladorRondaProvider(_fonte)),
            ),
            _ => const ACarregar(),
          },
        ),
      ),
    );
  }
}

/// Uma pergunta da Marra: o topo, «Matemática, passo 3», a pergunta, as
/// respostas e, em baixo, «Confirmar» ou o painel da correcção.
class _Pergunta extends StatelessWidget {
  const _Pergunta({
    required this.ronda,
    required this.contexto,
    required this.onEscolher,
    required this.onConfirmar,
    required this.onSeguinte,
    required this.onDenunciar,
    required this.onSair,
  });

  final Ronda ronda;

  /// «Matemática, passo 3».
  final String contexto;
  final ValueChanged<int> onEscolher;
  final VoidCallback onConfirmar;
  final VoidCallback onSeguinte;
  final VoidCallback onDenunciar;
  final VoidCallback onSair;

  /// A margem dos lados da pergunta e das respostas.
  static const _margem = 20.0;

  static const _contexto = TextStyle(
    fontFamily: Letra.familia,
    fontSize: 17,
    fontWeight: FontWeight.w400,
    height: Letra.alturaNormal,
    color: Cor.textoSecundario,
  );

  static const _pergunta = TextStyle(
    fontFamily: Letra.familia,
    fontSize: 36,
    fontWeight: FontWeight.w800,
    height: 1.15,
    letterSpacing: -1.2,
    color: Cor.texto,
  );

  /// Uma marca por pergunta: as já passadas pela primeira resposta; a
  /// actual a laranja, ou a vermelho se a errou.
  List<MarcaPergunta> get _marcas => [
    for (var i = 0; i < ronda.total; i++)
      if (i == ronda.indice)
        ronda.correcao?.certa == false
            ? MarcaPergunta.errada
            : MarcaPergunta.actual
      else if (i < ronda.respostas.length)
        ronda.respostas[i].correcao.certa
            ? MarcaPergunta.certa
            : MarcaPergunta.errada
      else
        MarcaPergunta.porFazer,
  ];

  @override
  Widget build(BuildContext context) {
    final pergunta = ronda.atual;
    final correcao = ronda.correcao;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 8, right: _margem),
          child: TopoMarra(
            marcas: _marcas,
            numero: ronda.indice + 1,
            onSair: onSair,
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(_margem, 22, _margem, 24),
            child: Column(
              // Uma pergunta nova entra de novo.
              key: ValueKey(pergunta.id),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(contexto, style: _contexto),
                const SizedBox(height: 2),
                Semantics(
                  header: true,
                  child: Text(pergunta.enunciado, style: _pergunta),
                ).entrar(context),
                const SizedBox(height: 28),
                Respostas(
                  opcoes: pergunta.opcoes,
                  estados: [
                    for (var i = 0; i < pergunta.opcoes.length; i++)
                      ronda.estadoDe(i),
                  ],
                  onEscolher: ronda.verificada ? null : onEscolher,
                ),
              ],
            ),
          ),
        ),
        if (correcao == null)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                Margem.ecra,
                8,
                Margem.ecra,
                8,
              ),
              child: Botao(
                'Confirmar',
                onTap: ronda.escolhida == null ? null : onConfirmar,
              ),
            ),
          )
        else
          PainelCorreccao(
            key: ValueKey('correccao-${pergunta.id}'),
            certa: correcao.certa,
            titulo: correcao.certa
                ? 'Certa.'
                : 'Era ${_semPonto(pergunta.opcoes[correcao.indiceCerto])}.',
            texto: [
              ?correcao.explicacao,
              if (!correcao.certa) 'Esta volta a aparecer.',
            ].join(' '),
            botao: correcao.certa ? 'Próxima' : 'Percebi, próxima',
            onBotao: onSeguinte,
            onErro: onDenunciar,
          ),
      ],
    );
  }

  /// «144.» não fica «Era 144..».
  static String _semPonto(String texto) =>
      texto.endsWith('.') ? texto.substring(0, texto.length - 1) : texto;
}
