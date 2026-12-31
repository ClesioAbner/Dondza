import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import 'controlador_mundo.dart';
import 'domain/lugar.dart';
import 'domain/volta.dart';
import 'widgets/anel_zona.dart';
import 'widgets/cartao_lugar.dart';
import 'widgets/pilula_volta.dart';

/// As listas de lugares, um só ecrã com os separadores das zonas:
/// `6-mocambique-…` (Maputo, Sul, Centro, Norte, com o botão «Mapa») e
/// `7-mundo-…` (os quatro continentes). Por cima, o anel da zona e quanto
/// falta para o carimbo. O botão de baixo abre o primeiro por fazer.
class EcraListaLugares extends ConsumerStatefulWidget {
  const EcraListaLugares({super.key, required this.zona});

  /// O id da zona (`maputo`, `africa`), ou da secção (`mocambique`,
  /// `mundo`): aí abre na zona do lugar a seguir.
  final String zona;

  @override
  ConsumerState<EcraListaLugares> createState() => _EstadoLista();
}

class _EstadoLista extends ConsumerState<EcraListaLugares> {
  /// A altura da cabeça da zona (anel e margens) com a letra normal: o
  /// mosaico usa o resto para caber no ecrã.
  static const _alturaCabeca = 18.0 + 64 + 14;
  static const _folgaFundo = 12.0;

  /// O separador escolhido; `null` até se saber qual é o inicial.
  int? _separador;

  bool get _mocambique => switch (widget.zona) {
    'mocambique' => true,
    'mundo' => false,
    // As zonas do mundo têm o id do continente.
    final id => Etapa.deId(id) == null,
  };

  /// A zona pedida; numa secção, a do primeiro lugar por fazer.
  int _inicial(VoltaAoMundo volta, List<Zona> zonas) {
    final pedida = zonas.indexWhere((z) => z.id == widget.zona);
    if (pedida >= 0) return pedida;
    final porFazer = zonas.indexWhere((z) => volta.aSeguirNa(z) != null);
    return porFazer < 0 ? 0 : porFazer;
  }

  @override
  Widget build(BuildContext context) {
    final volta = ref.watch(voltaProvider);
    return Scaffold(
      backgroundColor: context.cores.fundo,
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
          _ => _esqueleto(context),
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
              style: context.letra.tituloAba.copyWith(fontSize: 28),
            ),
          ),
        ),
        if (_mocambique)
          PilulaVolta('Mapa', onTap: () => context.push(Rotas.mapaMundo)),
      ],
    ),
  );

  /// A carregar: o topo fica; as zonas, o anel, os lugares e o botão vão
  /// em cinzento.
  Widget _esqueleto(BuildContext context) {
    const espaco = 12.0;
    const altura = 112.0;
    const lugar = Esqueleto(altura: altura, raio: Raio.cartaoFoto);
    const par = Row(
      children: [
        Expanded(child: lugar),
        SizedBox(width: espaco),
        Expanded(child: lugar),
      ],
    );
    return ZonaEsqueleto(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _topo(context),
          const Padding(
            padding: EdgeInsets.fromLTRB(Margem.ecra, 4, Margem.ecra, 0),
            child: EsqueletoSegmentos(4),
          ),
          const Expanded(
            child: SingleChildScrollView(
              physics: NeverScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                Margem.ecra,
                18,
                Margem.ecra,
                _folgaFundo,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Esqueleto.circulo(64),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Esqueleto.linha(largura: 200, altura: 18),
                            SizedBox(height: 10),
                            Esqueleto.linha(largura: 150, altura: 12),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 14),
                  lugar,
                  SizedBox(height: espaco),
                  par,
                  SizedBox(height: espaco),
                  par,
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(Margem.ecra, 8, Margem.ecra, 16),
            child: Esqueleto.botao(),
          ),
        ],
      ),
    );
  }

  Widget _conteudo(VoltaAoMundo volta) {
    final zonas = volta.zonasEm(mocambique: _mocambique);
    if (zonas.isEmpty) {
      return Column(
        children: [
          _topo(context),
          const Expanded(child: SizedBox.shrink()),
        ],
      );
    }
    final separador = (_separador ??= _inicial(
      volta,
      zonas,
    )).clamp(0, zonas.length - 1);
    final zona = zonas[separador];
    final lugares = volta.lugaresDa(zona);
    final porFazer = volta.aSeguirNa(zona);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _topo(context),
        Padding(
          padding: const EdgeInsets.fromLTRB(Margem.ecra, 4, Margem.ecra, 0),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Raio.botao),
              boxShadow: Sombra.suave,
            ),
            child: Segmentos(
              opcoes: [for (final z in zonas) Segmento(z.nome)],
              escolhida: separador,
              tamanhoLetra: 16,
              onEscolher: (i) => setState(() => _separador = i),
            ),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, limites) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                Margem.ecra - 6,
                0,
                Margem.ecra - 6,
                _folgaFundo,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(6, 18, 6, 14),
                    child: CabecaZona(volta: volta, zona: zona),
                  ),
                  _Mosaico(
                    lugares: lugares,
                    aSeguir: volta.aSeguir,
                    volta: volta,
                    espaco: limites.maxHeight - _alturaCabeca - _folgaFundo,
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Margem.ecra, 8, Margem.ecra, 16),
          child: porFazer == null
              ? Botao(
                  'Ver o passaporte',
                  onTap: () => context.push(Rotas.passaporte),
                )
              : Botao(
                  volta.certasNa(zona) > 0 ? 'Continuar' : 'Começar',
                  onTap: () => context.push(Rotas.lugar(porFazer.id)),
                ),
        ),
      ],
    );
  }
}

