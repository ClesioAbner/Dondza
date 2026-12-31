import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import 'capa_legal.dart';

/// Uma página com capa a carregar: a capa e a folha por cima dela, em
/// cinzento. A seta fica, para se poder sair já.
class EsqueletoPaginaLegal extends StatelessWidget {
  /// Um texto legal: o que importa e os primeiros pontos.
  const EsqueletoPaginaLegal({super.key, required this.onVoltar})
    : _folha = const _FolhaTexto();

  /// Os agradecimentos: os primeiros grupos, com as suas pessoas.
  const EsqueletoPaginaLegal.agradecimentos({super.key, required this.onVoltar})
    : _folha = const _FolhaAgradecimentos();

  final VoidCallback onVoltar;
  final Widget _folha;

  /// A capa por baixo da barra de estado: a seta, o título em duas linhas,
  /// a frase e a margem de baixo.
  static const _alturaCapa = 262.0;

  @override
  Widget build(BuildContext context) {
    final cimo = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: context.cores.fundo,
      body: ZonaEsqueleto(
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                children: [
                  Esqueleto(altura: cimo + _alturaCapa, raio: 0),
                  Positioned(
                    top: cimo,
                    left: Margem.ecra - Topo.recuo,
                    child: BotaoIcone(
                      icone: Icones.voltar,
                      rotulo: 'Voltar',
                      onTap: onVoltar,
                    ),
                  ),
                ],
              ),
              Transform.translate(
                offset: const Offset(0, -CapaLegal.sobreposicao),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(
                    Margem.ecra,
                    28,
                    Margem.ecra,
                    0,
                  ),
                  decoration: BoxDecoration(
                    color: context.cores.fundo,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(Raio.folha),
                    ),
                  ),
                  child: _folha,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A folha de um texto legal: o que importa e os pontos que se vêem antes
/// do fim do ecrã.
class _FolhaTexto extends StatelessWidget {
  const _FolhaTexto();

  static const _pontos = 2;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Esqueleto(altura: 128, raio: Raio.cartao),
        for (var i = 0; i < _pontos; i++) const _Ponto(),
      ],
    );
  }
}

/// A folha dos agradecimentos: o nome de cada grupo e as suas pessoas (o
/// nome e o que fez em duas linhas), com a linha fina entre elas.
class _FolhaAgradecimentos extends StatelessWidget {
  const _FolhaAgradecimentos();

  static const _grupos = 2;
  static const _pessoas = 2;

  @override
  Widget build(BuildContext context) {
    final linha = CoresLegal.de(context).linha;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _grupos; i++) ...[
          if (i > 0) const SizedBox(height: 36),
          const Esqueleto.linha(largura: 96, altura: 16),
          for (var j = 0; j < _pessoas; j++) ...[
            if (j > 0)
              ColoredBox(
                color: linha,
                child: const SizedBox(width: double.infinity, height: 1),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Esqueleto.linha(
                    largura: Esqueleto.larguraDe(i * _pessoas + j) + 20,
                    altura: 18,
                  ),
                  const SizedBox(height: 10),
                  const Esqueleto.linha(altura: 13),
                  const SizedBox(height: 9),
                  const Esqueleto.linha(largura: 180, altura: 13),
                ],
              ),
            ),
          ],
        ],
      ],
    );
  }
}

/// Um ponto do texto: o número grande, o título e três linhas.
class _Ponto extends StatelessWidget {
  const _Ponto();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Esqueleto(largura: 56, altura: 56, raio: 14),
          SizedBox(height: 14),
          Esqueleto.linha(largura: 210, altura: 24),
          SizedBox(height: 16),
          Esqueleto.linha(altura: 13),
          SizedBox(height: 9),
          Esqueleto.linha(altura: 13),
          SizedBox(height: 9),
          Esqueleto.linha(largura: 180, altura: 13),
        ],
      ),
    );
  }
}
