import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import 'data/repositorio_liga.dart';
import 'domain/classificacao.dart';
import 'widgets/linha_liga.dart';

/// Liga (aberta do Perfil, com a seta para voltar): a liga da semana, a
/// turma ou as turmas da escola. Na liga, os primeiros sobem: têm a seta e
/// a linha «Sobem para Diamante» fica a seguir ao último deles. O fluxo não
/// a desenha: usa os cartões brancos do Perfil.
class EcraLiga extends ConsumerStatefulWidget {
  const EcraLiga({super.key, this.inicial = Ambito.liga});

  /// A aba aberta ao chegar (a Turma, depois de entrar numa).
  final Ambito inicial;

  @override
  ConsumerState<EcraLiga> createState() => _EstadoLiga();
}

class _EstadoLiga extends ConsumerState<EcraLiga> {
  late var _ambito = widget.inicial;

  @override
  Widget build(BuildContext context) {
    final liga = ref.watch(ligaProvider);
    final lugares = ref.watch(classificacaoProvider(_ambito));
    final ecra = EcraPasso(
      titulo: 'Liga',
      onVoltar: () => context.voltarOuIr(Rotas.perfil),
      filhos: [
        const SizedBox(height: 8),
        Segmentos(
          escolhida: _ambito.index,
          opcoes: [for (final a in Ambito.values) Segmento(a.texto)],
          onEscolher: (i) => setState(() => _ambito = Ambito.values[i]),
        ),
        const SizedBox(height: 14),
        ...switch ((liga, lugares)) {
          (AsyncData(:final value), final lugares?) => _lista(value, lugares),
          (AsyncError(), _) => [
            Expanded(
              child: ErroCarregar(onTentar: () => ref.invalidate(ligaProvider)),
            ),
          ],
          _ => _esqueleto(),
        },
      ],
    );
    final aCarregar = !liga.hasError && (!liga.hasValue || lugares == null);
    return aCarregar ? ZonaEsqueleto(child: ecra) : ecra;
  }

  /// A carregar: o cartão da liga e as linhas, em cinzento.
  List<Widget> _esqueleto() => [
    if (_ambito == Ambito.liga) ...[
      const _EsqueletoCartaoLiga(),
      const SizedBox(height: 12),
    ],
    Cartao(
      sombra: Sombra.suave,
      padding: const EdgeInsets.all(6),
      child: Column(
        children: [
          for (var i = 0; i < _linhasEsqueleto; i++)
            EsqueletoLinhaLiga(indice: i, foto: _ambito != Ambito.escola),
        ],
      ),
    ),
  ];

  /// As que cabem num ecrã.
  static const _linhasEsqueleto = 8;

  List<Widget> _lista(Liga liga, List<Lugar> lugares) {
    final sobem = _ambito == Ambito.liga ? liga.sobem : 0;
    return [
      if (_ambito == Ambito.liga) ...[
        _CartaoLiga(liga).entrar(context),
        const SizedBox(height: 12),
      ],
      Cartao(
        // Outro âmbito entra outra vez.
        key: ValueKey(_ambito),
        sombra: Sombra.suave,
        padding: const EdgeInsets.all(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, lugar) in lugares.indexed) ...[
              LinhaLiga(
                lugar: i + 1,
                pessoa: lugar,
                nome: switch (_ambito) {
                  Ambito.escola when lugar.souEu =>
                    '${lugar.nome} (a tua turma)',
                  _ => lugar.texto,
                },
                sobe: i < sobem,
                foto: _ambito != Ambito.escola,
              ),
              if (i + 1 == sobem && i + 1 < lugares.length)
                LinhaSobem(liga: liga.ligaSeguinte),
            ],
          ],
        ),
      ).entrar(context, atraso: const Duration(milliseconds: 60)),
      if (_ambito == Ambito.turma) ...[
        const SizedBox(height: 14),
        Center(
          child: BotaoNaLinha(
            'Entrar noutra turma',
            onTap: () => context.push(Rotas.entrarTurma()),
          ),
        ),
      ],
      const SizedBox(height: 16),
    ];
  }
}

/// O escudo, «Liga Ouro» e «Termina em 3 dias. Os 5 primeiros sobem…».
class _CartaoLiga extends StatelessWidget {
  const _CartaoLiga(this.liga);

  final Liga liga;

  @override
  Widget build(BuildContext context) {
    return Cartao(
      sombra: Sombra.suave,
      padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
      child: MergeSemantics(
        child: Row(
          children: [
            const Imagem('ic_liga.png', largura: 64, altura: 64),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(liga.nome, style: context.letra.tituloCartao),
                  const SizedBox(height: 2),
                  Text(liga.resumo, style: context.letra.apoio),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// O [_CartaoLiga] a carregar: o escudo, o nome e a frase em cinzento.
class _EsqueletoCartaoLiga extends StatelessWidget {
  const _EsqueletoCartaoLiga();

  @override
  Widget build(BuildContext context) {
    return const Cartao(
      sombra: Sombra.suave,
      padding: EdgeInsets.fromLTRB(12, 12, 16, 12),
      child: Row(
        children: [
          Esqueleto.circulo(64),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Esqueleto.linha(largura: 110, altura: 18),
                SizedBox(height: 10),
                Esqueleto.linha(altura: 11),
                SizedBox(height: 6),
                Esqueleto.linha(largura: 120, altura: 11),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
