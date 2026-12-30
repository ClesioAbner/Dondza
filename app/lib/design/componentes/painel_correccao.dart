import 'package:material_ui/material_ui.dart';

import '../cores.dart';
import '../cores_tema.dart';
import '../icones.dart';
import '../letra.dart';
import '../medidas.dart';
import '../movimento.dart';
import 'botao.dart';
import 'topo.dart';

/// O painel que sobe depois de confirmar (`2-certa`, `3-errada`): «Certa.»
/// a verde ou «Era 144.» a vermelho, a explicação, a bandeirinha de «Há um
/// erro nesta pergunta» e o botão para a seguinte. Sobe em 220 ms; sem
/// movimento, aparece logo.
class PainelCorreccao extends StatelessWidget {
  const PainelCorreccao({
    super.key,
    required this.certa,
    required this.titulo,
    required this.texto,
    required this.botao,
    required this.onBotao,
    this.onErro,
    this.anexo,
    this.destaque,
  });

  /// Pinta o [titulo] de verde (certa) ou de vermelho (errada).
  final bool certa;

  /// «Certa.» ou «Era 144.».
  final String titulo;

  /// A explicação (e « Esta volta a aparecer.» quando errou).
  final String texto;

  /// Uma palavra a negro antes do [texto]: «Sabias?» (Volta ao mundo).
  final String? destaque;

  /// «Próxima» ou «Percebi, próxima».
  final String botao;
  final VoidCallback onBotao;

  /// A bandeirinha: abre «O que se passa com esta pergunta?». Sem ela
  /// (as Bandeiras), não aparece.
  final VoidCallback? onErro;

  /// Por baixo do texto: na sessão de estudo, o pedaço do documento.
  final Widget? anexo;

  /// O painel nunca passa de 3/4 do ecrã.
  static const _alturaMaxima = 0.75;

  static const _titulo = TextStyle(
    fontFamily: Letra.familia,
    fontSize: 28,
    fontWeight: FontWeight.w800,
    height: 1.15,
    letterSpacing: -1,
  );

  static TextStyle _texto(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 17,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: context.cores.texto,
  );

  @override
  Widget build(BuildContext context) {
    final painel = DecoratedBox(
      decoration: BoxDecoration(
        color: context.cores.cartao,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(Raio.folha),
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x141F2A22), blurRadius: 32, spreadRadius: 4),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Margem.ecra, 24, Margem.ecra, 8),
          // Com a letra grande, o texto desliza e o botão fica à vista.
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * _alturaMaxima,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Semantics(
                                liveRegion: true,
                                header: true,
                                child: Text(
                                  titulo,
                                  style: _titulo.copyWith(
                                    color: certa
                                        ? context.cores.verde
                                        : Cor.perigo,
                                  ),
                                ),
                              ),
                            ),
                            // O alvo de 48 sai da linha do título, sem a fazer
                            // crescer.
                            if (onErro case final onErro?)
                              SizedBox(
                                width: Altura.toque - 12,
                                height: 32,
                                child: OverflowBox(
                                  maxWidth: Altura.toque,
                                  maxHeight: Altura.toque,
                                  alignment: Alignment.centerLeft,
                                  child: BotaoIcone(
                                    icone: Icones.bandeira,
                                    rotulo: 'Há um erro nesta pergunta',
                                    cor: context.cores.textoSecundario,
                                    onTap: onErro,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        if (texto.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text.rich(
                            TextSpan(
                              children: [
                                if (destaque case final destaque?)
                                  TextSpan(
                                    text: '$destaque ',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                TextSpan(text: texto),
                              ],
                            ),
                            style: _texto(context),
                          ),
                        ],
                        if (anexo case final anexo?) ...[
                          const SizedBox(height: 18),
                          anexo,
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Botao(botao, onTap: onBotao),
              ],
            ),
          ),
        ),
      ),
    );
    if (context.semMovimento) return painel;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1, end: 0),
      duration: Movimento.painel,
      curve: Curves.easeOutCubic,
      builder: (_, desce, filho) =>
          FractionalTranslation(translation: Offset(0, desce), child: filho),
      child: painel,
    );
  }
}
