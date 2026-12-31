import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import 'data/repositorio_numeros.dart';
import 'domain/numeros_perfil.dart';
import 'widgets/grelha_medalhas.dart';

/// Medalhas («Ver todas» no Perfil): quantas já ganhou, as ganhas e as que
/// faltam, cada uma com o que é preciso fazer. O fluxo não a desenha: usa
/// os cartões brancos do Perfil.
class EcraMedalhas extends ConsumerWidget {
  const EcraMedalhas({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void voltar() => context.voltarOuIr(Rotas.perfil);
    return switch (ref.watch(numerosPerfilProvider)) {
      AsyncData(:final value) => EcraPasso(
        titulo: 'Medalhas',
        onVoltar: voltar,
        filhos: _conteudo(context, value),
      ),
      AsyncError() => EcraPasso(
        titulo: 'Medalhas',
        onVoltar: voltar,
        filhos: [
          Expanded(
            child: ErroCarregar(
              onTentar: () => ref.invalidate(numerosPerfilProvider),
            ),
          ),
        ],
      ),
      // A carregar: a contagem e uma grelha, em cinzento.
      _ => ZonaEsqueleto(
        child: EcraPasso(
          titulo: 'Medalhas',
          onVoltar: voltar,
          filhos: const [
            SizedBox(height: 8),
            _EsqueletoContagem(),
            SizedBox(height: 18),
            Padding(
              padding: EdgeInsets.only(left: 4, bottom: 10),
              child: Esqueleto.linha(largura: 80, altura: 16),
            ),
            EsqueletoGrelhaMedalhas(linhas: 3),
          ],
        ),
      ),
    };
  }

  List<Widget> _conteudo(BuildContext context, NumerosPerfil numeros) {
    final ganhas = numeros.ganhas;
    final porGanhar = numeros.porGanhar;
    return [
      const SizedBox(height: 8),
      _Contagem(
        ganhas: ganhas.length,
        total: numeros.medalhas.length,
      ).entrar(context),
      if (ganhas.isNotEmpty) ...[
        const SizedBox(height: 18),
        const TituloGrupo('Ganhas'),
        GrelhaMedalhas(ganhas).entrar(context, atraso: _atraso),
      ],
      if (porGanhar.isNotEmpty) ...[
        const SizedBox(height: 18),
        const TituloGrupo('Por ganhar'),
        GrelhaMedalhas(porGanhar).entrar(context, atraso: _atraso * 2),
      ],
      const SizedBox(height: 16),
    ];
  }

  static const _atraso = Duration(milliseconds: 60);
}

/// «4 de 9 medalhas» e a barra verde.
class _Contagem extends StatelessWidget {
  const _Contagem({required this.ganhas, required this.total});

  final int ganhas;
  final int total;

  @override
  Widget build(BuildContext context) {
    final texto = '$ganhas de $total medalhas';
    return Cartao(
      sombra: Sombra.suave,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$ganhas',
                  style: context.letra.titulo.copyWith(
                    color: context.cores.verdeEscuro,
                  ),
                ),
                TextSpan(
                  text: ' de $total medalhas',
                  style: context.letra.apoio,
                ),
              ],
            ),
            semanticsLabel: texto,
          ),
          const SizedBox(height: 12),
          BarraProgresso(
            valor: total == 0 ? 0 : ganhas / total,
            rotulo: texto,
            altura: 8,
          ),
        ],
      ),
    );
  }
}

/// A [_Contagem] a carregar: o número e a barra em cinzento.
class _EsqueletoContagem extends StatelessWidget {
  const _EsqueletoContagem();

  @override
  Widget build(BuildContext context) {
    return const Cartao(
      sombra: Sombra.suave,
      padding: EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Esqueleto.linha(largura: 130, altura: 24),
          SizedBox(height: 14),
          Esqueleto.linha(altura: 8),
        ],
      ),
    );
  }
}
