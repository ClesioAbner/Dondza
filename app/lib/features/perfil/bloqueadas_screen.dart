import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/conta/controlador_conta.dart';
import '../../core/por_extenso.dart';
import '../../core/relogio.dart';
import '../../design/design.dart';
import '../jogar/data/repositorio_amigos.dart';
import '../jogar/domain/bloqueada.dart';
import 'widgets/desenho_bloqueio.dart';

/// Pessoas bloqueadas (`5-pessoas-bloqueadas`): o desenho, uma linha por
/// pessoa com «Desbloquear» (sem confirmar: o aviso traz «Anular» durante
/// 5 segundos) e «O que quer dizer». Vazia: «Não bloqueaste ninguém».
class EcraBloqueadas extends ConsumerWidget {
  const EcraBloqueadas({super.key});

  static const vazio = 'Não bloqueaste ninguém';

  /// Quanto tempo fica o «Anular».
  static const tempoAnular = Duration(seconds: 5);

  Future<void> _desbloquear(
    BuildContext context,
    WidgetRef ref,
    Bloqueada bloqueada,
  ) async {
    final repositorio = ref.read(repositorioAmigosProvider);
    final mensagens = ScaffoldMessenger.of(context);
    try {
      await repositorio.desbloquear(bloqueada.pessoa.id);
    } on Object {
      avisarEm(mensagens, AvisoErro.semInternet);
      return;
    }
    ref.invalidate(bloqueadasProvider);
    avisarEm(
      mensagens,
      'Desbloqueaste ${bloqueada.pessoa.nome}.',
      accao: 'Anular',
      duracao: tempoAnular,
      onAccao: () async {
        await repositorio.bloquear(bloqueada.pessoa, desde: bloqueada.desde);
        ref.invalidate(bloqueadasProvider);
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pessoas = ref.watch(bloqueadasProvider);
    final perfil = ref.watch(contaProvider).perfil;
    final agora = ref.watch(relogioProvider)();
    final ecra = EcraPasso(
      titulo: 'Pessoas bloqueadas',
      onVoltar: () => context.voltarOuIr(Rotas.privacidade),
      filhos: [
        const SizedBox(height: 8),
        DesenhoBloqueio(perfil: perfil),
        ...switch (pessoas) {
          AsyncData(value: []) => [
            const SizedBox(height: 28),
            const TituloEcra(vazio),
            const SizedBox(height: 8),
            const SubtituloEcra(
              'Se alguém te incomodar, carrega no nome dessa pessoa e '
              'escolhe Bloquear.',
            ),
            const SizedBox(height: 20),
            const _QueQuerDizer(),
          ],
          AsyncData(:final value) => [
            const SizedBox(height: 28),
            GrupoLinhas(
              titulo:
                  'Bloqueaste ${numeroPorExtenso(value.length, feminino: true)}',
              linhas: [
                for (final (i, bloqueada) in value.indexed) ...[
                  if (i > 0) const _Separador(inicio: 74),
                  _LinhaBloqueada(
                    bloqueada,
                    agora: agora,
                    onDesbloquear: () => _desbloquear(context, ref, bloqueada),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 28),
            const TituloGrupo('O que quer dizer'),
            const _QueQuerDizer(),
          ],
          AsyncError() => [
            Expanded(
              child: ErroCarregar(
                onTentar: () => ref.invalidate(bloqueadasProvider),
              ),
            ),
          ],
          _ => [
            const SizedBox(height: 28),
            const Esqueleto.linha(largura: 140, altura: 16),
            const SizedBox(height: 10),
            const EsqueletoCartaoLinha(fim: true),
          ],
        },
        const SizedBox(height: 16),
        const Spacer(),
      ],
    );
    return pessoas is AsyncLoading ? ZonaEsqueleto(child: ecra) : ecra;
  }
}

/// «Hélder, Há 18 dias», e «Desbloquear».
class _LinhaBloqueada extends StatelessWidget {
  const _LinhaBloqueada(
    this.bloqueada, {
    required this.agora,
    required this.onDesbloquear,
  });

  final Bloqueada bloqueada;
  final DateTime agora;
  final VoidCallback onDesbloquear;

  @override
  Widget build(BuildContext context) {
    final pessoa = bloqueada.pessoa;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
      child: Row(
        children: [
          Avatar(
            id: pessoa.id,
            nome: pessoa.nome,
            foto: pessoa.foto,
            tamanho: 44,
            descricao: '',
          ),
          const SizedBox(width: 14),
          Expanded(
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(pessoa.nome, style: context.letra.tituloCartao),
                  Text(
                    bloqueada.quando(agora),
                    style: context.letra.corpo.copyWith(fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          BotaoNaLinha(
            'Desbloquear',
            rotulo: 'Desbloquear ${pessoa.nome}',
            onTap: onDesbloquear,
          ),
        ],
      ),
    );
  }
}

/// «O que quer dizer»: as três consequências de bloquear.
class _QueQuerDizer extends StatelessWidget {
  const _QueQuerDizer();

  @override
  Widget build(BuildContext context) {
    return const GrupoLinhas(
      linhas: [
        LinhaGrupo(
          icone: Icones.desafio,
          titulo: 'Não te podem desafiar',
          subtitulo: 'Nem entrar nas tuas salas.',
        ),
        _Separador(inicio: 54),
        LinhaGrupo(
          icone: Icones.pessoas,
          titulo: 'Na turma não se vêem',
          subtitulo: 'Aparecem como «Colega».',
        ),
        _Separador(inicio: 54),
        LinhaGrupo(
          icone: Icones.sino,
          titulo: 'Ninguém é avisado',
          subtitulo: 'Podes voltar atrás quando quiseres.',
        ),
      ],
    );
  }
}

class _Separador extends StatelessWidget {
  const _Separador({required this.inicio});

  final double inicio;

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: inicio,
      color: context.cores.separador,
    );
  }
}
