import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/relogio.dart';
import '../../design/design.dart';
import '../disciplinas/data/repositorio_quiz.dart';
import '../disciplinas/domain/disciplina.dart';
import '../inicio/domain/resumo_inicio.dart';
import '../perfil/data/repositorio_numeros.dart';
import '../perfil/domain/numeros_perfil.dart';
import 'controlador_registo.dart';
import 'domain/boletim.dart';
import 'domain/registo_estudo.dart';
import 'domain/viagem.dart';
import 'widgets/cartao_boletim.dart';
import 'widgets/cartao_viagem.dart';
import 'widgets/grafico_barras.dart';

/// A aba Progresso, em cartões brancos como os do Perfil: os números do
/// período, a viagem por Moçambique (uma província por etapa de XP), as
/// barras por dia ou por semana e o boletim do mês.
///
/// O XP é o mesmo do Perfil (contado no servidor; por agora, dados de
/// exemplo). Sem XP ainda, só a viagem por começar e «Partir».
class EcraProgresso extends ConsumerWidget {
  const EcraProgresso({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      bottom: false,
      child: switch (ref.watch(numerosPerfilProvider)) {
        AsyncData(:final value) => _Progresso(value),
        AsyncError() => Padding(
          padding: const EdgeInsets.symmetric(horizontal: Margem.abas),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const TituloAba('Progresso'),
              Expanded(
                child: ErroCarregar(
                  onTentar: () => ref.invalidate(numerosPerfilProvider),
                ),
              ),
            ],
          ),
        ),
        _ => const ACarregar(),
      },
    );
  }
}

class _Progresso extends ConsumerStatefulWidget {
  const _Progresso(this.numeros);

  final NumerosPerfil numeros;

  @override
  ConsumerState<_Progresso> createState() => _EstadoProgresso();
}

class _EstadoProgresso extends ConsumerState<_Progresso> {
  var _periodo = Periodo.semana;

  static const _margens = EdgeInsets.fromLTRB(Margem.abas, 4, Margem.abas, 24);

  @override
  Widget build(BuildContext context) {
    final viagem = Viagem(xp: widget.numeros.xp);
    if (viagem.porComecar) return _Comecar(viagem);
    final resumo = ResumoProgresso.de(
      ref.watch(registoProvider),
      periodo: _periodo,
      hoje: ref.watch(relogioProvider)(),
      meta: 0,
    );
    final semana = _periodo == Periodo.semana;
    return SingleChildScrollView(
      padding: _margens,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TituloAba('Progresso'),
          const SizedBox(height: 8),
          Segmentos(
            escolhida: _periodo.index,
            opcoes: const [Segmento('7 dias'), Segmento('30 dias')],
            onEscolher: (i) => setState(() => _periodo = Periodo.values[i]),
          ),
          const SizedBox(height: 14),
          CartaoNumeros([
            (
              '${resumo.perguntas}',
              resumo.perguntas == 1 ? 'pergunta' : 'perguntas',
            ),
            (resumo.textoCertas, 'certas'),
            ('${widget.numeros.diasSeguidos}', widget.numeros.rotuloDias),
          ]).entrar(context),
          const SizedBox(height: 12),
          CartaoViagem(viagem).entrar(context, atraso: _atraso),
          const SizedBox(height: 12),
          GraficoBarras(
            // Outro período cresce outra vez.
            key: ValueKey(_periodo),
            titulo: semana ? 'Perguntas por dia' : 'Perguntas por semana',
            barras: resumo.barras,
          ),
          const _BoletimEDondo(),
        ],
      ),
    );
  }

  static const _atraso = Duration(milliseconds: 60);
}

/// Conta nova: a viagem por começar e «Partir», sempre à vista por baixo.
class _Comecar extends StatelessWidget {
  const _Comecar(this.viagem);

  final Viagem viagem;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(Margem.abas, 4, Margem.abas, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const TituloAba('Progresso'),
                const SizedBox(height: 14),
                CartaoViagem(viagem).entrar(context),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Margem.ecra, 8, Margem.ecra, 16),
          child: Botao(
            'Partir',
            relevo: true,
            onTap: () => context.go(Rotas.percebe(ResumoInicio.primeira)),
          ),
        ),
      ],
    );
  }
}

/// O boletim do mês e, por baixo, o Dondo a sugerir a disciplina mais
/// fraca. Sem nenhuma disciplina com 10 respostas, nada disto aparece.
class _BoletimEDondo extends ConsumerWidget {
  const _BoletimEDondo();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final boletim = Boletim.de(
      ref.watch(registoProvider),
      hoje: ref.watch(relogioProvider)(),
    );
    if (boletim == null) return const SizedBox.shrink();
    final disciplinas = <String, Disciplina>{
      for (final d in ref.watch(disciplinasProvider).value ?? <Disciplina>[])
        d.id: d,
    };
    final fraca = boletim.maisFraca;
    final nome = disciplinas[fraca.disciplina]?.nome ?? fraca.disciplina;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CartaoBoletim(boletim: boletim, disciplinas: disciplinas),
          const SizedBox(height: 40),
          Row(
            children: [
              const ExcludeSemantics(
                child: DondoReaccao(
                  EstadoDondo.espera,
                  pose: PoseDondo.le,
                  tamanho: 112,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pedidoDeAjuda(fraca.disciplina, nome),
                      style: Letra.tituloCartao.copyWith(
                        fontSize: 19,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Botao(
                      'Praticar $nome',
                      relevo: true,
                      onTap: () => context.go(Rotas.percebe(fraca.disciplina)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
