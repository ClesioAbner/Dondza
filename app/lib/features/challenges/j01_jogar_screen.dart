import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../app/rotas.dart';
import '../../core/account/controlador_conta.dart';
import '../../core/catalog/repositorio_temas.dart';
import '../../core/catalog/tema.dart';
import '../../core/imagens.dart';
import '../../core/progress/controlador_progresso.dart';
import '../../core/widgets/componentes.dart';
import '../lesson/fluxo_licao.dart';
import '../profile/data/repositorio_perfil.dart';
import '../profile/domain/resumo_perfil.dart';
import 'controlador_desafios.dart';
import 'domain/desafios.dart';
import 'fluxo_batalha.dart';
import 'widgets/cartao_batalha.dart';
import 'widgets/cartoes_jogar.dart';
import 'widgets/topo_jogar.dart';

/// J01 · Jogar (raiz da aba Desafios): a batalha 1 contra 1, as salas, a
/// batalha de turmas (K06), a pergunta do dia e as partidas rápidas.
class EcraJogar extends ConsumerWidget {
  const EcraJogar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(desafiosProvider).value;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: data == null
            ? const Padding(
                padding: EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: PaginaEsqueleto(),
              )
            : SingleChildScrollView(
                // 20 dp no HTML, que começa 8 dp acima da barra de estado.
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: _Conteudo(data: data),
              ),
      ),
    );
  }
}

class _Conteudo extends ConsumerWidget {
  const _Conteudo({required this.data});

  final Desafios data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lesson = FluxoLicao(context, ref);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TopoJogar(unread: data.notices.where((n) => n.unread).length),
        const SizedBox(height: 20),
        CartaoBatalha(
          rounds: data.rounds,
          seconds: data.secondsPerRound,
          onPlay: FluxoBatalha(context, ref).quick,
        ),
        const SizedBox(height: 16),
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: AtalhoJogar(
                title: 'Criar sala',
                subtitle: 'Ao vivo',
                image: Imagens.room,
                onTap: () => showComingSoon(context),
              ),
            ),
            Expanded(
              child: AtalhoJogar(
                title: 'Entrar com código',
                subtitle: 'Numa sala',
                icon: Icones.hash,
                onTap: () => showComingSoon(context),
              ),
            ),
            Expanded(
              child: AtalhoJogar(
                title: 'Turmas',
                subtitle: 'Contra a ${data.classBattle.theirs}',
                icon: Icones.users,
                onTap: () => context.push(Rotas.turmas),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        CartaoPerguntaDia(
          question: data.dailyQuestion,
          xp: data.dailyXp,
          onTap: lesson.start,
        ),
        const SizedBox(height: 22),
        const _PartidaRapida(),
      ],
    );
  }
}

/// «Partida rápida»: uma lição de um tema, com a ligação para a trilha.
class _PartidaRapida extends ConsumerWidget {
  const _PartidaRapida();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(catalogoTemasProvider).value?.categories;
    final guest = ref.watch(contaProvider.select((a) => a.isGuest));
    final stats = ref.watch(resumoPerfilProvider).value?.stats[Periodo.sempre];
    int? accuracy(String id) => guest
        ? null
        : stats?.where((s) => s.category == id).firstOrNull?.accuracy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Semantics(
              header: true,
              child: Text(
                'Partida rápida',
                style: Tipografia.bodyLarge.copyWith(fontSize: 17, height: 1.2),
              ),
            ),
            BotaoLigacao(
              label: 'Trilha',
              onPressed: () => context.go(Rotas.trilha),
              style: Tipografia.bodySmall.copyWith(
                fontWeight: FontWeight.w500,
                color: Cores.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        // Vai até à borda do ecrã, como no HTML.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              for (final category in categories ?? const <Tema>[])
                CartaoTemaRapido(
                  name: category.name,
                  image: category.icon,
                  accuracy: accuracy(category.id),
                  onTap: () {
                    ref
                        .read(progressoProvider.notifier)
                        .selectCategory(category.id);
                    FluxoLicao(context, ref).start();
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }
}
