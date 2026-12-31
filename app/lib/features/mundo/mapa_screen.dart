import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import '../progresso/data/repositorio_mapa.dart';
import '../progresso/domain/mapa_mocambique.dart';
import 'controlador_mundo.dart';
import 'domain/lugar.dart';
import 'domain/marcas.dart';
import 'domain/volta.dart';
import 'widgets/mapa_marcas.dart';

/// O mapa de Moçambique da Volta ao mundo (`8-mapa-lugares`, `-linguas`,
/// `-historia`), aberto pelo botão «Mapa» da lista. Três separadores; o
/// cartão de baixo mostra a marca escolhida.
class EcraMapa extends ConsumerStatefulWidget {
  const EcraMapa({super.key});

  @override
  ConsumerState<EcraMapa> createState() => _EstadoMapa();
}

enum _Vista { lugares, linguas, historia }

class _EstadoMapa extends ConsumerState<EcraMapa> {
  var _vista = _Vista.lugares;

  /// A marca escolhida em cada separador (`null`: a de omissão).
  final _escolhida = <_Vista, int>{};

  @override
  Widget build(BuildContext context) {
    final mapa = ref.watch(mapaMocambiqueProvider);
    final volta = ref.watch(voltaProvider);
    final marcas = ref.watch(linguasHistoriaProvider);
    final pronto = (mapa.value, volta.value, marcas.value);
    final erro = mapa.hasError || volta.hasError || marcas.hasError;
    final aCarregar =
        pronto.$1 == null || pronto.$2 == null || pronto.$3 == null;
    final aCarregarSemErro = aCarregar && !erro;

    final ecra = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Topo(
          contagem: _vista == _Vista.lugares ? _contagem(volta.value) : null,
          aCarregar: aCarregarSemErro && _vista == _Vista.lugares,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Margem.ecra, 4, Margem.ecra, 8),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Raio.botao),
              boxShadow: Sombra.suave,
            ),
            child: Segmentos(
              opcoes: const [
                Segmento('Lugares'),
                Segmento('Línguas'),
                Segmento('História'),
              ],
              escolhida: _vista.index,
              tamanhoLetra: 16,
              onEscolher: (i) => setState(() => _vista = _Vista.values[i]),
            ),
          ),
        ),
        Expanded(
          child: switch (pronto) {
            (final m?, final v?, final lh?) => _corpo(m, v, lh),
            _ when erro => ErroCarregar(
              onTentar: () {
                ref
                  ..invalidate(mapaMocambiqueProvider)
                  ..invalidate(voltaProvider)
                  ..invalidate(linguasHistoriaProvider);
              },
            ),
            _ => const _Esqueleto(),
          },
        ),
      ],
    );

    return Scaffold(
      backgroundColor: context.cores.mar.last,
      body: SafeArea(
        child: aCarregarSemErro ? ZonaEsqueleto(child: ecra) : ecra,
      ),
    );
  }

  Widget _corpo(MapaMocambique mapa, VoltaAoMundo volta, LinguasHistoria lh) {
    final (marcas, inicial) = switch (_vista) {
      _Vista.lugares => _marcasLugares(volta),
      _Vista.linguas => (
        [for (final l in lh.linguas) MarcaMapa(nome: l.nome, ponto: l.ponto)],
        _primeiraComPalavra(lh.linguas),
      ),
      _Vista.historia => (
        [
          for (final m in lh.historia)
            MarcaMapa(nome: m.rotulo, ponto: m.ponto),
        ],
        lh.historia.length - 1,
      ),
    };
    final escolhida = (_escolhida[_vista] ?? inicial).clamp(
      0,
      marcas.length - 1,
    );
    void escolher(int i) => setState(() => _escolhida[_vista] = i);

    final cartao = switch (_vista) {
      _Vista.lugares => _CartaoLugar(
        lugares: _grupos(volta)[escolhida].lugares,
        volta: volta,
      ),
      _Vista.linguas => _CartaoLingua(lh.linguas[escolhida]),
      _Vista.historia => _CartaoMarco(
        lh.historia[escolhida],
        onSeguinte: () => escolher((escolhida + 1) % marcas.length),
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Margem.ecra, 8, Margem.ecra, 8),
            child: MapaMarcas(
              key: ValueKey(_vista),
              mapa: mapa,
              marcas: marcas,
              escolhida: escolhida,
              onEscolher: escolher,
              comNomes: _vista != _Vista.lugares,
              rotulo: (i) => [
                marcas[i].nome,
                if (_vista == _Vista.lugares)
                  marcas[i].feita ? 'feito' : 'por fazer',
              ].join(', '),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: cartao,
        ),
      ],
    );
  }

  /// «4 de 18 lugares», no separador dos lugares.
  static String? _contagem(VoltaAoMundo? volta) => volta == null
      ? null
      : '${volta.feitosEm(Etapa.mocambique)} de '
            '${volta.daEtapa(Etapa.mocambique).length} lugares';

  /// Começa numa língua com «obrigado» confirmado, se houver.
  static int _primeiraComPalavra(List<Lingua> linguas) {
    final i = linguas.indexWhere((l) => l.obrigado != null);
    return i < 0 ? 0 : i;
  }

  /// Os lugares de Moçambique como pontos: os cinco da cidade de Maputo
  /// num só. Começa no do lugar a seguir.
  (List<MarcaMapa>, int) _marcasLugares(VoltaAoMundo volta) {
    final grupos = _grupos(volta);
    final aSeguir = volta.aSeguir;
    final inicial = grupos.indexWhere(
      (g) => g.lugares.any((l) => l.id == aSeguir?.id),
    );
    return (
      [
        for (final g in grupos)
          MarcaMapa(
            nome: g.nome,
            ponto: g.ponto,
            feita: g.lugares.every(volta.feito),
            foto: g.lugares.any(volta.feito) ? g.lugares.first.foto : null,
            contagem: g.lugares.where(volta.feito).length,
            aSeguir: g.lugares.any((l) => l.id == aSeguir?.id),
          ),
      ],
      inicial < 0 ? 0 : inicial,
    );
  }

  List<({String nome, Offset ponto, List<Lugar> lugares})> _grupos(
    VoltaAoMundo volta,
  ) {
    final lugares = volta.daEtapa(Etapa.mocambique);
    final cidade = [
      for (final l in lugares)
        if (l.onde == Carimbos.provincias.first) l,
    ];
    final grupos = <({String nome, Offset ponto, List<Lugar> lugares})>[];
    var cidadeFeita = false;
    for (final lugar in lugares) {
      if (cidade.contains(lugar)) {
        if (cidadeFeita) continue;
        cidadeFeita = true;
        final lon = cidade.map((l) => l.lon).reduce((a, b) => a + b);
        final lat = cidade.map((l) => l.lat).reduce((a, b) => a + b);
        grupos.add((
          nome: 'Maputo',
          ponto: pontoNoMapa(lon / cidade.length, lat / cidade.length),
          lugares: cidade,
        ));
      } else {
        grupos.add((
          nome: _curto(lugar.nome),
          ponto: pontoNoMapa(lugar.lon, lugar.lat),
          lugares: [lugar],
        ));
      }
    }
    return grupos;
  }

  /// No mapa, os nomes vão curtos: «Ilha do Ibo» → «Ibo», «Praia do
  /// Tofo» → «Tofo».
  static String _curto(String nome) {
    for (final prefixo in _prefixos) {
      if (nome.startsWith(prefixo)) return nome.substring(prefixo.length);
    }
    return nome;
  }

  static const _prefixos = ['Ilha do ', 'Praia do ', 'Parque da ', 'Chá do '];
}

