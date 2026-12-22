import 'package:flutter/widgets.dart';

import '../../../app/aparencia.dart';
import '../../../core/widgets/componentes.dart';
import 'secao_amostra.dart';

/// Todas as variantes do [Botao], em fundo claro e escuro.
class SecaoBotoes extends StatelessWidget {
  const SecaoBotoes({super.key});

  @override
  Widget build(BuildContext context) {
    void tap() {}
    return SecaoAmostra(
      title: 'BOTÕES',
      children: [
        Botao(label: 'Verificar', onPressed: tap),
        Botao(
          label: 'Continuar com Google',
          onPressed: tap,
          variant: TipoBotao.outlined,
          leading: const IconeMarca(Marca.google),
        ),
        Botao(label: 'Continuar', onPressed: tap, variant: TipoBotao.danger),
        Botao(
          label: 'Começar o nível Difícil',
          onPressed: tap,
          variant: TipoBotao.accent,
        ),
        const Botao(label: 'Desativado', onPressed: null),
        Container(
          padding: const EdgeInsets.all(Espacos.l),
          decoration: BoxDecoration(
            color: Cores.darkOverlay,
            borderRadius: BorderRadius.circular(Raios.xl),
          ),
          child: Column(
            spacing: 10,
            children: [
              Botao(label: 'Começar', onPressed: tap, variant: TipoBotao.white),
              Botao(
                label: 'Já tenho conta',
                onPressed: tap,
                variant: TipoBotao.ghost,
              ),
            ],
          ),
        ),
        BotaoLigacao(label: 'Já tenho conta', onPressed: tap),
      ],
    );
  }
}
