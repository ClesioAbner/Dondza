import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../mundo/widgets/carimbo.dart';
import '../controlador_cultura.dart';

/// Depois da pergunta de cultura (`10-batalha-de-bandeiras/3-carimbado`):
/// o topo verde com «Carimbado!», o carimbo num disco branco, a
/// curiosidade em grande e o resto no balão do Dondo. Quem falha também a
/// vê, com o carimbo por ganhar.
///
/// A pergunta da bandeira de Moçambique não dá carimbo: mostra a bandeira.
class FimDaCultura extends StatelessWidget {
  const FimDaCultura({
    super.key,
    required this.fim,
    required this.ultima,
    required this.onSeguinte,
  });

  final FimCultura fim;

  /// Depois da última bandeira, o botão leva ao Pódio.
  final bool ultima;
  final VoidCallback onSeguinte;

  static const _topo = 260.0;
  static const _disco = 208.0;
  static const _dondo = 150.0;

  static TextStyle _tituloTopo(BuildContext context) =>
      context.letra.tituloAba.copyWith(
        fontSize: 44,
        height: 1.05,
        letterSpacing: -1.5,
        color: CorExtra.branco,
      );

  String get _titulo {
    if (!fim.ganhou) return 'Quase!';
    return fim.curiosidade.daCarimbo ? 'Carimbado!' : 'Certo!';
  }

  @override
  Widget build(BuildContext context) {
    final curiosidade = fim.curiosidade;
    final resto = curiosidade.resto;
    final cimo = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: context.cores.fundo,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: cimo + _topo + _disco / 2,
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.topCenter,
                        children: [
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            height: cimo + _topo,
                            child: Container(
                              padding: EdgeInsets.only(top: cimo + 48),
                              alignment: Alignment.topCenter,
                              decoration: BoxDecoration(
                                color: context.cores.cartaoVerdeVivo,
                                borderRadius: const BorderRadius.vertical(
                                  bottom: Radius.circular(Raio.folha),
                                ),
                              ),
                              child: Semantics(
                                header: true,
                                liveRegion: true,
                                child: Text(
                                  _titulo,
                                  textAlign: TextAlign.center,
                                  style: _tituloTopo(context),
                                ),
                              ).entrar(context),
                            ),
                          ),
                          Positioned(
                            top: cimo + _topo - _disco / 2,
                            child: _Disco(fim: fim).surgir(context),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        Margem.ecra,
                        28,
                        Margem.ecra,
                        16,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            curiosidade.titulo,
                            style: context.letra.tituloAba.copyWith(
                              height: 1.2,
                              letterSpacing: -0.8,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              DondoReaccao(
                                fim.ganhou
                                    ? EstadoDondo.explica
                                    : EstadoDondo.anima,
                                tamanho: _dondo,
                                adormecerApos: null,
                              ),
                              if (resto != null) ...[
                                const SizedBox(width: 16),
                                Expanded(child: BalaoFala(resto)),
                              ],
                            ],
                          ),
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
                child: Botao(
                  ultima ? 'Continuar' : 'Próxima bandeira',
                  onTap: onSeguinte,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// O disco branco com o carimbo (por ganhar, se falhou) ou, na pergunta de
/// Moçambique, a bandeira.
class _Disco extends StatelessWidget {
  const _Disco({required this.fim});

  final FimCultura fim;

  @override
  Widget build(BuildContext context) {
    final curiosidade = fim.curiosidade;
    const lado = FimDaCultura._disco;
    if (curiosidade.daCarimbo) {
      return Semantics(
        label: fim.ganhou
            ? 'Carimbo de ${curiosidade.pais}, ganho'
            : 'Carimbo de ${curiosidade.pais}, por ganhar',
        excludeSemantics: true,
        child: Carimbo(
          carimbo: curiosidade.codigo,
          nome: curiosidade.pais,
          baixo: Carimbo.mundo,
          lado: lado,
          ganho: fim.ganhou,
        ),
      );
    }
    return Semantics(
      label: 'Bandeira de ${curiosidade.pais}',
      excludeSemantics: true,
      child: Container(
        width: lado,
        height: lado,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: CorExtra.branco,
          shape: BoxShape.circle,
          boxShadow: Sombra.flutuante,
        ),
        child: Bandeira(curiosidade.codigo, largura: 120, altura: 90),
      ),
    );
  }
}
