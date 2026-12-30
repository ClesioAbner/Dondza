import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';

/// Um método de entrar na folha da Capa («Continuar com Google»): branco,
/// com contorno, o símbolo encostado à esquerda e o texto ao centro, como
/// em `12-conta/1-criar-conta`. Os símbolos mantêm as cores de cada marca.
///
/// [aEntrar] troca o símbolo por um indicador; os outros botões ficam
/// presos ([onTap] `null`) até a rede responder.
class BotaoMetodo extends StatelessWidget {
  const BotaoMetodo({
    super.key,
    required this.texto,
    required this.simbolo,
    required this.onTap,
    this.aEntrar = false,
  });

  final String texto;
  final Widget simbolo;

  /// `null` prende o botão.
  final VoidCallback? onTap;
  final bool aEntrar;

  /// O símbolo fica a 20 da borda, numa caixa de 24.
  static const _recuo = 20.0;
  static const _caixa = 24.0;

  /// O branco a escurecer 8% ao toque, como os outros botões.
  static final _premido = Color.lerp(
    CorExtra.branco,
    const Color(0xFF000000),
    Movimento.escurecerPremido,
  )!;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      // Enquanto entra, o leitor de ecrã diz que está ocupado.
      value: aEntrar ? 'A entrar' : null,
      child: Tocavel(
        onTap: aEntrar ? null : onTap,
        child: Builder(
          builder: (context) {
            final premido = Tocavel.premido(context);
            return AnimatedOpacity(
              duration: context.semMovimento ? Duration.zero : Movimento.soltar,
              // Preso enquanto outro entra; o que entra fica aceso.
              opacity: onTap == null && !aEntrar ? 0.45 : 1,
              child: Container(
                height: Altura.botao,
                decoration: BoxDecoration(
                  color: premido ? _premido : context.cores.cartao,
                  borderRadius: BorderRadius.circular(Raio.botao),
                  border: Border.all(color: context.cores.contorno, width: 1.5),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      left: _recuo,
                      child: SizedBox.square(
                        dimension: _caixa,
                        child: Center(
                          child: aEntrar
                              ? SizedBox.square(
                                  dimension: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: context.cores.verde,
                                  ),
                                )
                              : simbolo,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: _recuo + _caixa + 8,
                      ),
                      child: Text(
                        texto,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.letra.botao.copyWith(
                          fontSize: 17,
                          color: context.cores.texto,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
