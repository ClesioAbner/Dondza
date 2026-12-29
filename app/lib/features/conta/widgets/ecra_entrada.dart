import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';

/// Os passos de entrar (Email, Codigo, Nome): a fotografia da Capa em cima,
/// com a seta ← branca, e por baixo uma folha clara de cantos redondos com
/// o título, o texto, o campo e o botão.
///
/// Com o teclado aberto a fotografia encolhe até ficar só a faixa da seta,
/// para o campo e o botão continuarem à vista.
class EcraEntrada extends StatelessWidget {
  const EcraEntrada({
    super.key,
    required this.onVoltar,
    required this.titulo,
    required this.texto,
    required this.filhos,
    required this.rodape,
  });

  final VoidCallback onVoltar;
  final String titulo;
  final String texto;

  /// O campo e o que vem por baixo dele.
  final List<Widget> filhos;

  /// O botão de baixo.
  final Widget rodape;

  /// A fotografia sem teclado.
  static const _alturaFoto = 260.0;

  /// O que a folha precisa para mostrar o título, o campo e o botão.
  static const _alturaFolha = 420.0;

  /// A folha sobe por cima da fotografia o tamanho dos cantos.
  static const _sobreposicao = Raio.folha;

  @override
  Widget build(BuildContext context) {
    final topo = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: CorExtra.noite,
        body: LayoutBuilder(
          builder: (context, limites) {
            final faixa = topo + Altura.toque + 16;
            final foto = math.max(
              faixa,
              math.min(_alturaFoto, limites.maxHeight - _alturaFolha),
            );
            return Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: foto + _sobreposicao,
                  child: const _Foto(),
                ),
                Positioned.fill(
                  top: foto,
                  child: _Folha(
                    titulo: titulo,
                    texto: texto,
                    filhos: filhos,
                    rodape: rodape,
                  ),
                ),
                Positioned(
                  left: Margem.ecra + Topo.recuo,
                  top: topo + 8,
                  child: BotaoIcone(
                    icone: Icones.voltar,
                    rotulo: 'Voltar',
                    cor: CorExtra.branco,
                    onTap: onVoltar,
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

/// A fotografia da Capa (decorativa: a Capa já a descreve), com uma sombra
/// em cima para a seta branca se ver.
class _Foto extends StatelessWidget {
  const _Foto();

  static const _sombra = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x800B1A12), Color(0x000B1A12)],
    stops: [0, 0.5],
  );

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Imagem('capa_acacias.jpg', ajuste: BoxFit.cover, reduzir: true),
          DecoratedBox(decoration: BoxDecoration(gradient: _sombra)),
        ],
      ),
    );
  }
}

class _Folha extends StatelessWidget {
  const _Folha({
    required this.titulo,
    required this.texto,
    required this.filhos,
    required this.rodape,
  });

  final String titulo;
  final String texto;
  final List<Widget> filhos;
  final Widget rodape;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Cor.fundo,
        borderRadius: BorderRadius.vertical(top: Radius.circular(Raio.folha)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Margem.ecra, 0, Margem.ecra, 8),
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
                            const SizedBox(height: 28),
                            TituloEcra(titulo),
                            const SizedBox(height: 10),
                            SubtituloEcra(texto),
                            const SizedBox(height: 24),
                            ...filhos,
                            const Spacer(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              rodape,
            ],
          ),
        ),
      ),
    );
  }
}
