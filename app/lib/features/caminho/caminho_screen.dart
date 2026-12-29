import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/nivel_trilha.dart';
import '../../design/design.dart';
import '../disciplinas/data/repositorio_quiz.dart';
import 'controlador_caminho.dart';
import 'domain/caminho.dart';
import 'widgets/esqueleto_caminho.dart';
import 'widgets/mapa_caminho.dart';

/// T1, T2, T3: o Caminho de uma disciplina. As abas dos 3 níveis, o mapa
/// com as 5 lições e o exame, e o botão que abre o nó em curso.
///
/// Com [andou] (depois de uma lição), a mascote vem a andar do nó anterior
/// e o botão diz «A caminhar…» até chegar.
class EcraCaminho extends ConsumerStatefulWidget {
  const EcraCaminho({super.key, required this.disciplina, this.andou = false});

  /// O id da disciplina (`mat`).
  final String disciplina;
  final bool andou;

  @override
  ConsumerState<EcraCaminho> createState() => _EstadoCaminho();
}

class _EstadoCaminho extends ConsumerState<EcraCaminho> {
  /// O nível que as abas mostram (começa no nível em curso).
  late NivelTrilha _visto = _progresso.nivel;

  /// A mascote está a andar.
  late bool _aCaminhar = widget.andou && _podeAndar(_progresso);

  ProgressoCaminho get _progresso =>
      ref.read(caminhoProvider(widget.disciplina));

  /// Só se anda de um nó para o seguinte dentro do mesmo nível.
  static bool _podeAndar(ProgressoCaminho p) => p.passo > 0 && !p.terminado;

  void _abrir(NivelTrilha nivel, int no) =>
      context.push(Rotas.licao(widget.disciplina, nivel, no));

  @override
  Widget build(BuildContext context) {
    final disciplina = ref.watch(disciplinaProvider(widget.disciplina));
    return Scaffold(
      backgroundColor: Cor.fundo,
      body: SafeArea(
        child: switch (disciplina) {
          AsyncData(:final value?) => _conteudo(value.nome),
          AsyncData() || AsyncError() => ErroCarregar(
            onTentar: () => ref.invalidate(disciplinasProvider),
          ),
          _ => const EsqueletoCaminho(),
        },
      ),
    );
  }

  Widget _conteudo(String nome) {
    final progresso = ref.watch(caminhoProvider(widget.disciplina));
    final atual = _visto == progresso.nivel && !progresso.terminado;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Margem.abas),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Topo(
                titulo: '$nome, ${_visto.texto}',
                onVoltar: () => context.voltarOuIr(Rotas.inicio),
              ),
              Segmentos(
                tamanhoLetra: 13,
                escolhida: _visto.index,
                opcoes: [
                  for (final nivel in NivelTrilha.values)
                    _segmento(nivel, progresso.estadoDoNivel(nivel)),
                ],
                onEscolher: (i) {
                  if (_aCaminhar) return;
                  setState(() => _visto = NivelTrilha.values[i]);
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: ClipRect(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.bottomCenter,
                    child: MapaCaminho(
                      // Outro nível é outro mapa.
                      key: ValueKey(_visto),
                      nos: [
                        for (var no = 0; no < RegrasCaminho.nos; no++)
                          progresso.estadoDoNo(_visto, no),
                      ],
                      linhaAte: switch (progresso.estadoDoNivel(_visto)) {
                        EstadoNivel.concluido => RegrasCaminho.exame,
                        EstadoNivel.atual => progresso.passo,
                        EstadoNivel.bloqueado => 0,
                      },
                      mascote: atual ? progresso.passo : null,
                      vemDe: atual && _aCaminhar ? progresso.passo - 1 : null,
                      onChegou: () => setState(() => _aCaminhar = false),
                      onNo: (no) => _abrir(_visto, no),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: Margem.ecra,
                right: Margem.ecra,
                bottom: 12,
                child: _botao(progresso),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Segmento _segmento(NivelTrilha nivel, EstadoNivel estado) {
    return switch (estado) {
      EstadoNivel.concluido => Segmento(
        nivel.texto,
        icone: Icones.certo,
        corIcone: Cor.verde,
        espessuraIcone: 3,
        rotulo: '${nivel.texto}, concluído',
      ),
      EstadoNivel.atual => Segmento(nivel.texto),
      EstadoNivel.bloqueado => Segmento(
        nivel.texto,
        icone: Icones.cadeado,
        bloqueado: true,
        rotulo: '${nivel.texto}, bloqueado',
      ),
    };
  }

  /// O botão de baixo abre sempre o nó em curso.
  Widget _botao(ProgressoCaminho progresso) {
    if (_aCaminhar) {
      // A andar não faz nada, mas não fica apagado (T1).
      return Botao('A caminhar…', relevo: true, onTap: () {});
    }
    if (progresso.terminado) {
      return Botao(
        'Voltar ao início',
        relevo: true,
        onTap: () => context.go(Rotas.inicio),
      );
    }
    final passo = progresso.passo;
    final texto = switch (passo) {
      RegrasCaminho.exame => 'Fazer o exame do nível',
      const (RegrasCaminho.licoesPorNivel - 1) =>
        'Avançar para o exame do nível',
      _ => 'Avançar para a lição ${passo + 2}',
    };
    return Botao(
      texto,
      relevo: true,
      onTap: () => _abrir(progresso.nivel, passo),
    );
  }
}