/// O mapa a carregar: o país e o cartão «A seguir» em cinzento. O país vai
/// no tom de realce, para se ver no mar. A [ZonaEsqueleto] é a do ecrã.
class _Esqueleto extends StatelessWidget {
  const _Esqueleto();

  /// Moçambique é alto e estreito.
  static const _proporcaoMapa = 0.6;

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(Margem.ecra, 8, Margem.ecra, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: _proporcaoMapa,
                child: Esqueleto(
                  altura: double.infinity,
                  raio: Raio.cartaoGrande,
                  realce: true,
                ),
              ),
            ),
          ),
          SizedBox(height: 16),
          EsqueletoCartaoLinha(inicio: 56, alturaMinima: 76),
        ],
      ),
    );
  }
}

/// A seta, «Moçambique» e, à direita, quantos lugares estão feitos (nos
/// lugares; em cinzento enquanto carregam) ou a bandeira.
class _Topo extends StatelessWidget {
  const _Topo({required this.contagem, required this.aCarregar});

  final String? contagem;
  final bool aCarregar;

  @override
  Widget build(BuildContext context) {
    return Padding(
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
                Etapa.mocambique.nome,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.letra.tituloAba.copyWith(fontSize: 28),
              ),
            ),
          ),
          if (aCarregar)
            // No mar, a linha vai no tom de realce para se ver.
            const Esqueleto(largura: 112, altura: 16, raio: 8, realce: true)
          else if (contagem case final contagem?)
            Text(
              contagem,
              style: context.letra.tituloCartao.copyWith(
                fontWeight: FontWeight.w800,
                color: context.cores.textoSecundario,
              ),
            )
          else
            const Bandeira('mz', largura: 44, altura: 30),
        ],
      ),
    );
  }
}

