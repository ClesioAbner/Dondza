import 'package:flutter/widgets.dart';

import '../../../design/design.dart';

/// O aviso, uma só vez, de que os Termos mudaram desde que a pessoa os
/// aceitou (secção 8.2). Fica no Início, no meio da página, e não numa
/// janela: a app não abre janelas ao arrancar. Tanto «Ver o que mudou» como
/// fechar contam como visto.
class AvisoTermos extends StatelessWidget {
  const AvisoTermos({super.key, required this.onVer, required this.onFechar});

  final VoidCallback onVer;
  final VoidCallback onFechar;

  static const texto = 'Os Termos e a Política de privacidade mudaram.';
  static const ver = 'Ver o que mudou';

  @override
  Widget build(BuildContext context) {
    return Cartao(
      padding: const EdgeInsets.only(left: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 14),
                Text(
                  texto,
                  style: context.letra.corpo.copyWith(
                    fontSize: 15,
                    color: context.cores.texto,
                  ),
                ),
                Tocavel(
                  onTap: onVer,
                  rotulo: ver,
                  child: SizedBox(
                    height: Altura.toque,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      widthFactor: 1,
                      child: Text(
                        ver,
                        style: context.letra.corpo.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: context.cores.verde,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          BotaoIcone(
            icone: Icones.fechar,
            rotulo: 'Fechar o aviso',
            cor: context.cores.textoSecundario,
            onTap: onFechar,
          ),
        ],
      ),
    );
  }
}
