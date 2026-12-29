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
import 'controlador_registo.dart';
import 'data/repositorio_mapa.dart';
import 'domain/boletim.dart';
import 'domain/mapa_mocambique.dart';
import 'domain/registo_estudo.dart';
import 'domain/viagem.dart';
import 'widgets/cartao_boletim.dart';
import 'widgets/lapis_semana.dart';
import 'widgets/mapa_viagem.dart';

/// A aba Progresso (`5-progresso`): uma viagem por Moçambique, de Maputo a
/// Pemba, uma província por etapa de XP; por baixo, um lápis por dia, o
/// boletim do mês e o Dondo a sugerir a disciplina mais fraca.
///
/// O XP é o mesmo do Perfil (contado no servidor; por agora, dados de
/// exemplo). Sem XP ainda, só o mapa por pintar e «Partir».
class EcraProgresso extends ConsumerWidget {
  const EcraProgresso({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final numeros = ref.watch(numerosPerfilProvider);
    final mapa = ref.watch(mapaMocambiqueProvider);
    if (numeros.hasError || mapa.hasError) {
      return SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Margem.abas),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const TituloAba('Progresso'),
              Expanded(
                child: ErroCarregar(
                  onTentar: () => ref
                    ..invalidate(numerosPerfilProvider)
                    ..invalidate(mapaMocambiqueProvider),
                ),
              ),
            ],
          ),
        ),
      );
    }
    if (numeros.value case final n? when mapa.value != null) {
      final viagem = Viagem(xp: n.xp);
      return viagem.porComecar
          ? _Comecar(mapa: mapa.value!, viagem: viagem)
          : _Progresso(mapa: mapa.value!, viagem: viagem);
    }
    return const SafeArea(bottom: false, child: ACarregar());
  }
}

/// O topo verde-mar com o título e o mapa; a viagem em curso leva ao lado
/// «Chegaste à Beira», a barra e quanto falta.
class _TopoMapa extends StatelessWidget {
  const _TopoMapa({required this.mapa, required this.viagem});

  final MapaMocambique mapa;
  final Viagem viagem;

  /// O mapa a 1:1 começa 18 abaixo da barra de estado; o topo acaba 12
  /// abaixo dele.
  static const _cimaMapa = 18.0;
  static const _altura = _cimaMapa + 452 + MapaViagem.espessura + 14;

  @override
  Widget build(BuildContext context) {
    final cima = MediaQuery.paddingOf(context).top;
    final aComecar = viagem.porComecar;
    return Container(
      height: cima + _altura,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: CorExtra.mar,
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned.fill(child: CustomPaint(painter: OndasMar())),
          Positioned(
            left: aComecar ? 34 : Margem.abas,
            top: cima + _cimaMapa,
            child: MapaViagem(mapa: mapa, viagem: viagem),
          ),
          Positioned(
            left: Margem.abas,
            top: cima + 4,
            child: Semantics(
              header: true,
              child: Text(
                'Progresso',
                style: Letra.tituloAba.copyWith(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1.2,
                ),
              ),
            ),
          ),
          if (!aComecar)
            Positioned(
              right: 14,
              top: cima + 256,
              width: 128,
              child: _OndeEstas(viagem).entrar(context),
            ),
        ],
      ),
    );
  }
}

/// «Chegaste à / Beira», a barra laranja e «Faltam 80 XP para Chimoio».
class _OndeEstas extends StatelessWidget {
  const _OndeEstas(this.viagem);

  final Viagem viagem;

  @override
  Widget build(BuildContext context) {
    // O mapa já diz isto ao leitor de ecrã.
    return ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Chegaste ${viagem.actual.preposicao}',
            style: Letra.corpo.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Cor.textoSecundario,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              viagem.actual.cidade,
              style: Letra.tituloAba.copyWith(
                fontSize: 44,
                fontWeight: FontWeight.w900,
                letterSpacing: -1.6,
                height: 1.1,
              ),
            ),
          ),
          const SizedBox(height: 10),
          BarraProgresso(
            valor: viagem.fraccao,
            rotulo: viagem.textoFalta,
            altura: 8,
            cor: Cor.laranja,
            corFundo: CorExtra.branco,
          ),
          const SizedBox(height: 12),
          Text(
            viagem.textoFalta,
            style: Letra.botao.copyWith(fontSize: 16, height: 1.2),
          ),
        ],
      ),
    );
  }
}

class _Progresso extends ConsumerStatefulWidget {
  const _Progresso({required this.mapa, required this.viagem});

  final MapaMocambique mapa;
  final Viagem viagem;

  @override
  ConsumerState<_Progresso> createState() => _EstadoProgresso();
}

class _EstadoProgresso extends ConsumerState<_Progresso> {
  var _periodo = Periodo.semana;

  @override
  Widget build(BuildContext context) {
    final resumo = ResumoProgresso.de(
      ref.watch(registoProvider),
      periodo: _periodo,
      hoje: ref.watch(relogioProvider)(),
      meta: 0,
    );
    final semana = _periodo == Periodo.semana;
    final quantas = resumo.perguntas == 1
        ? '1 pergunta'
        : '${resumo.perguntas} perguntas';
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TopoMapa(mapa: widget.mapa, viagem: widget.viagem),
          Padding(
            padding: const EdgeInsets.fromLTRB(Margem.abas, 20, 8, 0),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      semana ? '$quantas esta semana' : '$quantas em 30 dias',
                      style: Letra.titulo.copyWith(fontSize: 22),
                    ),
                  ),
                ),
                Tocavel(
                  rotulo: semana ? 'Ver 30 dias' : 'Ver 7 dias',
                  onTap: () => setState(
                    () => _periodo = semana ? Periodo.mes : Periodo.semana,
                  ),
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: Altura.toque,
                      minHeight: Altura.toque,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    alignment: Alignment.center,
                    child: Text(
                      semana ? '30 dias' : '7 dias',
                      style: Letra.botao.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Cor.verde,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Margem.abas, 18, Margem.abas, 0),
            child: LapisSemana(
              // Outro período cresce outra vez.
              key: ValueKey(_periodo),
              barras: resumo.barras,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: Margem.abas),
            child: _BoletimEDondo(),
          ),
        ],
      ),
    );
  }
}

/// Conta nova: o mapa por pintar, «A viagem começa em Maputo» e «Partir»,
/// sempre à vista por baixo.
class _Comecar extends StatelessWidget {
  const _Comecar({required this.mapa, required this.viagem});

  final MapaMocambique mapa;
  final Viagem viagem;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TopoMapa(mapa: mapa, viagem: viagem),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Margem.ecra,
                    18,
                    Margem.ecra,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'A viagem começa ${viagem.actual.naCidade}',
                            maxLines: 1,
                            style: Letra.tituloAba.copyWith(
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -1.2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Cada ${RegrasViagem.xpPorEtapa} XP abre uma '
                        'província, até ${viagem.rota.last.cidade}.',
                        style: Letra.corpo.copyWith(
                          fontSize: 17,
                          color: Cor.textoSecundario,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Margem.ecra, 12, Margem.ecra, 16),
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
      padding: const EdgeInsets.only(top: 24),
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
                      'Marrar $nome',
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
