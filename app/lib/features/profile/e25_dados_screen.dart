import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/imagens.dart';
import '../../core/settings/repositorio_definicoes.dart';
import '../../core/widgets/componentes.dart';
import 'domain/resumo_perfil.dart';
import 'widgets/cartao_suave.dart';
import 'widgets/com_resumo.dart';

/// E25 · Poupança de dados: o que se gastou esta semana, o modo poupança,
/// o Wi‑Fi e os pacotes para jogar sem internet.
class EcraPoupancaDados extends ConsumerWidget {
  const EcraPoupancaDados({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(definicoesProvider);
    final update = ref.read(definicoesProvider.notifier).update;
    return ComResumo(
      builder: (context, _, data) => EcraFormulario(
        title: 'Poupança de dados',
        onBack: () => context.popOrGo(Rotas.definicoes),
        children: [
          const SizedBox(height: 16),
          _EstaSemana(megabytes: data.dataThisWeekMb),
          LinhaInterruptor(
            title: 'Modo poupança',
            subtitle: 'Sem fotos nas perguntas',
            value: settings.dataSaver,
            onChanged: (on) => update((s) => s.copyWith(dataSaver: on)),
          ),
          LinhaInterruptor(
            title: 'Descarregar só com Wi‑Fi',
            subtitle: 'Pacotes novos esperam pela rede',
            value: settings.wifiOnly,
            onChanged: (on) => update((s) => s.copyWith(wifiOnly: on)),
          ),
          const TituloSeccao('PACOTES PARA JOGAR SEM INTERNET', top: 20),
          for (final pack in data.offlinePacks) _LinhaPacote(pack),
        ],
      ),
    );
  }
}

/// «ESTA SEMANA · 6 MB · Uma partida gasta menos de 100 KB.»
class _EstaSemana extends StatelessWidget {
  const _EstaSemana({required this.megabytes});

  final int megabytes;

  @override
  Widget build(BuildContext context) {
    return CartaoSuave(
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const TituloSeccao('ESTA SEMANA', top: 0, color: Cores.primaryDark),
            const SizedBox(height: 4),
            Text.rich(
              TextSpan(
                text: '$megabytes ',
                children: [
                  TextSpan(
                    text: 'MB',
                    style: Tipografia.question.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              style: Tipografia.headline.copyWith(
                fontSize: 40,
                height: 1.2,
                letterSpacing: -0.8,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Uma partida gasta menos de 100 KB.',
              style: Tipografia.bodySmall.copyWith(
                color: Cores.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pacote com o ícone do tema e, à direita, um visto (já descarregado)
/// ou o botão para descarregar.
class _LinhaPacote extends StatelessWidget {
  const _LinhaPacote(this.pack);

  final PacoteOffline pack;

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
      subtitle: pack.detail,
      trailing: pack.downloaded
          ? Semantics(
              label: 'Descarregado',
              child: const Icone(
                Icones.check,
                size: 22,
                color: Cores.primary,
                strokeWidth: 3,
              ),
            )
          : BotaoIcone(
              icon: Icones.downloadPack,
              iconSize: 22,
              color: Cores.primary,
              semanticLabel: 'Descarregar ${pack.name}',
              onPressed: () => showComingSoon(context),
            ),
    );
  }
}
