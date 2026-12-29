import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/rotas.dart';
import '../../../design/design.dart';
import '../domain/lugar.dart';
import '../domain/volta.dart';
import 'carimbo.dart';

/// O fim das 5 perguntas de um lugar (`9-volta-ao-mundo/5-carimbado`).
///
/// Com 3 certas ou mais: «Carimbado!», o carimbo, o Dondo a festejar, a
/// barra da etapa e o lugar a seguir; «Continuar» abre-o logo. Com menos,
/// o Dondo anima e o botão é «Ver o lugar outra vez»: nada se perde.
class Carimbado extends StatelessWidget {
  const Carimbado({
    super.key,
    required this.lugar,
    required this.certas,
    required this.total,
    required this.volta,
  });

  final Lugar lugar;
  final int certas;
  final int total;

  /// A volta já com este resultado guardado.
  final VoltaAoMundo volta;

  bool get _ganhou => certas >= VoltaAoMundo.certasParaCarimbo;

  /// A foto acaba a 306 do cimo; o carimbo e o Dondo ficam meio por cima.
  static const _alturaFoto = 306.0;
  static const _carimbo = 172.0;
  static const _dondo = 190.0;

  static final _titulo = Letra.tituloAba.copyWith(
    fontSize: 44,
    height: 1.05,
    letterSpacing: -1.5,
  );

  @override
  Widget build(BuildContext context) {
    final seguinte = volta.aSeguir;
    final etapa = lugar.etapa;
    final feitos = volta.feitosEm(etapa);
    final daEtapa = volta.daEtapa(etapa).length;
    final cimo = MediaQuery.paddingOf(context).top;
    final onde = Carimbos.comDe(lugar.onde);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Cor.fundo,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Cabeca(lugar: lugar, ganhou: _ganhou, cimo: cimo),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Margem.ecra,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Semantics(
                            header: true,
                            liveRegion: true,
                            child: Text(
                              _ganhou ? 'Carimbado!' : 'Quase!',
                              style: _titulo,
                            ),
                          ).entrar(context),
                          const SizedBox(height: 10),
                          Text(
                            _ganhou
                                ? 'Acertaste $certas de $total. O carimbo '
                                      '$onde já está no teu passaporte.'
                                : 'Acertaste $certas de $total. Precisas de '
                                      '${VoltaAoMundo.certasParaCarimbo} para '
                                      'o carimbo. Vê o lugar outra vez e '
                                      'tenta de novo.',
                            style: Letra.opcao.copyWith(
                              fontSize: 20,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          const SizedBox(height: 28),
                          _BarraEtapa(
                            feitos: feitos,
                            total: daEtapa,
                            etapa: etapa,
                          ),
                          if (_ganhou && seguinte != null) ...[
                            const SizedBox(height: 28),
                            _ASeguir(seguinte),
                          ],
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              minimum: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  Margem.ecra,
                  8,
                  Margem.ecra,
                  0,
                ),
                child: _botao(context, seguinte),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _botao(BuildContext context, Lugar? seguinte) {
    if (!_ganhou) {
      return Botao(
        'Ver o lugar outra vez',
        relevo: true,
        onTap: () => context.go(Rotas.lugar(lugar.id)),
      );
    }
    if (seguinte == null) {
      return Botao(
        'Ver o passaporte',
        relevo: true,
        onTap: () => context.go(Rotas.passaporte),
      );
    }
    return Botao(
      'Continuar',
      relevo: true,
      onTap: () => context.go(Rotas.lugar(seguinte.id)),
    );
  }
}

/// A foto do lugar com o carimbo à esquerda e o Dondo à direita, metade
/// sobre a folha.
class _Cabeca extends StatelessWidget {
  const _Cabeca({
    required this.lugar,
    required this.ganhou,
    required this.cimo,
  });

  final Lugar lugar;
  final bool ganhou;
  final double cimo;

  @override
  Widget build(BuildContext context) {
    const foto = Carimbado._alturaFoto;
    const carimbo = Carimbado._carimbo;
    const dondo = Carimbado._dondo;
    const altura = foto + carimbo * 0.45 + 16;
    return SizedBox(
      height: altura,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: foto + Raio.folha,
            child: Imagem(lugar.foto, ajuste: BoxFit.cover, reduzir: true),
          ),
          const Positioned(
            top: foto,
            left: 0,
            right: 0,
            bottom: 0,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Cor.fundo,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(Raio.folha),
                ),
              ),
            ),
          ),
          Positioned(
            top: foto - dondo * 0.68,
            right: Margem.ecra - 8,
            child: DondoReaccao(
              ganhou ? EstadoDondo.festeja : EstadoDondo.anima,
              tamanho: dondo,
              adormecerApos: null,
            ),
          ),
          Positioned(
            top: foto - carimbo * 0.55,
            left: Margem.ecra - 4,
            child: CarimboDoLugar(
              lugar,
              lado: carimbo,
              ganho: ganhou,
            ).surgir(context),
          ),
        ],
      ),
    );
  }
}

/// A barra laranja dos lugares feitos na etapa: «15 de 18».
class _BarraEtapa extends StatelessWidget {
  const _BarraEtapa({
    required this.feitos,
    required this.total,
    required this.etapa,
  });

  final int feitos;
  final int total;
  final Etapa etapa;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: BarraProgresso(
            valor: total == 0 ? 0 : feitos / total,
            rotulo: '${etapa.nome}: $feitos de $total lugares',
            altura: 10,
            cor: Cor.laranja,
          ),
        ),
        const SizedBox(width: 12),
        ExcludeSemantics(
          child: Text(
            '$feitos de $total',
            style: Letra.tituloCartao.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}

/// O cartão do lugar a seguir: a miniatura, «A seguir», o nome e onde fica.
class _ASeguir extends StatelessWidget {
  const _ASeguir(this.lugar);

  final Lugar lugar;

  @override
  Widget build(BuildContext context) {
    return Cartao(
      padding: const EdgeInsets.all(10),
      child: MergeSemantics(
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(Raio.campo),
              child: Imagem(
                lugar.foto,
                largura: 104,
                altura: 76,
                ajuste: BoxFit.cover,
                reduzir: true,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'A seguir',
                    style: Letra.corpo.copyWith(color: Cor.textoSecundario),
                  ),
                  Text(
                    lugar.nome,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Letra.tituloAba.copyWith(fontSize: 22),
                  ),
                  Text(
                    lugar.onde,
                    style: Letra.corpo.copyWith(color: Cor.textoSecundario),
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
