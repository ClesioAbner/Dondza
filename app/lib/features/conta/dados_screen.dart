import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/nivel_trilha.dart';
import '../../design/design.dart';
import 'rascunho_conta.dart';

/// Dados: «Um caminho à tua medida.», com a meta diária e o nível de
/// partida.
class EcraDados extends StatelessWidget {
  const EcraDados({super.key});

  @override
  Widget build(BuildContext context) {
    return EcraPasso(
      titulo: 'O teu perfil',
      onVoltar: () => context.popOrGo(Rotas.objectivo),
      filhos: [
        const SizedBox(height: 8),
        const TituloEcra('Um caminho à tua medida.'),
        const SizedBox(height: 14),
        const SizedBox(height: 10),
        const CartaoLinha(
          titulo: 'Meta diária',
          valor: '${RascunhoConta.perguntasPorDia} perguntas',
          alturaMinima: 64,
        ).entrar(context, atraso: const Duration(milliseconds: 160)),
        const SizedBox(height: 10),
        CartaoLinha(
          titulo: 'Nível de partida',
          valor: NivelTrilha.iniciante.label,
          alturaMinima: 64,
        ).entrar(context, atraso: const Duration(milliseconds: 220)),
        const Spacer(),
      ],
      rodape: Botao(
        'Seguinte',
        relevo: true,
        onTap: () => context.push(Rotas.aPreparar),
      ),
    );
  }
}
