import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';

/// «Este caminho não existe» (`1-404`): um link que não existe, uma sala
/// que já fechou ou um ecrã que a app não conhece. «Escrever o código»
/// abre Entrar numa sala.
class EcraNaoExiste extends StatelessWidget {
  const EcraNaoExiste({super.key, this.sala = false});

  /// A sala já fechou: o texto fala dela.
  final bool sala;

  static const titulo = 'Este caminho não existe';

  @override
  Widget build(BuildContext context) {
    return PaginaAviso(
      onFechar: () => context.voltarOuIr(Rotas.inicio),
      filhos: [
        const Center(
          child: Ilustracao(
            '404',
            largura: 345,
            altura: 386,
            parteDoEcra: 0.42,
          ),
        ),
        const SizedBox(height: 20),
        TituloAviso(sala ? 'Esta sala já fechou' : titulo),
        TextoAviso(
          sala
              ? 'Quem a criou já a fechou. Pede um código novo.'
              : 'O link pode estar errado, ou a sala já fechou.',
        ),
      ],
      principal: Botao(
        'Voltar ao Início',
        onTap: () => context.go(Rotas.inicio),
      ),
      segundo: Botao.texto(
        'Escrever o código',
        onTap: () => context.pushReplacement(Rotas.entrarSala),
      ),
    );
  }
}
