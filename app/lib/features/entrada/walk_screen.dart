import 'dart:ui' show ImageFilter;

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/imagens.dart';
import '../../design/design.dart';
import 'widgets/cartoes_walk.dart';

/// Uma página da apresentação.
typedef _Pagina = ({
  String foto,
  String descricao,
  Alignment enquadramento,
  Widget cartao,
  Rect lugarCartao,
  String titulo,
  String destaque,
  String texto,
});

/// Walk1, Walk2 e Walk3: foto em cima, um cartão a flutuar, o título com a
/// segunda linha a laranja e «Seguinte» (no fim, «Começar» para o Login).
/// «Saltar» vai direto ao Login.
class EcraWalk extends StatelessWidget {
  const EcraWalk({super.key, required this.pagina});

  /// De 1 a 3.
  final int pagina;

  static const total = 3;

  /// As posições dos HTML (ecrã de 852 com 40 de barra de estado e 20 de
  /// barra de gestos): o cartão, o título, o texto e o botão estão presos a
  /// baixo, a foto e os botões de cima ao topo.
  static final _paginas = <_Pagina>[
    (
      foto: Imagens.file('cartaz_rapaz.jpg'),
      descricao: 'Rapaz a jogar no telemóvel',
      enquadramento: const Alignment(0, -0.6),
      cartao: const CartaoPerguntaWalk(),
      lugarCartao: const Rect.fromLTWH(150, 392, 223, 0),
      titulo: 'Aprende onde',
      destaque: 'estiveres.',
      texto: 'Lições de poucos minutos: no chapa, no intervalo ou em casa.',
    ),
    (
      foto: Imagens.file('cartaz_vitoria.jpg'),
      descricao: 'Rapariga a festejar com o telemóvel',
      enquadramento: const Alignment(0, -0.76),
      cartao: const CartaoNiveisWalk(),
      lugarCartao: const Rect.fromLTWH(24, 456, 345, 0),
      titulo: 'Cada dia sobes',
      destaque: 'mais um nível.',
      texto: 'Do Iniciante ao Difícil, ao teu ritmo.',
    ),
    (
      foto: Imagens.file('cartaz_capulana.jpg'),
      descricao: 'Duas amigas a jogar juntas',
      enquadramento: const Alignment(0, -0.56),
      cartao: const CartaoDueloWalk(),
      lugarCartao: const Rect.fromLTWH(70, 420, 253, 0),
      titulo: 'Desafia os',
      destaque: 'teus colegas.',
      texto: 'Duelos 1 contra 1 e salas para jogar em grupo.',
    ),
  ];

  /// O fundo do ecrã de referência, até ao fim da barra de gestos.
  static const _fundoReferencia = 852.0 - 20;

