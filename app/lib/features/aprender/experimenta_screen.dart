import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/nivel_trilha.dart';
import '../../design/design.dart';
import '../caminho/controlador_caminho.dart';
import '../disciplinas/controlador_cadernos.dart';
import '../disciplinas/domain/caderno.dart';
import 'data/repositorio_aulas.dart';
import 'domain/aula.dart';
import 'domain/tentativa.dart';
import 'widgets/caminho_licoes.dart';
import 'widgets/cartao_aquecimento.dart';
import 'widgets/lacuna.dart';
import 'widgets/miolo_aquecimento.dart';

/// Experimenta (design → 4-pergunta): uma pergunta de
/// aquecimento antes do quiz, com o desenho escolhido pelo `visual`.
/// Terceiro passo de Escolhe → Percebe → Experimenta → Pratica.
///
/// É só aquecimento: não dá XP nem mexe no progresso.
class EcraExperimenta extends ConsumerStatefulWidget {
  const EcraExperimenta({super.key, required this.id});

  /// O id curto da disciplina (`mat`).
  final String id;

  @override
  ConsumerState<EcraExperimenta> createState() => _EcraExperimentaState();
}

class _EcraExperimentaState extends ConsumerState<EcraExperimenta> {
  /// O tema escolhido nos separadores (Português).
  int _tema = 0;

  /// Uma tentativa por tema; criadas quando a aula chega.
  List<Tentativa>? _tentativas;

  String get _id => widget.id;

  /// Voltar em Experimenta leva ao quadro.
  void _voltarAoQuadro() => context.voltarOuIr(Rotas.percebe(_id));

  /// A Marra do passo em curso no caminho; com o caminho acabado, o
  /// caminho (para repetir um passo).
  void _praticar() {
    final caminho = ref.read(caminhoProvider(_id));
    context.push(
      caminho.terminado
          ? Rotas.caminho(_id)
          : Rotas.licao(_id, caminho.nivel, caminho.passo),
    );
  }

  @override
  Widget build(BuildContext context) {
    final aula = ref.watch(aulaProvider(_id));
    final cadernos = ref.watch(cadernosProvider);
    return Scaffold(
      backgroundColor: Cor.fundo,
      body: SafeArea(
        child: switch ((aula, cadernos)) {
          (AsyncValue(value: final aula?), AsyncValue(hasValue: true)) =>
            _conteudo(aula, _caderno(cadernos.value!)),
          (AsyncValue(isLoading: true), _) ||
          (_, AsyncValue(isLoading: true)) => const ACarregar(),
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
                    ..invalidate(cadernosProvider),
                ),
              ),
            ],
          ),
        },
      ),
    );
  }

  Caderno? _caderno(List<Caderno> cadernos) {
    for (final caderno in cadernos) {
      if (caderno.id == _id) return caderno;
    }
    return null;
  }

  Widget _conteudo(Aula aula, Caderno? caderno) {
    final tentativas = _tentativas ??= [
      for (final pergunta in aula.aquecimentos) Tentativa(pergunta),
    ];
    final tema = _tema.clamp(0, tentativas.length - 1);
    final tentativa = tentativas[tema];
    final visual = Visual.deNome(aula.visual);
    final comecado = caderno?.comecado ?? false;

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
        lacuna: Lacuna.de(tentativa, escuro: visual.escuro),
      ),
    );

    final (texto, accao) = switch (tentativa) {
      Tentativa(errou: true) => ('Voltar ao quadro', _voltarAoQuadro),
      Tentativa(acertou: true) => ('Boa! Continuar a praticar', _praticar),
      _ when comecado => ('Continuar a praticar', _praticar),
      _ => ('Começar a praticar', _praticar),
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
                subtitulo: _subtitulo(caderno),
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
              CaminhoLicoes(
                feitas: caderno?.feitas ?? 0,
                actual: caderno?.licao ?? 1,
                onTap: () => context.push(Rotas.caminho(_id)),
              ),
              const SizedBox(height: 10),
              Botao(texto, onTap: accao),
            ],
          ),
        ),
      ],
    );
  }

  /// «Iniciante, 3 de 5»; numa disciplina por começar, só «Iniciante».
  String _subtitulo(Caderno? caderno) => switch (caderno) {
    final caderno? when caderno.comecado => caderno.textoNivel,
    final caderno? => caderno.caminho.nivel.texto,
    null => NivelTrilha.iniciante.texto,
  };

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

  static const _titulo = TextStyle(
    fontFamily: Letra.familia,
    fontSize: 37,
    fontWeight: FontWeight.w800,
    height: 1.0,
    letterSpacing: -1.5,
    color: Cor.texto,
  );

  static const _nivel = TextStyle(
    fontFamily: Letra.familia,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.21,
    color: Cor.textoSecundario,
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
                        estilo: _titulo,
                        menor: 26,
                        linhas: 2,
                      ),
                      const SizedBox(height: 5),
                      Text(subtitulo, style: _nivel),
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
