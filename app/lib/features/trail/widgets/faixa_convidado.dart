import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../app/aparencia.dart';
import '../../../app/rotas.dart';
import '../../../core/widgets/componentes.dart';

/// Faixa laranja do T02: sem perfil, o progresso não fica guardado.
/// «Criar perfil» abre o A03.
class FaixaConvidado extends StatelessWidget {
  const FaixaConvidado({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      // 8 8 8 12 no HTML, menos a borda de 1 dp; o botão tem 44 dp de
      // alvo (36 visíveis), por isso o padding vertical é 4 dp menor.
      padding: const EdgeInsets.fromLTRB(11, 3, 7, 3),
      decoration: BoxDecoration(
        color: Cores.accentContainer,
        borderRadius: BorderRadius.circular(Raios.l),
        border: Border.all(color: Cores.accentContainerHigh),
      ),
      child: Row(
        spacing: 10,
        children: [
          const Icone(Icones.lock, size: 18, color: Cores.onAccentContainer),
          Expanded(
            child: Text(
              'Sem perfil, o progresso não fica guardado.',
              style: Tipografia.bodySmall.copyWith(
                fontSize: 12,
                height: 1.35,
                color: Cores.onAccentContainer,
              ),
            ),
          ),
          Tocavel(
            onTap: () => context.push(Rotas.criarPerfil),
            semanticLabel: 'Criar perfil',
            child: SizedBox(
              height: Tamanhos.touchMin,
              child: Center(
                child: Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Cores.primary,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    'Criar perfil',
                    style: Tipografia.body.copyWith(
                      fontSize: 14,
                      height: 1.2,
                      fontWeight: FontWeight.w500,
                      color: Cores.onPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
