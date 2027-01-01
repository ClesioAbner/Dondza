import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/partilha.dart';
import '../../design/design.dart';
import 'controlador_avisos.dart';
import 'domain/estado_servico.dart';

/// «Há um Dondza novo» (`4-versao-nova`): o `estado.json` tem uma versão
/// maior do que a instalada. Até duas novidades e «O teu progresso não
/// muda» (com o tamanho, se o site o disser). «Mais tarde» cala durante 7
/// dias; abaixo da versão mínima não há «Mais tarde» e a página não fecha.
class EcraVersaoNova extends ConsumerWidget {
  const EcraVersaoNova({super.key});

  static const titulo = 'Há um Dondza novo';

  /// Quantas novidades cabem, antes da linha do progresso.
  static const maximoNovidades = 2;

  static const _icones = {
    'pessoas': Icones.pessoas,
    'sino': Icones.sino,
    'cadeado': Icones.cadeado,
    'desafio': Icones.desafio,
    'documento': Icones.documento,
    'globo': Icones.globo,
    'relogio': Icones.relogio,
    'trofeu': Icones.trofeu,
    'alvo': Icones.alvo,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(estadoServicoProvider);
    final obrigatoria =
        ref.watch(situacaoVersaoProvider) == SituacaoVersao.obrigatoria;
    final tamanho = estado.tamanhoMB;
    final linhas = [
      for (final novidade in estado.novidades.take(maximoNovidades))
        (
          icone: _icones[novidade.icone] ?? Icones.estrela,
          titulo: novidade.titulo,
          texto: novidade.texto,
        ),
      (
        icone: Icones.cadeado,
        titulo: 'O teu progresso não muda',
        texto: tamanho == null ? null : 'São cerca de ${tamanho.round()} MB.',
      ),
    ];
    return PopScope(
      canPop: !obrigatoria,
      child: PaginaAviso(
        topo: const Ilustracao(
          'versao-nova',
          largura: 393,
          altura: 356,
          parteDoEcra: 0.42,
        ),
        filhos: [
          const SizedBox(height: 24),
          const TituloAviso(titulo),
          const SizedBox(height: 18),
          GrupoLinhas(
            linhas: [
              for (final (i, linha) in linhas.indexed) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: 76,
                    color: context.cores.separador,
                  ),
                _LinhaNovidade(
                  icone: linha.icone,
                  titulo: linha.titulo,
                  texto: linha.texto,
                ),
              ],
            ],
          ),
        ],
        principal: Botao(
          'Actualizar na Play Store',
          onTap: () => ref.read(partilhaProvider).abrirLoja(),
        ),
        segundo: obrigatoria
            ? null
            : Botao.texto(
                'Mais tarde',
                onTap: () async {
                  await ref.read(versaoCaladaProvider.notifier).calar();
                  if (!context.mounted) return;
                  context.canPop() ? context.pop() : context.go(Rotas.inicio);
                },
              ),
      ),
    );
  }
}

/// Uma novidade: o ícone num quadrado verde-claro, o título e o texto.
class _LinhaNovidade extends StatelessWidget {
  const _LinhaNovidade({required this.icone, required this.titulo, this.texto});

  final String icone;
  final String titulo;
  final String? texto;

  @override
  Widget build(BuildContext context) {
    final texto = this.texto;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: context.cores.menta,
                borderRadius: BorderRadius.circular(Raio.botaoCartao),
              ),
              child: Center(
                child: Icone(icone, cor: context.cores.verde, tamanho: 22),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: context.letra.tituloCartao.copyWith(fontSize: 19),
                  ),
                  if (texto != null)
                    Text(
                      texto,
                      style: context.letra.corpo.copyWith(fontSize: 16),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
