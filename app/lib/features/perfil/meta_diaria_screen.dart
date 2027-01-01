import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/conta/controlador_conta.dart';
import '../../core/relogio.dart';
import '../../design/design.dart';
import '../progresso/controlador_registo.dart';
import '../progresso/domain/registo_estudo.dart';
import '../progresso/ritmo_estudo.dart';
import 'widgets/lapis_meta.dart';
import 'widgets/semana_meta.dart';

/// Meta diária (`2-meta-diaria`): 5, 10, 20 ou 30 perguntas, com os lápis
/// do Progresso e os minutos da pessoa (a média dos últimos 30 dias; sem
/// dados, 35 segundos por pergunta). «Guardar» fica cinzento enquanto nada
/// mudar.
class EcraMetaDiaria extends ConsumerStatefulWidget {
  const EcraMetaDiaria({super.key});

  static const metas = [5, 10, 20, 30];

  @override
  ConsumerState<EcraMetaDiaria> createState() => _EstadoMetaDiaria();
}

class _EstadoMetaDiaria extends ConsumerState<EcraMetaDiaria> {
  late final int _guardada =
      ref.read(contaProvider).perfil?.metaDiaria ?? EcraMetaDiaria.metas[1];
  late var _meta = _guardada;

  @override
  Widget build(BuildContext context) {
    final segundos = ref.watch(segundosPorPerguntaProvider);
    final minutos = (_meta * segundos / 60).round().clamp(1, 999);
    final registo = ref.watch(registoProvider);
    final hoje = diaDe(ref.watch(relogioProvider)());
    final seguidos = diasSeguidos(registo, hoje: hoje);

    return EcraPasso(
      titulo: 'Meta diária',
      onVoltar: () => context.voltarOuIr(Rotas.definicoes),
      filhos: [
        _Numero(meta: _meta, minutos: minutos),
        const SizedBox(height: 20),
        LapisMeta(
          metas: EcraMetaDiaria.metas,
          escolhida: _meta,
          onEscolher: (meta) => setState(() => _meta = meta),
        ),
        const SizedBox(height: 28),
        Row(
          children: [
            Expanded(
              child: Text('Esta semana', style: context.letra.tituloCartao),
            ),
            Text(
              seguidos == 1 ? '1 dia seguido' : '$seguidos dias seguidos',
              style: context.letra.corpo,
            ),
          ],
        ),
        const SizedBox(height: 10),
        SemanaMeta(registo: registo, hoje: hoje, meta: _guardada),
        const SizedBox(height: 16),
        const Spacer(),
      ],
      rodape: Botao('Guardar', onTap: _meta == _guardada ? null : _guardar),
    );
  }

  void _guardar() {
    ref
        .read(contaProvider.notifier)
        .actualizar((p) => p.copyWith(metaDiaria: _meta));
    context.voltarOuIr(Rotas.definicoes);
  }
}

/// «10 perguntas por dia, cerca de 6 minutos».
class _Numero extends StatelessWidget {
  const _Numero({required this.meta, required this.minutos});

  final int meta;
  final int minutos;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$meta perguntas por dia, cerca de $minutos minutos',
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '$meta',
            style: context.letra.pergunta.copyWith(
              fontSize: 112,
              height: 1,
              letterSpacing: -6,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'perguntas por dia',
                    style: context.letra.tituloCartao.copyWith(fontSize: 22),
                  ),
                  Text(
                    minutos == 1
                        ? 'cerca de 1 minuto'
                        : 'cerca de $minutos minutos',
                    style: context.letra.corpo.copyWith(fontSize: 17),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
