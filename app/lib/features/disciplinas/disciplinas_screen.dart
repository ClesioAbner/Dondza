import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import '../caminho/data/repositorio_passos.dart';
import '../mundo/widgets/cartao_volta.dart';
import 'controlador_cadernos.dart';
import 'data/repositorio_quiz.dart';
import 'domain/caderno.dart';

/// Disciplinas (`2-disciplinas`): o título fixo em cima e a lista das 13,
/// primeiro as já começadas (as mais usadas antes). Tocar numa abre sempre
/// o caminho dela.
class EcraDisciplinas extends ConsumerWidget {
  const EcraDisciplinas({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cadernos = ref.watch(cadernosProvider);
    return Scaffold(
      backgroundColor: context.cores.fundo,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Margem.abas),
              child: Topo(
                titulo: 'Disciplinas',
                grande: true,
                onVoltar: () => context.voltarOuIr(Rotas.inicio),
              ),
            ),
            Expanded(
              child: switch (cadernos) {
                AsyncValue(:final value?) => _Lista(ordenar(value)),
                AsyncError() => ErroCarregar(
                  onTentar: () => ref.invalidate(disciplinasProvider),
                ),
                _ => const _Esqueleto(),
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Primeiro as começadas, da mais usada para a menos; depois as outras,
  /// pela ordem do catálogo.
  static List<Caderno> ordenar(List<Caderno> cadernos) {
    final comecados = [
      for (final c in cadernos)
        if (c.comecado) c,
    ];
    // `sort` não garante a ordem dos empates: desempata pelo catálogo.
    comecados.sort((a, b) {
      final porUso = b.usos.compareTo(a.usos);
      return porUso != 0
          ? porUso
          : cadernos.indexOf(a).compareTo(cadernos.indexOf(b));
    });
    return [
      ...comecados,
      for (final c in cadernos)
        if (!c.comecado) c,
    ];
  }
}

class _Lista extends ConsumerWidget {
  const _Lista(this.cadernos);

  final List<Caderno> cadernos;

  static const margens = EdgeInsets.fromLTRB(Margem.abas, 4, Margem.abas, 24);
  static const entreVoltaELista = 14.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final regras = ref.watch(regrasPassosProvider).value;
    return SingleChildScrollView(
      padding: margens,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Pedido do utilizador: a Volta ao mundo fica por cima das
          // disciplinas, mesmo antes da fase 2.
          const CartaoVolta(),
          const SizedBox(height: entreVoltaELista),
          ListaDondza(
            linhas: [
              for (final caderno in cadernos)
                LinhaLista(
                  titulo: caderno.nome,
                  icone: Imagem(
                    caderno.disciplina.capa,
                    largura: ListaDondza.tamanhoIconeOmissao,
                    altura: ListaDondza.tamanhoIconeOmissao,
                  ),
                  direita: _direita(
                    caderno,
                    maisEmBreve: () {
                      final conteudo = ref
                          .watch(conteudoProvider(caderno.id))
                          .value;
                      return regras != null &&
                          conteudo != null &&
                          !conteudo.escrito(caderno.caminho.nivel, regras);
                    },
                  ),
                  onTap: () => context.push(Rotas.caminho(caderno.id)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// «Feita», «Mais em breve» (acabou o que está escrito) ou o passo em
  /// curso («3 de 5»). Nada se ainda não começou.
  static String? _direita(
    Caderno caderno, {
    required bool Function() maisEmBreve,
  }) {
    if (caderno.caminho.terminado) return 'Feita';
    if (!caderno.comecado) return null;
    if (caderno.caminho.comecado && maisEmBreve()) return 'Mais em breve';
    return caderno.textoLicao;
  }
}

/// A lista a carregar: a Volta ao mundo, que não depende dos dados, e as
/// linhas das disciplinas em cinzento.
class _Esqueleto extends StatelessWidget {
  const _Esqueleto();

  /// As que cabem num ecrã; as outras ficariam por baixo.
  static const _linhas = 10;

  @override
  Widget build(BuildContext context) {
    return const ZonaEsqueleto(
      child: SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        padding: _Lista.margens,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CartaoVolta(),
            SizedBox(height: _Lista.entreVoltaELista),
            EsqueletoLista(linhas: _linhas),
          ],
        ),
      ),
    );
  }
}
