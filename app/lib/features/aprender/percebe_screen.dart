import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../design/design.dart';
import 'data/repositorio_aulas.dart';
import 'domain/aula.dart';

/// Percebe (`actualizacao-fluxo → 3-explicacao`): o tema explicado no
/// quadro de giz, com o Dondo a comentar num balão. Segundo passo de
/// Escolhe → Percebe → Experimenta → Pratica.
class EcraPercebe extends ConsumerWidget {
  const EcraPercebe({super.key, required this.id});

  /// O id curto da disciplina (`mat`).
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aula = ref.watch(aulaProvider(id));
    // Voltar em Percebe leva sempre às Disciplinas.
    void voltar() => context.go(Rotas.disciplinas);
    return Scaffold(
      backgroundColor: Cor.fundo,
      body: SafeArea(
        child: switch (aula) {
          AsyncValue(:final value?) => _Conteudo(
            aula: value,
            onVoltar: voltar,
            onPercebi: () => context.go(Rotas.experimenta(id)),
          ),
          AsyncValue(isLoading: true) => const ACarregar(),
          _ => Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Margem.ecra),
                child: TopoDisciplina(
                  passo: PassoDisciplina.percebe,
                  onVoltar: voltar,
                ),
              ),
              Expanded(
                child: ErroCarregar(
                  onTentar: () => ref.invalidate(repositorioAulasProvider),
                ),
              ),
            ],
          ),
        },
      ),
    );
  }
}

class _Conteudo extends StatelessWidget {
  const _Conteudo({
    required this.aula,
    required this.onVoltar,
    required this.onPercebi,
  });

  final Aula aula;
  final VoidCallback onVoltar;
  final VoidCallback onPercebi;

  /// A calha do quadro fica 8 dentro do ecrã (a moldura, 16).
  static const _margemQuadro = 8.0;

  static const _disciplina = TextStyle(
    fontFamily: Letra.familia,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.21,
    color: Cor.textoSecundario,
  );

  static const _assunto = TextStyle(
    fontFamily: Letra.familia,
    fontSize: 34,
    fontWeight: FontWeight.w800,
    height: 1.1,
    letterSpacing: -1.4,
    color: Cor.texto,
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
                      ),
                      const SizedBox(height: 3),
                      Text(aula.nome, style: _disciplina),
                      const SizedBox(height: 2),
                      TituloAjustado(
                        explicacao.assunto,
                        estilo: _assunto,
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
                    desenho: Imagem(explicacao.quadro, reduzir: true),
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
          child: Botao(
            'Percebi, quero experimentar',
            relevo: true,
            onTap: onPercebi,
          ),
        ),
      ],
    );
  }
}

/// O Dondo à esquerda, na pose do JSON, e o balão com a fala à direita.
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
