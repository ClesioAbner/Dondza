import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/catalog/repositorio_temas.dart';
import '../../core/widgets/componentes.dart';
import 'controlador_desafios.dart';
import 'domain/batalha.dart';
import 'domain/desafios.dart';
import 'fluxo_batalha.dart';
import 'widgets/avatar_pessoa.dart';
import 'widgets/linha_pessoa.dart';

/// K01 · Batalhas (na aba Desafios): o registo de vitórias e as batalhas
/// por turnos, a tua vez, à espera e terminadas.
class EcraBatalhas extends ConsumerWidget {
  const EcraBatalhas({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(desafiosProvider).value;
    final flow = FluxoBatalha(context, ref);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Seta ← para voltar ao Jogar (J01), como nos outros ecrãs.
              TopoFormulario(onBack: () => context.popOrGo(Rotas.desafios)),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                child: _Conteudo(data: data, flow: flow),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// O título, os números, os botões e as listas (ou o skeleton).
class _Conteudo extends StatelessWidget {
  const _Conteudo({required this.data, required this.flow});

  final Desafios? data;
  final FluxoBatalha flow;

  @override
  Widget build(BuildContext context) {
    final data = this.data;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TituloAba(
          title: 'Batalhas',
          icon: Icones.plus,
          semanticLabel: 'Desafiar um amigo',
          onPressed: () => context.push(Rotas.amigos),
        ),
        if (data == null)
          const Padding(
            padding: EdgeInsets.only(top: 16),
            child: ListaEsqueleto(header: true),
          )
        else ...[
          const SizedBox(height: 16),
          CartaoNumeros(
            items: [
              (value: '${data.wins}', label: 'vitórias', flame: false),
              (value: '${data.losses}', label: 'derrotas', flame: false),
              (value: '${data.streak}', label: 'seguidas', flame: true),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: Botao(
                  label: 'Batalha rápida',
                  compact: true,
                  onPressed: flow.quick,
                ),
              ),
              Expanded(
                child: Botao(
                  label: 'Desafiar amigo',
                  compact: true,
                  variant: TipoBotao.tonal,
                  onPressed: () => context.push(Rotas.amigos),
                ),
              ),
            ],
          ),
          ..._sections(data),
        ],
      ],
    );
  }

  /// As três listas; uma secção sem batalhas não aparece.
  List<Widget> _sections(Desafios data) {
    const titles = {
      FaseBatalha.tuaVez: 'A TUA VEZ',
      FaseBatalha.espera: 'À ESPERA DO ADVERSÁRIO',
      FaseBatalha.terminada: 'TERMINADAS',
    };
    final sections = <Widget>[];
    for (final MapEntry(key: phase, value: title) in titles.entries) {
      final battles = data.battles.where((b) => b.phase == phase);
      if (battles.isEmpty) continue;
      // 20 dp por cima da primeira secção, 16 das outras.
      sections.add(TituloSeccao(title, top: sections.isEmpty ? 20 : 16));
      sections.addAll([for (final b in battles) _LinhaBatalha(battle: b)]);
    }
    return sections;
  }
}

/// Uma batalha da lista, com a ação da fase dela.
class _LinhaBatalha extends ConsumerWidget {
  const _LinhaBatalha({required this.battle});

  final Batalha battle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(desafiosProvider).value!;
    final person = data.person(battle.opponentId);
    final category =
        ref.watch(catalogoTemasProvider).value?.byId(battle.category).name ??
        '';
    final flow = FluxoBatalha(context, ref);
    final score = '${battle.myScore}–${battle.theirScore}';
    final muted = Tipografia.bodySmall.copyWith(
      height: 1.2,
      color: Cores.onSurfaceVariant,
    );
    return LinhaPessoa(
      avatar: AvatarPessoa(person),
      name: person.name,
      score: battle.phase == FaseBatalha.tuaVez ? score : null,
      subtitle: switch (battle.phase) {
        FaseBatalha.tuaVez =>
          '$category, ronda ${battle.round} de ${battle.rounds}',
        FaseBatalha.espera => '$category, ${battle.sent ?? ''}',
        FaseBatalha.terminada when battle.won => 'Ganhaste $score',
        FaseBatalha.terminada when battle.myScore == battle.theirScore =>
          'Empate $score',
        FaseBatalha.terminada => 'Perdeste $score',
      },
      trailing: switch (battle.phase) {
        FaseBatalha.tuaVez => BotaoPequeno(
          label: 'Jogar',
          semanticLabel: 'Jogar contra ${person.withArticle}',
          onPressed: () => flow.resume(battle),
        ),
        FaseBatalha.espera => Semantics(
          label: 'Faltam ${battle.expires}',
          excludeSemantics: true,
          child: Row(
            spacing: 4,
            children: [
              const Icone(
                Icones.clock,
                size: 16,
                color: Cores.onSurfaceVariant,
                strokeWidth: 1.8,
              ),
              Text(battle.expires ?? '', style: muted),
            ],
          ),
        ),
        FaseBatalha.terminada => BotaoPequeno(
          label: 'Revanche',
          semanticLabel: 'Revanche contra ${person.withArticle}',
          icon: Icones.refresh,
          variant: TipoBotaoPequeno.text,
          onPressed: () => flow.challenge(person.id, category: battle.category),
        ),
      },
    );
  }
}