/// O anel da zona e quanto falta para o carimbo.
class CabecaZona extends StatelessWidget {
  const CabecaZona({super.key, required this.volta, required this.zona});

  final VoltaAoMundo volta;
  final Zona zona;

  @override
  Widget build(BuildContext context) {
    final lugares = volta.lugaresDa(zona).length;
    final feitos = volta.feitosNa(zona);
    final faltam = lugares - feitos;
    final certas = volta.certasNa(zona);
    final perguntas = volta.perguntasDa(zona);
    final titulo = switch (faltam) {
      0 => 'Já conheces ${zona.nome}.',
      _ when feitos == 0 => '$lugares lugares, um carimbo',
      1 => 'Falta 1 lugar para o carimbo',
      _ => 'Faltam $faltam lugares para o carimbo',
    };
    return MergeSemantics(
      child: Row(
        children: [
          AnelZona(zona: zona.id, lugares: lugares, feitos: feitos),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: context.letra.destaque.copyWith(
                    fontSize: 19,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$certas de $perguntas perguntas certas',
                  style: context.letra.corpo.copyWith(
                    fontSize: 16.5,
                    color: context.cores.textoSecundario,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// O mosaico dos lugares: o primeiro em largo; depois, dois a dois, ou
/// três (dois um por cima do outro e um alto à direita) quando sobra um
/// número ímpar. As linhas dividem o [espaco] entre si, para o mosaico
/// caber no ecrã; num ecrã pequeno ou com letra grande, desliza.
class _Mosaico extends StatelessWidget {
  const _Mosaico({
    required this.lugares,
    required this.aSeguir,
    required this.volta,
    required this.espaco,
  });

  final List<Lugar> lugares;
  final Lugar? aSeguir;
  final VoltaAoMundo volta;
  final double espaco;

  /// A altura de uma linha (fotografia e margem) fica entre estes dois
  /// valores.
  static const _minimo = 150.0;
  static const _maximo = 212.0;

  /// Quantas alturas de linha ocupa o mosaico: o largo, cada par e cada
  /// lugar sozinho valem uma; o grupo de três vale duas.
  int get _linhas => lugares.isEmpty ? 0 : 1 + lugares.length ~/ 2;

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
    // Com letra grande, os cartões crescem e o mosaico desliza.
    final minimo = MediaQuery.textScalerOf(context).scale(_minimo);
    final linha = _linhas == 0
        ? _maximo
        : (espaco / _linhas).clamp(minimo, math.max(minimo, _maximo));
    // As fotografias: uma linha, ou duas no alto do grupo de três.
    final foto = linha - CartaoLugar.margem;
    final fotoAlta = 2 * linha - CartaoLugar.margem;
    final linhas = <Widget>[];
    var i = 0;
    if (lugares.isNotEmpty) {
      linhas.add(_cartao(context, lugares[i++], foto));
    }
    while (i < lugares.length) {
      final resto = lugares.length - i;
      if (resto == 1) {
        linhas.add(_cartao(context, lugares[i++], foto));
      } else if (resto.isOdd) {
        // Três: dois um por cima do outro e um alto à direita.
        final [cima, comprido, deBaixo] = lugares.sublist(i, i + 3);
        i += 3;
        linhas.add(
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    _cartao(context, cima, foto),
                    _cartao(context, deBaixo, foto),
                  ],
                ),
              ),
              Expanded(child: _cartao(context, comprido, fotoAlta)),
            ],
          ),
        );
      } else {
        linhas.add(
          Row(
            children: [
              Expanded(child: _cartao(context, lugares[i], foto)),
              Expanded(child: _cartao(context, lugares[i + 1], foto)),
            ],
          ),
        );
        i += 2;
      }
    }
    return Column(children: linhas);
  }
}
