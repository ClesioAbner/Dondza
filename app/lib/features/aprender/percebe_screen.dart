import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/nivel_trilha.dart';
import '../../design/design.dart';
import '../caminho/data/repositorio_passos.dart';
import 'data/repositorio_aulas.dart';
import 'domain/aula.dart';
import 'guarda_passo.dart';
import 'widgets/esqueleto_aula.dart';
import 'widgets/quadro_texto.dart';

/// Percebe (design → 3-explicacao): o assunto de um passo explicado no
/// quadro de giz, com o Dondo a comentar num balão. Depois vem o
/// Experimenta e a Marra do passo.
///
/// O quadro é uma imagem (`quadro`) ou linhas escritas a giz
/// (`quadro_linhas`, [QuadroTexto]). «Já sei isto» abre logo a Marra
/// deste passo.
class EcraPercebe extends ConsumerStatefulWidget {
  const EcraPercebe({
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
  ConsumerState<EcraPercebe> createState() => _EstadoPercebe();
}

class _EstadoPercebe extends ConsumerState<EcraPercebe>
    with GuardaPasso<EcraPercebe> {
  @override
  String get disciplina => widget.id;
  @override
  NivelTrilha get nivel => widget.nivel;
  @override
  int get no => widget.no;

  /// Voltar leva ao caminho; se veio do Início, ao Início.
  void _voltar() => context.voltarOuIr(Rotas.caminho(disciplina));

  /// A Marra deste passo, sem o Experimenta. Nunca outro passo.
  void _marrar() => context.push(Rotas.licao(disciplina, nivel, no));

  void _percebi(Aula aula) => aula.aquecimentos.isEmpty
      ? _marrar()
      : context.push(Rotas.experimenta(disciplina, nivel, no));

  @override
  Widget build(BuildContext context) {
    if (!aberto) return Scaffold(backgroundColor: context.cores.fundo);
    final aula = ref.watch(aulaDoPassoProvider(qual));
    return Scaffold(
      backgroundColor: context.cores.fundo,
      body: SafeArea(
        child: switch (aula) {
          AsyncValue(:final value?) => _Conteudo(
            aula: value,
            onVoltar: _voltar,
            onJaSei: _marrar,
            onPercebi: () => _percebi(value),
          ),
          AsyncValue(hasValue: true) => _porEscrever(),
          AsyncValue(isLoading: true) => EsqueletoAula(
            passo: PassoDisciplina.percebe,
            onVoltar: _voltar,
          ),
          _ => Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Margem.ecra),
                child: TopoDisciplina(
                  passo: PassoDisciplina.percebe,
                  onVoltar: _voltar,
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

  /// Um passo que ainda não está escrito não abre: volta ao caminho.
  Widget _porEscrever() {
    irParaCaminho();
    // Já vai a caminho do Caminho: o fundo, sem nada por cima.
    return const SizedBox.shrink();
  }
}

class _Conteudo extends StatelessWidget {
  const _Conteudo({
    required this.aula,
    required this.onVoltar,
    required this.onJaSei,
    required this.onPercebi,
  });

  final Aula aula;
  final VoidCallback onVoltar;
  final VoidCallback onJaSei;
  final VoidCallback onPercebi;

  /// A calha do quadro fica 8 dentro do ecrã (a moldura, 16).
  static const _margemQuadro = 8.0;

  static TextStyle _disciplina(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.21,
    color: context.cores.textoSecundario,
  );

  static TextStyle _assunto(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 34,
    fontWeight: FontWeight.w800,
    height: 1.1,
    letterSpacing: -1.4,
    color: context.cores.texto,
  );

  @override
  Widget build(BuildContext context) {
    final explicacao = aula.explicacao;
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Margem.ecra),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TopoDisciplina(
                        passo: PassoDisciplina.percebe,
                        onVoltar: onVoltar,
                        atalho: 'Já sei isto',
                        onAtalho: onJaSei,
                      ),
                      const SizedBox(height: 3),
                      Text(aula.nome, style: _disciplina(context)),
                      const SizedBox(height: 2),
                      TituloAjustado(
                        explicacao.assunto,
                        estilo: _assunto(context),
                        menor: 26,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 11),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: _margemQuadro,
                  ),
                  child: QuadroEscola(
                    escrever: true,
                    descricao: explicacao.descricaoQuadro,
                    desenho: switch (explicacao.quadro) {
                      final quadro? => Imagem(quadro, reduzir: true),
                      null => QuadroTexto(explicacao.linhas),
                    },
                  ),
                ),
                const SizedBox(height: 46),
                _DondoEFala(explicacao),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Margem.ecra, 8, Margem.ecra, 8),
          child: Botao('Percebi, quero experimentar', onTap: onPercebi),
        ),
      ],
    );
  }
}

/// O Dondo à esquerda, na pose do passo, e o balão com a fala à direita.
/// O balão só aparece depois de o quadro estar escrito.
class _DondoEFala extends StatelessWidget {
  const _DondoEFala(this.explicacao);

  final Explicacao explicacao;

  static const _dondo = 220.0;

  /// A imagem é quadrada e o Dondo mais estreito: sai um pouco do ecrã.
  static const _esquerdaDondo = -15.0;
  static const _esquerdaBalao = 188.0;
  static const _direitaBalao = 20.0;
  static const _cimoBalao = 10.0;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _dondo),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              _esquerdaBalao,
              _cimoBalao,
              _direitaBalao,
              16,
            ),
            child: Semantics(
              label: 'O Dondo diz: ${explicacao.fala}',
              child: ExcludeSemantics(child: BalaoFala(explicacao.fala)),
            ).entrar(context, atraso: Movimento.escreverQuadro),
          ),
          Positioned(
            left: _esquerdaDondo,
            top: 0,
            child: DondoReaccao(
              EstadoDondo.explica,
              tamanho: _dondo,
              pose: PoseDondo.deNome(explicacao.pose),
            ),
          ),
        ],
      ),
    );
  }
}
