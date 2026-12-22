import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/imagens.dart';
import '../../core/progress/controlador_progresso.dart';
import '../../core/widgets/componentes.dart';
import '../lesson/fluxo_licao.dart';
import '../profile/data/repositorio_perfil.dart';
import '../profile/domain/resumo_perfil.dart';
import 'data/repositorio_desafios.dart';

/// F27 · Sem ligação: as batalhas precisam de rede, mas os pacotes
/// descarregados jogam-se na mesma.
class EcraSemLigacao extends ConsumerWidget {
  const EcraSemLigacao({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final packs = ref.watch(resumoPerfilProvider).value?.offlinePacks;
    final lesson = FluxoLicao(context, ref);
    return Ecra(
      action: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Botao(label: 'Jogar sem internet', onPressed: lesson.start),
          Botao(
            label: 'Tentar de novo',
            variant: TipoBotao.secondary,
            onPressed: () {
              if (ref.read(ligadoProvider)) {
                context.popOrGo(Rotas.desafios);
              } else {
                mostrarAviso(context, 'Ainda sem ligação');
              }
            },
          ),
        ],
      ),
      body: SizedBox(
        height: 600,
        child: Stack(
          children: [
            // Seta ← para voltar ao Jogar, como nos outros ecrãs.
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: TopoFormulario(
                onBack: () => context.popOrGo(Rotas.desafios),
              ),
            ),
            // Posições do HTML, menos os 8 dp acima da barra de estado.
            const Positioned(left: 24, right: 24, top: 122, child: _Aviso()),
            Positioned(
              left: 24,
              right: 24,
              top: 462,
              child: Column(
                children: [
                  for (final pack in packs ?? const <PacoteOffline>[])
                    _Pacote(
                      pack: pack,
                      onTap: () {
                        ref
                            .read(progressoProvider.notifier)
                            .selectCategory(pack.category);
                        lesson.start();
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// O círculo sem rede, o título e a explicação.
class _Aviso extends StatelessWidget {
  const _Aviso();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 84,
          height: 84,
          decoration: const BoxDecoration(
            color: Cores.surfaceContainerLow,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: const Icone(
            Icones.wifiOff,
            size: 40,
            color: Cores.primaryDark,
          ),
        ),
        const SizedBox(height: 22),
        Semantics(
          header: true,
          child: Text(
            'Sem ligação. Não faz mal.',
            style: Tipografia.headline.copyWith(
              fontSize: 34,
              height: 1.05,
              letterSpacing: -0.68,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Joga os pacotes que descarregaste. As batalhas por turnos seguem '
          'quando voltar a rede.',
          style: Tipografia.bodyLarge.copyWith(
            fontWeight: FontWeight.w400,
            height: 1.45,
            color: Cores.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Um pacote: ícone do tema, nome, perguntas e o visto verde.
class _Pacote extends StatelessWidget {
  const _Pacote({required this.pack, required this.onTap});

  final PacoteOffline pack;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return LinhaLista(
      large: true,
      leading: Image.asset(
        Imagens.category(pack.category),
        width: 40,
        height: 40,
      ),
      title: pack.name,
      subtitle: '${pack.questions} perguntas, disponível',
      trailing: const Icone(
        Icones.check,
        size: 22,
        color: Cores.primary,
        strokeWidth: 3,
      ),
      onTap: onTap,
    );
  }
}
