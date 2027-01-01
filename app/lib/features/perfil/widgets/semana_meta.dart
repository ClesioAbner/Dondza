import 'package:material_ui/material_ui.dart';

import '../../../core/conta/lembretes.dart';
import '../../../core/relogio.dart';
import '../../../design/design.dart';
import '../../progresso/domain/registo_estudo.dart';

/// «Esta semana», de segunda a domingo: o dia com a meta feita tem o visto
/// verde; hoje, por fazer, um anel laranja com as que já fez; os outros,
/// apagados.
class SemanaMeta extends StatelessWidget {
  const SemanaMeta({
    super.key,
    required this.registo,
    required this.hoje,
    required this.meta,
  });

  final List<DiaEstudo> registo;
  final DateTime hoje;
  final int meta;

  static const _lado = 40.0;

  @override
  Widget build(BuildContext context) {
    final segunda = DateTime(
      hoje.year,
      hoje.month,
      hoje.day - hoje.weekday + 1,
    );
    final porDia = {for (final d in registo) diaDe(d.dia): d.respostas};
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.cores.cartao,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: context.cores.contornoBloco),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < 7; i++)
              _Dia(
                dia: DateTime(segunda.year, segunda.month, segunda.day + i),
                hoje: hoje,
                feitas:
                    porDia[DateTime(
                      segunda.year,
                      segunda.month,
                      segunda.day + i,
                    )] ??
                    0,
                meta: meta,
              ),
          ],
        ),
      ),
    );
  }
}

class _Dia extends StatelessWidget {
  const _Dia({
    required this.dia,
    required this.hoje,
    required this.feitas,
    required this.meta,
  });

  final DateTime dia;
  final DateTime hoje;
  final int feitas;
  final int meta;

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;
    final feita = feitas >= meta;
    final eHoje = diaDe(dia) == diaDe(hoje);
    final nome = Lembretes.nomesDias[dia.weekday - 1];
    final estado = feita
        ? 'meta feita'
        : eHoje
        ? '$feitas de $meta, hoje'
        : 'por fazer';
    return Semantics(
      label: '$nome: $estado',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: SemanaMeta._lado,
            height: SemanaMeta._lado,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: feita
                  ? cores.verdeCheio
                  : eHoje
                  ? cores.cartao
                  : cores.apagado,
              border: !feita && eHoje
                  ? Border.all(color: Cor.laranja, width: 2)
                  : null,
            ),
            child: feita
                ? const Icone(Icones.certo, cor: CorExtra.branco, tamanho: 20)
                : eHoje
                ? Text(
                    '$feitas',
                    style: context.letra.contador.copyWith(color: cores.texto),
                  )
                : null,
          ),
          const SizedBox(height: 6),
          Text(
            Lembretes.letrasDias[dia.weekday - 1],
            style: context.letra.legenda.copyWith(
              fontWeight: eHoje ? FontWeight.w800 : null,
              color: eHoje ? cores.texto : cores.textoSecundario,
            ),
          ),
        ],
      ),
    );
  }
}
