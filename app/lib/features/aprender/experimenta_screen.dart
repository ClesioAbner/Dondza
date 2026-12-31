import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/nivel_trilha.dart';
import '../../design/design.dart';
import '../caminho/data/repositorio_passos.dart';
import '../caminho/domain/passo.dart';
import 'data/repositorio_aulas.dart';
import 'domain/aula.dart';
import 'domain/tentativa.dart';
import 'guarda_passo.dart';
import 'widgets/cartao_aquecimento.dart';
import 'widgets/esqueleto_aula.dart';
import 'widgets/lacuna.dart';
import 'widgets/miolo_aquecimento.dart';

/// Experimenta (design → 4-pergunta): a pergunta de aquecimento de um
/// passo, entre o quadro (Percebe) e a Marra, com o desenho escolhido pelo
/// `visual` (sem ele, o papel quadriculado).
///
/// É só aquecimento: não dá XP nem conta para passar.
class EcraExperimenta extends ConsumerStatefulWidget {
  const EcraExperimenta({
    super.key,
    required this.id,
    required this.nivel,
    required this.no,
  });

  /// O id curto da disciplina (`mat`).
  final String id;
  final NivelTrilha nivel;

  /// O passo, de 0 a 4 (o passo 1 é o 0).
  final int no;

  @override
  ConsumerState<EcraExperimenta> createState() => _EcraExperimentaState();
}

class _EcraExperimentaState extends ConsumerState<EcraExperimenta>
    with GuardaPasso<EcraExperimenta> {
  @override
  String get disciplina => widget.id;
  @override
  NivelTrilha get nivel => widget.nivel;
  @override
  int get no => widget.no;

  /// O tema escolhido nos separadores (Português).
  int _tema = 0;

  /// Uma tentativa por tema; criadas quando a aula chega.
  List<Tentativa>? _tentativas;

  /// Voltar em Experimenta leva ao quadro do passo.
  void _voltarAoQuadro() =>
      context.voltarOuIr(Rotas.percebe(disciplina, nivel, no));

  /// A Marra deste passo.
  void _marrar() => context.push(Rotas.licao(disciplina, nivel, no));

  @override
  Widget build(BuildContext context) {
    if (!aberto) return Scaffold(backgroundColor: context.cores.fundo);
    final aula = ref.watch(aulaDoPassoProvider(qual));
    // As regras só mudam números; enquanto não chegam, as de sempre.
    final regras =
        ref.watch(regrasPassosProvider).value ?? const RegrasPassos();
    return Scaffold(
      backgroundColor: context.cores.fundo,
      body: SafeArea(
        child: switch (aula) {
          AsyncValue(value: final aula?) when aula.aquecimentos.isNotEmpty =>
            _conteudo(aula, regras),
          AsyncValue(hasValue: true) => _porEscrever(),
          AsyncValue(isLoading: true) => EsqueletoAula(
            passo: PassoDisciplina.experimenta,
            onVoltar: _voltarAoQuadro,
          ),
          _ => Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Margem.ecra),
                child: TopoDisciplina(
                  passo: PassoDisciplina.experimenta,
                  onVoltar: _voltarAoQuadro,
                ),
              ),
              Expanded(
                child: ErroCarregar(
                  onTentar: () => ref
                    ..invalidate(repositorioAulasProvider)
                    ..invalidate(conteudoProvider(disciplina)),
                ),
              ),
            ],
          ),
        },
      ),
    );
  }

  /// Um passo por escrever (ou sem aquecimento) não abre aqui.
  Widget _porEscrever() {
    irParaCaminho();
    // Já vai a caminho do Caminho: o fundo, sem nada por cima.
    return const SizedBox.shrink();
  }

  Widget _conteudo(Aula aula, RegrasPassos regras) {
    final tentativas = _tentativas ??= [
      for (final pergunta in aula.aquecimentos) Tentativa(pergunta),
    ];
    final tema = _tema.clamp(0, tentativas.length - 1);
    final tentativa = tentativas[tema];
    final visual = Visual.deNome(aula.visual);

    final cartao = CartaoAquecimento(
      visual: visual,
      tentativa: tentativa,
      temas: [
        if (aula.aquecimentos.length > 1)
          for (final pergunta in aula.aquecimentos) pergunta.tema ?? '',
      ],
      tema: tema,
      onTema: (novo) => setState(() => _tema = novo),
      onEscolher: (opcao) =>
          setState(() => tentativas[tema] = tentativa.escolher(opcao)),
      miolo: MioloAquecimento(
        aula: aula,
        pergunta: tentativa.pergunta,
        lacuna: Lacuna.de(
          tentativa,
          escuro: visual.escuro,
          tema: context.cores,
        ),
      ),
    );

    final (texto, accao) = switch (tentativa) {
      Tentativa(errou: true) => ('Voltar ao quadro', _voltarAoQuadro),
      Tentativa(acertou: true) => ('Boa! Continuar a marrar', _marrar),
      _ => ('Continuar a marrar', _marrar),
    };

    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, limites) {
              // Quando cabe, o cartão estica até ao caminho; num ecrã
              // pequeno ou com letra grande, tem uma altura mínima e o
              // ecrã faz scroll.
              final cabe = limites.maxHeight >= _Corpo.alturaParaEsticar;
              final corpo = _Corpo(
                aula: aula,
                subtitulo:
                    '${nivel.texto}, passo ${no + 1} de '
                    '${regras.passosPorNivel}',
                dondo: _dondo(aula, tentativa),
                esticar: cabe,
                cartao: cartao,
                onVoltar: _voltarAoQuadro,
              );
              return cabe ? corpo : SingleChildScrollView(child: corpo);
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Margem.ecra, 10, Margem.ecra, 8),
          child: Column(
            children: [
              _Regra(regras),
              const SizedBox(height: 14),
              Botao(texto, onTap: accao),
            ],
          ),
        ),
      ],
    );
  }

  /// O Dondo espera na pose da referência; festeja quando acerta, anima na
  /// primeira vez que erra e vai ajudar ao quadro nas seguintes.
  Widget _dondo(Aula aula, Tentativa tentativa) {
    final estado = switch (tentativa) {
      Tentativa(respondeu: false) => EstadoDondo.espera,
      Tentativa(acertou: true) => EstadoDondo.festeja,
      Tentativa(erros: > 1) => EstadoDondo.ajuda,
      _ => EstadoDondo.anima,
    };
    return DondoReaccao(
      estado,
      tamanho: _Corpo.ladoDondo,
      pose: estado == EstadoDondo.espera ? _poses[aula.idFluxo] : null,
    );
  }

  /// A pose do Dondo antes de responder, como nas referências.
  static const _poses = {
    'portugues': PoseDondo.pensa,
    'matematica': PoseDondo.pensa,
    'ingles': PoseDondo.ola,
    'fisica': PoseDondo.pensa,
    'quimica': PoseDondo.boa,
    'informatica': PoseDondo.pensa,
    'geografia': PoseDondo.ola,
    'historia_mocambique': PoseDondo.pensa,
    'historia_universal': PoseDondo.boa,
    'cultura_geral': PoseDondo.pensa,
    'artistas_mocambique': PoseDondo.ola,
    'jogos_tradicoes': PoseDondo.boa,
  };
}

