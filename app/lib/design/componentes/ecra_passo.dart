import 'package:material_ui/material_ui.dart';

import '../cores_tema.dart';
import '../icones.dart';
import '../medidas.dart';
import '../movimento.dart';
import 'topo.dart';

/// Moldura dos ecrãs sem abas (registo, definições, estudo): fundo, o
/// [Topo] com a seta, o conteúdo e um botão fixo em baixo.
///
/// O conteúdo pode usar [Spacer] (o `flex:1` dos HTML): enquanto cabe,
/// ocupa a altura toda; quando não cabe (letra grande, ecrã pequeno), faz
/// scroll.
class EcraPasso extends StatelessWidget {
  const EcraPasso({
    super.key,
    required this.onVoltar,
    required this.filhos,
    this.titulo,
    this.tituloGrande = false,
    this.rodape,
    this.fundo,
    this.iconeTopo,
    this.rotuloTopo = 'Voltar',
    this.direitaTopo,
    this.margem = Margem.ecra,
  });

  /// `null` esconde o topo.
  final VoidCallback? onVoltar;
  final List<Widget> filhos;

  /// O título pequeno ao centro do topo.
  final String? titulo;

  /// O [titulo] grande, à esquerda, ao lado da seta (ErroFicheiro).
  final bool tituloGrande;

  /// O botão de baixo.
  final Widget? rodape;
  final Color? fundo;
  final String? iconeTopo;
  final String rotuloTopo;
  final Widget? direitaTopo;

  /// A margem dos lados: 24, ou 20 nos ecrãs de grelha (Outras).
  final double margem;

  @override
  Widget build(BuildContext context) {
    final fundo = this.fundo ?? context.cores.fundo;
    final onVoltar = this.onVoltar;
    final rodape = this.rodape;
    return Scaffold(
      backgroundColor: fundo,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(margem, 0, margem, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (onVoltar != null)
                Topo(
                  onVoltar: onVoltar,
                  titulo: titulo,
                  grande: tituloGrande,
                  icone: iconeTopo ?? Icones.voltar,
                  rotulo: rotuloTopo,
                  direita: direitaTopo,
                ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, limites) => SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: limites.maxHeight),
                      child: IntrinsicHeight(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: filhos,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              ?rodape,
            ],
          ),
        ),
      ),
    );
  }
}

/// O título grande dos ecrãs (28, peso 800), a entrar a subir.
class TituloEcra extends StatelessWidget {
  const TituloEcra(this.texto, {super.key, this.centrado = false});

  final String texto;
  final bool centrado;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        texto,
        style: context.letra.pergunta,
        textAlign: centrado ? TextAlign.center : TextAlign.start,
      ),
    ).entrar(context);
  }
}

/// O texto de apoio por baixo do título (15, altura 1,5, cor secundária).
class SubtituloEcra extends StatelessWidget {
  const SubtituloEcra(this.texto, {super.key, this.centrado = false});

  final String texto;
  final bool centrado;

  /// O `--d:.08s` dos HTML.
  static const _atraso = Duration(milliseconds: 80);

  @override
  Widget build(BuildContext context) {
    return Text(
      texto,
      style: context.letra.corpo,
      textAlign: centrado ? TextAlign.center : TextAlign.start,
    ).entrar(context, atraso: _atraso);
  }
}