/// O lugar escolhido: a miniatura, o estado, o nome e onde fica. Abre-o.
class _CartaoLugar extends StatelessWidget {
  const _CartaoLugar({required this.lugares, required this.volta});

  /// Um, ou os cinco da cidade de Maputo.
  final List<Lugar> lugares;
  final VoltaAoMundo volta;

  @override
  Widget build(BuildContext context) {
    final lugar = lugares.firstWhere(
      (l) => !volta.feito(l),
      orElse: () => lugares.first,
    );
    final estado = lugar.id == volta.aSeguir?.id
        ? 'A seguir'
        : volta.feito(lugar)
        ? 'Feito'
        : 'Por fazer';
    return Cartao(
      onTap: () => context.push(Rotas.lugar(lugar.id)),
      rotulo: '$estado: ${lugar.nome}, ${lugar.onde}',
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(Raio.campo),
            child: Imagem(
              lugar.foto,
              largura: 92,
              altura: 76,
              ajuste: BoxFit.cover,
              reduzir: true,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  estado,
                  style: context.letra.corpo.copyWith(
                    color: context.cores.textoSecundario,
                  ),
                ),
                Text(
                  lugar.nome,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.letra.tituloAba.copyWith(fontSize: 20),
                ),
                Text(
                  lugar.onde,
                  style: context.letra.corpo.copyWith(
                    color: context.cores.textoSecundario,
                  ),
                ),
              ],
            ),
          ),
          Icone(Icones.seguinte, cor: context.cores.texto),
        ],
      ),
    );
  }
}

/// A língua escolhida: «Obrigado, em …» e a palavra, se um falante a
/// confirmou; se não, só o nome.
class _CartaoLingua extends StatelessWidget {
  const _CartaoLingua(this.lingua);

  final Lingua lingua;

  @override
  Widget build(BuildContext context) {
    final obrigado = lingua.obrigado;
    return Cartao(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (obrigado != null) ...[
              Text(
                'Obrigado, em ${lingua.nome}',
                style: context.letra.corpo.copyWith(
                  color: context.cores.textoSecundario,
                ),
              ),
              Text(
                obrigado,
                style: context.letra.tituloAba.copyWith(fontSize: 30),
              ),
            ] else
              Text(
                lingua.nome,
                style: context.letra.tituloAba.copyWith(fontSize: 30),
              ),
          ],
        ),
      ),
    );
  }
}

/// O marco escolhido, com o Dondo a festejar; a seta passa ao seguinte.
class _CartaoMarco extends StatelessWidget {
  const _CartaoMarco(this.marco, {required this.onSeguinte});

  final Marco marco;
  final VoidCallback onSeguinte;

  @override
  Widget build(BuildContext context) {
    return Cartao(
      onTap: onSeguinte,
      rotulo: '${marco.ano}, ${marco.lugar}. ${marco.texto} Ver o seguinte',
      padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
      child: Row(
        children: [
          const Imagem(
            'dondo3d/dondo3d_festa.png',
            largura: 82,
            altura: 82,
            reduzir: true,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${marco.ano}',
                  style: context.letra.tituloAba.copyWith(fontSize: 22),
                ),
                Text(
                  marco.texto,
                  style: context.letra.corpo.copyWith(
                    color: context.cores.textoSecundario,
                  ),
                ),
              ],
            ),
          ),
          Icone(Icones.seguinte, cor: context.cores.texto),
        ],
      ),
    );
  }
}
