import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../design/design.dart';

/// ContaApagada: a mascote, «Conta apagada» e «Fechar», que volta à Capa.
/// A seta também vai para a Capa: já não há conta para onde voltar.
class EcraContaApagada extends StatelessWidget {
  const EcraContaApagada({super.key});

  @override
  Widget build(BuildContext context) {
    void fechar() => context.go(Rotas.capa);
    return EcraPasso(
      onVoltar: fechar,
      filhos: const [
        Spacer(),
        BlocoMascote(
          imagem: 'masc_ups.png',
          tamanho: 160,
          titulo: 'Conta apagada',
          texto: 'Obrigado por teres aprendido connosco.',
        ),
        Spacer(),
      ],
      rodape: Botao('Fechar', relevo: true, onTap: fechar),
    );
  }
}