  /// `linear-gradient(180deg, #0A1A1299 0%, #0A1A1200 20%, #0A1A1200 38%,
  /// #10241AE6 60%, #10241A 69%)`.
  static const _veu = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0x990A1A12),
      Color(0x000A1A12),
      Color(0x000A1A12),
      Color(0xE610241A),
      CorExtra.noiteVerde,
    ],
    stops: [0, 0.2, 0.38, 0.6, 0.69],
  );

  @override
  Widget build(BuildContext context) {
    final p = _paginas[pagina - 1];
    final ultima = pagina == total;
    final margens = MediaQuery.paddingOf(context);
    void saltar() => context.go(Rotas.login);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: CorExtra.noiteVerde,
        body: LayoutBuilder(
          builder: (context, limites) {
            final altura = limites.maxHeight;
            // Converte um `top` do HTML (preso a baixo) para este ecrã.
            double deBaixo(double topo) =>
                altura - margens.bottom - (_fundoReferencia - topo);
            final topo = margens.top;

            return Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: 590,
                  child: Semantics(
                    image: true,
                    label: p.descricao,
                    child: ClipRect(
                      child: Image.asset(
                        p.foto,
                        fit: BoxFit.cover,
                        alignment: p.enquadramento,
                        excludeFromSemantics: true,
                      ).aproximar(context),
                    ),
                  ),
                ),
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(gradient: _veu),
                  ),
                ),
                Positioned(
                  left: 20,
                  right: 20,
                  top: topo + 6,
                  child: _Segmentos(atual: pagina, total: total),
                ),
                Positioned(
                  left: 16,
                  top: topo + 22,
                  child: _BotaoVidro(
                    rotulo: 'Voltar',
                    largura: 44,
                    onTap: () => context.popOrGo(
                      pagina == 1 ? Rotas.capa : Rotas.walk(pagina - 1),
                    ),
                    child: const Icone(
                      Icones.voltar,
                      cor: CorExtra.branco,
                      tamanho: 22,
                      espessura: 2.2,
                    ),
                  ),
                ),
                Positioned(
                  right: 16,
                  top: topo + 22,
                  child: _BotaoVidro(
                    rotulo: 'Saltar',
                    largura: 84,
                    onTap: saltar,
                    child: Text(
                      'Saltar',
                      style: Letra.contador.copyWith(
                        fontSize: 14,
                        color: CorExtra.branco,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: p.lugarCartao.left,
                  width: p.lugarCartao.width,
                  top: deBaixo(p.lugarCartao.top),
                  // O cartão é uma ilustração de tamanho fixo: não cresce com a letra.
                  child: MediaQuery.withNoTextScaling(child: p.cartao)
                      .surgir(context),
                ),
                Positioned(
                  left: Margem.ecra,
                  right: Margem.ecra,
                  top: deBaixo(576),
                  child: _Titulo(p.titulo, p.destaque).entrar(context),
                ),
                Positioned(
                  left: Margem.ecra,
                  width: 330,
                  top: deBaixo(668),
                  child: Text(
                    p.texto,
                    style: Letra.corpo.copyWith(
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                      color: CorExtra.textoNoite,
                    ),
                  ).entrar(context),
                ),
                Positioned(
                  left: Margem.ecra,
                  right: Margem.ecra,
                  top: deBaixo(760),
                  child: ultima
                      ? Botao.laranja('Começar', onTap: saltar)
                      : Botao.branco(
                          'Seguinte',
                          forte: true,
                          onTap: () => context.push(Rotas.walk(pagina + 1)),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Título de 36 em duas linhas, a segunda a laranja.
class _Titulo extends StatelessWidget {
  const _Titulo(this.linha, this.destaque);

  final String linha;
  final String destaque;

  @override
  Widget build(BuildContext context) {
    final estilo = Letra.pergunta.copyWith(
      fontSize: 36,
      height: 1.1,
      letterSpacing: -0.72,
      color: CorExtra.branco,
    );
    return Semantics(
      header: true,
      child: Text.rich(
        TextSpan(
          style: estilo,
          children: [
            TextSpan(text: '$linha\n'),
            TextSpan(
              text: destaque,
              style: const TextStyle(color: Cor.laranja),
            ),
          ],
        ),
      ),
    );
  }
}

/// Os 3 traços do topo: brancos até à página atual.
class _Segmentos extends StatelessWidget {
  const _Segmentos({required this.atual, required this.total});

  final int atual;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Página $atual de $total',
      child: Row(
        spacing: 6,
        children: [
          for (var i = 1; i <= total; i++)
            Expanded(
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: i <= atual ? CorExtra.branco : CorExtra.brancoApagado,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Botão redondo de vidro fosco (branco a 18 % com desfoque de 10).
class _BotaoVidro extends StatelessWidget {
  const _BotaoVidro({
    required this.rotulo,
    required this.largura,
    required this.onTap,
    required this.child,
  });

  final String rotulo;
  final double largura;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      rotulo: rotulo,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            width: largura,
            height: 44,
            alignment: Alignment.center,
            color: CorExtra.brancoVidro,
            child: child,
          ),
        ),
      ),
    );
  }
}
