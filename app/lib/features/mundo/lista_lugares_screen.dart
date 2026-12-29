import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import 'controlador_mundo.dart';
import 'domain/lugar.dart';
import 'domain/volta.dart';
import 'widgets/cartao_lugar.dart';

/// As listas de lugares, um só ecrã com quatro separadores:
/// `6-mocambique-…` (Maputo, Sul, Centro, Norte, com o botão «Mapa») e
/// `7-mundo-…` (os quatro continentes). Abre no separador do lugar a
/// seguir. O botão de baixo abre o primeiro por fazer do separador.
class EcraListaLugares extends ConsumerStatefulWidget {
  const EcraListaLugares({super.key, required this.etapa});

  final Etapa etapa;

  @override
  ConsumerState<EcraListaLugares> createState() => _EstadoLista();
}

class _EstadoLista extends ConsumerState<EcraListaLugares> {
  /// O separador escolhido; `null` até se saber qual é o do lugar a seguir.
  int? _separador;

  bool get _mocambique => widget.etapa == Etapa.mocambique;

  List<String> get _nomes => _mocambique
      ? Etapa.zonasMocambique
      : [for (final etapa in Etapa.mundo) etapa.nome];

  List<Lugar> _doSeparador(VoltaAoMundo volta, int i) => _mocambique
      ? [
          for (final lugar in volta.daEtapa(Etapa.mocambique))
            if (lugar.zona == Etapa.zonasMocambique[i]) lugar,
        ]
      : volta.daEtapa(Etapa.mundo[i]);

  /// O separador do primeiro lugar por fazer; no mundo, o continente
  /// pedido.
  int _inicial(VoltaAoMundo volta) {
    if (!_mocambique) return Etapa.mundo.indexOf(widget.etapa);
    for (var i = 0; i < _nomes.length; i++) {
      if (_doSeparador(volta, i).any((l) => !volta.feito(l))) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final volta = ref.watch(voltaProvider);
    return Scaffold(
      backgroundColor: Cor.fundo,
      body: SafeArea(
        child: switch (volta) {
          AsyncValue(:final value?) => _conteudo(value),
          AsyncError() => Column(
            children: [
              _topo(context),
              Expanded(
                child: ErroCarregar(
                  onTentar: () => ref.invalidate(voltaProvider),
                ),
              ),
            ],
          ),
          _ => const ACarregar(),
        },
      ),
    );
  }

  Widget _topo(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      Margem.ecra - Topo.recuo,
      8,
      Margem.ecra,
      8,
    ),
    child: Row(
      children: [
        BotaoIcone(
          icone: Icones.voltar,
          rotulo: 'Voltar',
          onTap: () => context.voltarOuIr(Rotas.mundo),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              _mocambique ? Etapa.mocambique.nome : 'Resto do mundo',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Letra.tituloAba.copyWith(fontSize: 28),
            ),
          ),
        ),
        if (_mocambique)
          Tocavel(
            onTap: () => context.push(Rotas.mapaMundo),
            rotulo: 'Mapa',
            child: Container(
              height: Altura.toque,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: CorExtra.branco,
                borderRadius: BorderRadius.circular(Raio.cartao),
                boxShadow: Sombra.suave,
              ),
              child: Text(
                'Mapa',
                style: Letra.botao.copyWith(color: Cor.verde),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _conteudo(VoltaAoMundo volta) {
    final separador = _separador ??= _inicial(volta);
    final lugares = _doSeparador(volta, separador);
    final aSeguir = volta.aSeguir;
    final porFazer = lugares.where((l) => !volta.feito(l)).firstOrNull;
    // Em Moçambique a viagem já começou com o primeiro lugar feito; no
    // mundo, conta cada continente.
    final algumFeito = _mocambique
        ? volta.feitosEm(Etapa.mocambique) > 0
        : lugares.any(volta.feito);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _topo(context),
        Padding(
          padding: const EdgeInsets.fromLTRB(Margem.ecra, 4, Margem.ecra, 12),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Raio.botao),
              boxShadow: Sombra.suave,
            ),
            child: Segmentos(
              opcoes: [for (final nome in _nomes) Segmento(nome)],
              escolhida: separador,
              tamanhoLetra: 16,
              onEscolher: (i) => setState(() => _separador = i),
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              Margem.ecra - 6,
              0,
              Margem.ecra - 6,
              12,
            ),
            child: _Mosaico(lugares: lugares, aSeguir: aSeguir, volta: volta),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Margem.ecra, 8, Margem.ecra, 16),
          child: porFazer == null
              ? Botao(
                  'Ver o passaporte',
                  relevo: true,
                  onTap: () => context.push(Rotas.passaporte),
                )
              : Botao(
                  algumFeito ? 'Continuar' : 'Começar',
                  relevo: true,
                  onTap: () => context.push(Rotas.lugar(porFazer.id)),
                ),
        ),
      ],
    );
  }
}

/// O mosaico dos lugares: o primeiro em largo, depois um alto à esquerda
/// com dois por baixo um do outro à direita; o que sobra vai em largo ou
/// lado a lado.
class _Mosaico extends StatelessWidget {
  const _Mosaico({
    required this.lugares,
    required this.aSeguir,
    required this.volta,
  });

  final List<Lugar> lugares;
  final Lugar? aSeguir;
  final VoltaAoMundo volta;

  static const _largo = 212.0;
  static const _alto = 354.0;
  static const _baixo = 171.0;

  Widget _cartao(BuildContext context, Lugar lugar, double altura) =>
      CartaoLugar(
        lugar: lugar,
        altura: altura,
        aSeguir: lugar.id == aSeguir?.id,
        feito: volta.feito(lugar),
        onTap: () => context.push(Rotas.lugar(lugar.id)),
      );

  @override
  Widget build(BuildContext context) {
    final linhas = <Widget>[];
    var i = 0;
    if (lugares.isNotEmpty) {
      linhas.add(_cartao(context, lugares[i++], _largo));
    }
    while (lugares.length - i >= 3) {
      final [alto, cima, baixo] = lugares.sublist(i, i + 3);
      i += 3;
      linhas.add(
        Row(
          children: [
            Expanded(child: _cartao(context, alto, _alto)),
            Expanded(
              child: Column(
                children: [
                  _cartao(context, cima, _baixo),
                  _cartao(context, baixo, _baixo),
                ],
              ),
            ),
          ],
        ),
      );
    }
    if (lugares.length - i == 2) {
      linhas.add(
        Row(
          children: [
            Expanded(child: _cartao(context, lugares[i], _baixo)),
            Expanded(child: _cartao(context, lugares[i + 1], _baixo)),
          ],
        ),
      );
    } else if (lugares.length - i == 1) {
      linhas.add(_cartao(context, lugares[i], _largo));
    }
    return Column(children: linhas);
  }
}
