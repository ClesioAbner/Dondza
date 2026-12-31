import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/relogio.dart';
import '../../design/design.dart';
import '../caminho/passo_em_curso.dart';
import '../disciplinas/data/repositorio_quiz.dart';
import '../disciplinas/domain/disciplina.dart';
import '../inicio/domain/resumo_inicio.dart';
import 'controlador_registo.dart';
import 'data/repositorio_mapa.dart';
import 'domain/boletim.dart';
import 'domain/mapa_mocambique.dart';
import 'domain/registo_estudo.dart';
import 'domain/viagem.dart';
import 'passos_feitos.dart';
import 'widgets/cartao_boletim.dart';
import 'widgets/lapis_semana.dart';
import 'widgets/mapa_viagem.dart';

/// A aba Progresso (`5-progresso`): uma viagem por Moçambique, de Maputo a
/// Pemba, uma província por cada 3 passos passados; por baixo, um lápis
/// por dia, o boletim do mês e o Dondo a sugerir a disciplina mais fraca.
///
/// Os passos são os mesmos do Perfil («passos feitos»). Sem passos ainda,
/// só o mapa por pintar e «Partir».
class EcraProgresso extends ConsumerWidget {
  const EcraProgresso({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mapa = ref.watch(mapaMocambiqueProvider);
    if (mapa.hasError) {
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
                  onTentar: () => ref.invalidate(mapaMocambiqueProvider),
                ),
              ),
            ],
          ),
        ),
      );
    }
    if (mapa.value case final mapa?) {
      final viagem = Viagem(passos: ref.watch(passosFeitosProvider));
      return viagem.porComecar
          ? _Comecar(mapa: mapa, viagem: viagem)
          : _Progresso(mapa: mapa, viagem: viagem);
    }
    return const _Esqueleto();
  }
}

/// O topo verde-mar com o título e o mapa; a viagem em curso leva ao lado
/// «Chegaste à Beira», a barra e quanto falta. Sem [mapa] (a carregar), o
/// país em cinzento.
class _TopoMapa extends StatelessWidget {
  const _TopoMapa({required this.mapa, required this.viagem});

  final MapaMocambique? mapa;
  final Viagem? viagem;

  /// O lugar do mapa enquanto carrega.
  static const _larguraMapa = 250.0;
  static const _alturaMapa = 452.0;

  /// O mapa a 1:1 começa 18 abaixo da barra de estado; o topo acaba 12
  /// abaixo dele.
  static const _cimaMapa = 18.0;
  static const _altura = _cimaMapa + 452 + MapaViagem.espessura + 14;

  @override
  Widget build(BuildContext context) {
    final cima = MediaQuery.paddingOf(context).top;
    final mapa = this.mapa;
    final viagem = this.viagem;
    final aComecar = viagem?.porComecar ?? false;
    return Container(
      height: cima + _altura,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: context.cores.mar,
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(painter: OndasMar(cores: context.cores)),
          ),
          Positioned(
            left: aComecar ? 34 : Margem.abas,
            top: cima + _cimaMapa,
            child: mapa != null && viagem != null
                ? MapaViagem(mapa: mapa, viagem: viagem)
                : const Esqueleto(
                    largura: _larguraMapa,
                    altura: _alturaMapa,
                    raio: Raio.cartaoGrande,
                  ),
          ),
          Positioned(
            left: Margem.abas,
            top: cima + 4,
            child: Semantics(
              header: true,
              child: Text(
                'Progresso',
                style: context.letra.tituloAba.copyWith(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1.2,
                ),
              ),
            ),
          ),
          if (viagem != null && !aComecar)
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
            style: context.letra.corpo.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: context.cores.textoSecundario,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              viagem.actual.cidade,
              style: context.letra.tituloAba.copyWith(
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
            corFundo: context.escuro ? context.cores.linha : CorExtra.branco,
          ),
          const SizedBox(height: 12),
          Text(
            viagem.textoFalta,
            style: context.letra.botao.copyWith(fontSize: 16, height: 1.2),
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
      padding: EdgeInsets.only(bottom: MenuDondza.espacoFim(context)),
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
                      style: context.letra.titulo.copyWith(fontSize: 22),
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
                      style: context.letra.botao.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: context.cores.verde,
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

/// O Progresso a carregar: o mar e o título ficam; o mapa, a semana, os
/// lápis e o boletim vão em cinzento.
class _Esqueleto extends StatelessWidget {
  const _Esqueleto();

  @override
  Widget build(BuildContext context) {
    return const ZonaEsqueleto(
      child: SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _TopoMapa(mapa: null, viagem: null),
            Padding(
              padding: EdgeInsets.fromLTRB(Margem.abas, 20, Margem.abas, 0),
              child: Row(
                children: [
                  Esqueleto.linha(largura: 220, altura: 22),
                  Spacer(),
                  Esqueleto.linha(largura: 64, altura: 16),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(Margem.abas, 18, Margem.abas, 0),
              child: Esqueleto(altura: 150, raio: Raio.cartao),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(Margem.abas, 18, Margem.abas, 0),
              child: Esqueleto(altura: 140, raio: Raio.cartaoFoto),
            ),
          ],
        ),
      ),
    );
  }
}

/// Conta nova: o mapa por pintar, «A viagem começa em Maputo» e «Partir»,
/// sempre à vista por baixo.
class _Comecar extends ConsumerWidget {
  const _Comecar({required this.mapa, required this.viagem});

  final MapaMocambique mapa;
  final Viagem viagem;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                            style: context.letra.tituloAba.copyWith(
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -1.2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Cada ${RegrasViagem.passosPorEtapa} passos abrem '
                        'uma província, até ${viagem.rota.last.cidade}.',
                        style: context.letra.corpo.copyWith(
                          fontSize: 17,
                          color: context.cores.textoSecundario,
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
          padding: EdgeInsets.fromLTRB(
            Margem.ecra,
            12,
            Margem.ecra,
            MenuDondza.acima(context) + 16,
          ),
          child: Botao(
            'Partir',
            onTap: () => context.go(ref.passoEmCurso(ResumoInicio.primeira)),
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
          // Um cartão (`3-progresso-ao-descer`), da cor do separador activo
          // do menu; o Dondo assenta no fundo dele.
          Container(
            clipBehavior: Clip.antiAlias,
            padding: const EdgeInsets.fromLTRB(20, 14, 14, 0),
            decoration: BoxDecoration(
              color: CoresMenu.de(context).activoFundo,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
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
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pedidoDeAjuda(fraca.disciplina, nome),
                          style: context.letra.tituloCartao.copyWith(
                            fontSize: 19,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Botao(
                          'Marrar $nome',
                          onTap: () =>
                              context.go(ref.passoEmCurso(fraca.disciplina)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