/// O topo, o nome da disciplina com o nível, o Dondo à direita (por trás
/// do cartão, que o tapa em baixo) e o cartão.
class _Corpo extends StatelessWidget {
  const _Corpo({
    required this.aula,
    required this.subtitulo,
    required this.dondo,
    required this.esticar,
    required this.cartao,
    required this.onVoltar,
  });

  final Aula aula;
  final String subtitulo;
  final Widget dondo;
  final bool esticar;
  final Widget cartao;
  final VoidCallback onVoltar;

  static const ladoDondo = 175.0;

  /// Abaixo desta altura, o cartão deixa de esticar e o ecrã faz scroll.
  static const alturaParaEsticar = 560.0;
  static const _cartaoMinimo = 420.0;

  /// O cabeçalho ocupa pelo menos isto: o cartão começa sempre no mesmo
  /// sítio, com o título numa ou em duas linhas.
  static const _cabecalho = 88.0;

  /// O título não passa por baixo do Dondo.
  static const _espacoDondo = 130.0;

  static TextStyle _titulo(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 37,
    fontWeight: FontWeight.w800,
    height: 1.0,
    letterSpacing: -1.5,
    color: context.cores.texto,
  );

  static TextStyle _nivel(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.21,
    color: context.cores.textoSecundario,
  );

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(right: -2, top: 15, child: IgnorePointer(child: dondo)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Margem.ecra),
          child: Column(
            mainAxisSize: esticar ? MainAxisSize.max : MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TopoDisciplina(
                passo: PassoDisciplina.experimenta,
                onVoltar: onVoltar,
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: _cabecalho),
                child: Padding(
                  padding: const EdgeInsets.only(right: _espacoDondo),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TituloAjustado(
                        aula.nome,
                        estilo: _titulo(context),
                        menor: 26,
                        linhas: 2,
                      ),
                      const SizedBox(height: 5),
                      Text(subtitulo, style: _nivel(context)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (esticar)
                Expanded(child: cartao)
              else
                SizedBox(height: _cartaoMinimo, child: cartao),
            ],
          ),
        ),
      ],
    );
  }
}

/// Por cima do botão: «10 perguntas. Passas com 7 certas.» Os números vêm
/// das regras dos passos.
class _Regra extends StatelessWidget {
  const _Regra(this.regras);

  final RegrasPassos regras;

  static TextStyle _estilo(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: Letra.alturaNormal,
    color: context.cores.textoSecundario,
  );

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '${regras.perguntasPorPasso} perguntas. '),
          TextSpan(
            text: 'Passas com ${regras.certasParaPassar} certas.',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: context.cores.texto,
            ),
          ),
        ],
      ),
      style: _estilo(context),
      textAlign: TextAlign.center,
    );
  }
}
