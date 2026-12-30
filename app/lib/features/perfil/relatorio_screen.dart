import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import 'domain/relatorio.dart';
import 'relatorio_dia.dart';

/// Relatorio: quanto da meta diária se fez hoje, como correu cada
/// disciplina e uma dica para amanhã. «Ver a semana» abre o Progresso.
class EcraRelatorio extends ConsumerWidget {
  const EcraRelatorio({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final relatorio = ref.watch(relatorioDiaProvider);
    return EcraPasso(
      titulo: 'Relatório do dia',
      onVoltar: () => context.voltarOuIr(Rotas.perfil),
      filhos: switch (relatorio) {
        AsyncData(:final value) => [
          ..._conteudo(context, value),
          const SizedBox(height: 16),
          const Spacer(),
        ],
        AsyncError() => [
          Expanded(
            child: ErroCarregar(
              onTentar: () => ref.invalidate(relatorioDiaProvider),
            ),
          ),
        ],
        _ => [const Expanded(child: ACarregar())],
      },
      rodape: Botao('Ver a semana', onTap: () => context.go(Rotas.progresso)),
    );
  }

  List<Widget> _conteudo(BuildContext context, RelatorioDia relatorio) => [
    const SizedBox(height: 8),
    _Meta(relatorio).entrar(context),
    for (final linha in relatorio.linhas)
      Padding(
        padding: const EdgeInsets.only(top: 10),
        child: _Linha(linha).entrar(context),
      ),
    const SizedBox(height: 14),
    Text(relatorio.dica, style: context.letra.corpo.copyWith(fontSize: 14)),
  ];
}

/// «HOJE CONCLUÍSTE 110% da tua meta diária».
class _Meta extends StatelessWidget {
  const _Meta(this.relatorio);

  final RelatorioDia relatorio;

  @override
  Widget build(BuildContext context) {
    return Cartao(
      sombra: Sombra.suave,
      padding: const EdgeInsets.all(20),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Os dois textos pequenos têm a linha de um texto de 16 (no HTML
            // estão dentro de um bloco de 16).
            Text(
              'HOJE CONCLUÍSTE',
              style: context.letra.pequena.copyWith(
                color: context.cores.textoSecundario,
                height: _linha16 / 12,
              ),
            ),
            Text(
              relatorio.textoPercentagem,
              style: context.letra.titulo.copyWith(
                fontSize: 64,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.04 * 64,
                color: context.cores.verde,
              ),
            ),
            Text(
              'da tua meta diária',
              style: context.letra.apoio.copyWith(
                fontSize: 14,
                height: _linha16 / 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// A altura de uma linha de texto de 16.
  static const _linha16 = 16 * Letra.alturaNormal;
}

/// Uma disciplina: a imagem, o nome, as perguntas e «Muito bem» ou
/// «Praticar mais» (em texto, não só pela cor).
class _Linha extends StatelessWidget {
  const _Linha(this.linha);

  final LinhaRelatorio linha;

  @override
  Widget build(BuildContext context) {
    final bom = linha.avaliacao == Avaliacao.muitoBem;
    return MergeSemantics(
      child: CartaoLinha(
        inicio: Imagem(linha.imagem, largura: 40, altura: 40),
        titulo: linha.nome,
        detalhe: linha.textoPerguntas,
        espacoDetalhe: 2,
        alturaMinima: 64,
        fim: Text(
          linha.avaliacao.texto,
          style: context.letra.contador.copyWith(
            color: bom ? context.cores.verde : context.cores.laranjaTexto,
          ),
        ),
      ),
    );
  }
}
