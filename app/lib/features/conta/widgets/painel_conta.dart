import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../entrada/widgets/foto_capa.dart';

/// Os passos da conta (Email, Codigo, Nome), como em `12-conta`: tudo
/// acontece por cima da fotografia da Capa, que fica parada atrás com uma
/// sombra. Só muda o painel claro de baixo, com o título, o texto, o campo
/// e o botão.
///
/// - O painel tem a altura do que leva. Ao passar de um passo para o
///   seguinte, cresce ou encolhe da altura do anterior em 280 ms, e o
///   conteúdo novo aparece em 180 ms: parece sempre o mesmo painel.
/// - Sobe com o teclado, com o botão 16 acima dele (28 sem teclado).
/// - Em ecrãs baixos tapa a fotografia até à seta e faz scroll, a mostrar
///   primeiro o fim: o campo e o botão vêem-se sempre.
class PainelConta extends StatefulWidget {
  const PainelConta({
    super.key,
    required this.onVoltar,
    required this.titulo,
    required this.texto,
    required this.corpo,
    this.botao,
  });

  final VoidCallback onVoltar;
  final String titulo;
  final String texto;

  /// O campo e o que vem por baixo dele (avisos, «Mandar outro código»).
  final List<Widget> corpo;

  /// O botão por baixo do campo. O Codigo não tem: confirma sozinho.
  final Widget? botao;

  /// O painel a mudar de altura.
  static const crescer = Duration(milliseconds: 280);

  /// O conteúdo novo a aparecer.
  static const cruzar = Duration(milliseconds: 180);

  @override
  State<PainelConta> createState() => _EstadoPainelConta();
}

class _EstadoPainelConta extends State<PainelConta> {
  /// A altura do conteúdo do último painel desenhado, e quantos painéis
  /// estão abertos (uns por baixo dos outros). Um painel que abre por
  /// cima de outro começa na altura dele; o primeiro, vindo da Capa, não.
  static double? _ultimaAltura;
  static var _abertos = 0;

  /// A altura com que este painel começa, se veio de outro.
  late final double? _alturaInicial;
  late bool _mostrar;

  @override
  void initState() {
    super.initState();
    _alturaInicial = _abertos > 0 ? _ultimaAltura : null;
    _abertos++;
    _mostrar = _alturaInicial == null;
    if (!_mostrar) {
      // Um fotograma com a altura antiga; no seguinte entra o conteúdo e
      // o painel anima até à sua.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _mostrar = true);
      });
    }
  }

  @override
  void dispose() {
    _abertos--;
    if (_abertos == 0) _ultimaAltura = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final teclado = media.viewInsets.bottom;
    final baixo = teclado > 0 ? teclado + 16 : media.padding.bottom + 28;
    final semMovimento = context.semMovimento;
    final alturaInicial = _alturaInicial;

    Widget conteudo;
    if (_mostrar || semMovimento || alturaInicial == null) {
      conteudo = _Conteudo(
        titulo: widget.titulo,
        texto: widget.texto,
        corpo: widget.corpo,
        botao: widget.botao,
      );
      if (alturaInicial != null && !semMovimento) {
        conteudo = TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: PainelConta.cruzar,
          builder: (_, opacidade, filho) =>
              Opacity(opacity: opacidade, child: filho),
          child: conteudo,
        );
      }
    } else {
      conteudo = SizedBox(height: alturaInicial);
    }

    final rolar = SingleChildScrollView(
      reverse: true,
      padding: EdgeInsets.fromLTRB(Margem.ecra, 28, Margem.ecra, baixo),
      child: _Medida(
        onAltura: (altura) => _ultimaAltura = altura,
        child: conteudo,
      ),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: CorExtra.noite,
        // A fotografia não se mexe com o teclado: só o painel sobe.
        resizeToAvoidBottomInset: false,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const FotoCapa(descrever: false),
            const DecoratedBox(decoration: BoxDecoration(gradient: _sombra)),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              // Nunca tapa a seta.
              top: media.padding.top + 8 + Altura.toque + 8,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: context.cores.fundo,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(Raio.folha),
                    ),
                  ),
                  child: semMovimento
                      ? rolar
                      : AnimatedSize(
                          duration: PainelConta.crescer,
                          curve: Movimento.curva,
                          alignment: Alignment.topCenter,
                          child: rolar,
                        ),
                ),
              ),
            ),
            Positioned(
              left: Margem.ecra + Topo.recuo,
              top: media.padding.top + 8,
              child: BotaoIcone(
                icone: Icones.voltar,
                rotulo: 'Voltar',
                cor: CorExtra.branco,
                onTap: widget.onVoltar,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// A sombra `#0B1A12` a 35% em cima, para a seta branca se ver; desce
  /// até à fotografia limpa.
  static const _sombra = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x590B1A12), Color(0x000B1A12)],
    stops: [0, 0.35],
  );
}

/// O título (30/800), o texto, o corpo e o botão.
class _Conteudo extends StatelessWidget {
  const _Conteudo({
    required this.titulo,
    required this.texto,
    required this.corpo,
    required this.botao,
  });

  final String titulo;
  final String texto;
  final List<Widget> corpo;
  final Widget? botao;

  @override
  Widget build(BuildContext context) {
    final botao = this.botao;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(titulo, style: EstiloConta.titulo(context)),
        ),
        const SizedBox(height: 10),
        Text(texto, style: EstiloConta.texto(context)),
        const SizedBox(height: 22),
        ...corpo,
        if (botao != null) ...[const SizedBox(height: 24), botao],
      ],
    );
  }
}

/// As letras dos painéis e da folha de entrar (`12-conta`).
abstract final class EstiloConta {
  /// «Escreve o código», «Cria a tua conta».
  static TextStyle titulo(BuildContext context) => context.letra.pergunta
      .copyWith(fontSize: 30, height: 1.1, letterSpacing: -0.9);

  /// «Foi para ana.macuacua@gmail.com.»
  static TextStyle texto(BuildContext context) =>
      context.letra.corpo.copyWith(fontSize: 17, height: 1.35);
}

/// Avisa [onAltura] da altura do filho sempre que ele se mede.
class _Medida extends SingleChildRenderObjectWidget {
  const _Medida({required this.onAltura, required Widget super.child});

  final ValueChanged<double> onAltura;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMedida(onAltura);

  @override
  void updateRenderObject(BuildContext context, _RenderMedida render) =>
      render.onAltura = onAltura;
}

class _RenderMedida extends RenderProxyBox {
  _RenderMedida(this.onAltura);

  ValueChanged<double> onAltura;

  @override
  void performLayout() {
    super.performLayout();
    onAltura(size.height);
  }
}
