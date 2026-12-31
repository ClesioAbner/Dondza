import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import '../mundo/controlador_mundo.dart';
import '../mundo/data/repositorio_mundo.dart';

/// Créditos das fotografias (Privacidade e dados): o autor e a licença de
/// cada fotografia de um lugar real. As CC BY e CC BY-SA obrigam a isto.
class EcraCreditos extends ConsumerWidget {
  const EcraCreditos({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final creditos = ref.watch(creditosProvider);
    final ecra = EcraPasso(
      titulo: 'Créditos das fotografias',
      onVoltar: () => context.voltarOuIr(Rotas.privacidade),
      filhos: [
        switch (creditos) {
          AsyncData(:final value) => _Lista(value),
          AsyncError() => Expanded(
            child: ErroCarregar(
              onTentar: () => ref.invalidate(creditosProvider),
            ),
          ),
          _ => const _Lista(null),
        },
      ],
    );
    return creditos is AsyncLoading ? ZonaEsqueleto(child: ecra) : ecra;
  }
}

/// A nota de cima e um cartão com uma linha por fotografia.
class _Lista extends StatelessWidget {
  const _Lista(this.creditos);

  /// `null`: a carregar (as linhas em cinzento).
  final List<CreditoFoto>? creditos;

  /// As linhas em cinzento, as que cabem num ecrã.
  static const _linhasEsqueleto = 9;

  @override
  Widget build(BuildContext context) {
    final creditos = this.creditos;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Text(
          'As fotografias dos lugares são reais e só se cortam, nunca se '
          'alteram. Obrigado a quem as tirou.',
          style: context.letra.corpo.copyWith(
            color: context.cores.textoSecundario,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 16),
        Cartao(
          sombra: Sombra.suave,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (creditos == null)
                for (var i = 0; i < _linhasEsqueleto; i++) ...[
                  if (i > 0) Divider(height: 1, color: context.cores.linha),
                  _EsqueletoLinha(i),
                ]
              else
                for (final (i, credito) in creditos.indexed) ...[
                  if (i > 0) Divider(height: 1, color: context.cores.linha),
                  MergeSemantics(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(credito.lugar, style: context.letra.botao),
                          const SizedBox(height: 2),
                          Text(
                            credito.credito,
                            style: context.letra.apoio.copyWith(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

/// Uma linha a carregar: o lugar e o autor em cinzento.
class _EsqueletoLinha extends StatelessWidget {
  const _EsqueletoLinha(this.indice);

  final int indice;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Esqueleto.linha(largura: Esqueleto.larguraDe(indice), altura: 15),
          const SizedBox(height: 8),
          Esqueleto.linha(largura: Esqueleto.larguraDe(indice + 2), altura: 12),
        ],
      ),
    );
  }
}
