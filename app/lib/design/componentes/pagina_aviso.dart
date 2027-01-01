import 'package:material_ui/material_ui.dart';

import '../cores_tema.dart';
import '../icones.dart';
import '../medidas.dart';
import 'dondo_reaccao.dart';
import 'imagem.dart';
import 'topo.dart';

/// A forma das páginas de aviso: em cima, opcional, um [topo] de lado a
/// lado (a imagem da versão nova, o verde de «Sem internet»); depois o
/// conteúdo com as margens do ecrã, que desce se não couber; e em baixo,
/// fixos, o botão principal e o segundo, em texto.
class PaginaAviso extends StatelessWidget {
  const PaginaAviso({
    super.key,
    required this.filhos,
    required this.principal,
    this.segundo,
    this.topo,
    this.onFechar,
  });

  final List<Widget> filhos;
  final Widget principal;
  final Widget? segundo;

  /// De lado a lado, por baixo da barra de estado.
  final Widget? topo;

  /// O × do canto (sem [topo]); `null`: a página não tem ×.
  final VoidCallback? onFechar;

  @override
  Widget build(BuildContext context) {
    final topo = this.topo;
    final onFechar = this.onFechar;
    final segundo = this.segundo;
    return Scaffold(
      backgroundColor: context.cores.fundo,
      body: SafeArea(
        top: topo == null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, limites) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: limites.maxHeight),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ?topo,
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: Margem.ecra,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (topo == null && onFechar != null)
                                  Topo(
                                    onVoltar: onFechar,
                                    icone: Icones.fechar,
                                    rotulo: 'Fechar',
                                  ),
                                ...filhos,
                              ],
                            ),
                          ),
                          const Spacer(),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Margem.ecra,
                8,
                Margem.ecra,
                8,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  principal,
                  if (segundo != null) ...[const SizedBox(height: 4), segundo],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A capa verde-clara de lado a lado (Sem internet, Sozinho sem passos):
/// o ×, o [titulo], o [texto] e o Dondo à direita, cortado em baixo.
class CapaPagina extends StatelessWidget {
  const CapaPagina({
    super.key,
    required this.titulo,
    required this.texto,
    required this.pose,
    required this.onFechar,
  });

  final String titulo;
  final String texto;
  final PoseDondo pose;
  final VoidCallback onFechar;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.cores.capaMenta,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(Raio.cartaoGrande),
        ),
      ),
      padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
      child: Stack(
        children: [
          Positioned(
            right: 16,
            bottom: 0,
            child: ExcludeSemantics(
              child: Imagem(
                pose.imagem,
                largura: 130,
                altura: 165,
                ajuste: BoxFit.cover,
                alinhamento: Alignment.topCenter,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Margem.ecra, 0, 150, 36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Topo(
                  onVoltar: onFechar,
                  icone: Icones.fechar,
                  rotulo: 'Fechar',
                ),
                const SizedBox(height: 24),
                TituloAviso(titulo),
                const SizedBox(height: 10),
                Text(
                  texto,
                  style: context.letra.opcao.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 1.4,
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

/// O título grande das páginas de aviso (40, peso 800, apertado).
class TituloAviso extends StatelessWidget {
  const TituloAviso(this.texto, {super.key, this.tamanho = 40});

  final String texto;

  /// Mais pequeno quando o título tem de caber numa linha («Quem lê o teu
  /// documento»).
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        texto,
        style: context.letra.tituloAba.copyWith(
          fontSize: tamanho,
          height: 1.1,
          letterSpacing: -tamanho * 0.0375,
        ),
      ),
    );
  }
}

/// O texto por baixo do título (18, cor secundária).
class TextoAviso extends StatelessWidget {
  const TextoAviso(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Text(
        texto,
        style: context.letra.corpo.copyWith(fontSize: 18, height: 1.45),
      ),
    );
  }
}
