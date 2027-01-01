import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import '../caminho/passo_em_curso.dart';
import '../inicio/domain/resumo_inicio.dart';
import '../progresso/controlador_registo.dart';
import '../progresso/domain/registo_estudo.dart';
import 'domain/relatorio.dart';
import 'relatorio_dia.dart';

/// Relatório do dia (`3-relatorio-do-dia`): o dia, quanto falta para a
/// meta, as certas e as falhadas em traços, cada disciplina e o passo para
/// amanhã. O botão abre o passo em curso; «Ver a semana», o Progresso.
class EcraRelatorio extends ConsumerWidget {
  const EcraRelatorio({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final relatorio = ref.watch(relatorioDiaProvider);
    final valor = relatorio.value;
    final ecra = EcraPasso(
      titulo: 'Relatório do dia',
      onVoltar: () => context.voltarOuIr(Rotas.perfil),
      filhos: switch (relatorio) {
        AsyncData(:final value) => [
          ..._conteudo(context, value),
          const SizedBox(height: 16),
          const Spacer(),
        ],
        AsyncError() => [
          Expanded(
            child: ErroCarregar(
              onTentar: () => ref.invalidate(relatorioDiaProvider),
            ),
          ),
        ],
        _ => _esqueleto,
      },
      rodape: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (valor != null)
            Botao(
              valor.metaFeita
                  ? 'Continuar a marrar'
                  : 'Fazer as ${valor.faltam} que faltam',
              onTap: () => _marrar(context, ref, valor),
            ),
          const SizedBox(height: 4),
          Botao.texto('Ver a semana', onTap: () => context.go(Rotas.progresso)),
        ],
      ),
    );
    return relatorio is AsyncLoading ? ZonaEsqueleto(child: ecra) : ecra;
  }

  /// O passo em curso da disciplina onde falhou mais; sem falhas, a última
  /// em que marrou.
  void _marrar(BuildContext context, WidgetRef ref, RelatorioDia relatorio) {
    final disciplina =
        relatorio.disciplinaAmanha ??
        ultimaDisciplina(ref.read(registoProvider)) ??
        ResumoInicio.primeira;
    context.push(ref.passoEmCurso(disciplina));
  }

  /// A carregar: o cartão do dia e duas disciplinas, em cinzento.
  static final List<Widget> _esqueleto = [
    const SizedBox(height: 8),
    const _EsqueletoDia(),
    const SizedBox(height: 28),
    const Esqueleto.linha(largura: 160, altura: 16),
    for (var i = 0; i < 2; i++)
      const Padding(
        padding: EdgeInsets.only(top: 10),
        child: EsqueletoCartaoLinha(fim: true),
      ),
    const Spacer(),
  ];

  List<Widget> _conteudo(BuildContext context, RelatorioDia relatorio) {
    final conselho = relatorio.conselho;
    return [
      const SizedBox(height: 8),
      _CartaoDia(relatorio).entrar(context),
      if (relatorio.linhas.isNotEmpty) ...[
        const SizedBox(height: 28),
        const _TituloSeccao('O que marraste'),
        _Disciplinas(relatorio.linhas).entrar(context),
      ],
      if (conselho != null) ...[
        const SizedBox(height: 28),
        const _TituloSeccao('Para amanhã'),
        _ParaAmanha(conselho).entrar(context),
      ],
    ];
  }
}

/// «O que marraste», «Para amanhã»: 20, peso 800.
class _TituloSeccao extends StatelessWidget {
  const _TituloSeccao(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        header: true,
        child: Text(texto, style: context.letra.titulo.copyWith(fontSize: 20)),
      ),
    );
  }
}

/// O cartão de cima: o número do dia e o dia da semana, a frase da meta,
/// os traços e a legenda. A faixa de capulana só no tema claro.
class _CartaoDia extends StatelessWidget {
  const _CartaoDia(this.relatorio);

  final RelatorioDia relatorio;

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: cores.cartao,
        borderRadius: BorderRadius.circular(Raio.cartaoGrande),
        border: Border.all(color: cores.contornoCartao),
        boxShadow: Sombra.suave,
      ),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (cores.capulana) const FaixaCapulana(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _CabecaDia(relatorio),
                  const SizedBox(height: 18),
                  TracosRespostas(
                    certas: relatorio.certas,
                    falhadas: relatorio.falhadas,
                    total: relatorio.meta,
                  ),
                  if (!relatorio.semRespostas) ...[
                    const SizedBox(height: 12),
                    _Legenda(relatorio),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// «30 quarta | Faltam 2 para a meta, 8 de 10, em 7 minutos».
class _CabecaDia extends StatelessWidget {
  const _CabecaDia(this.relatorio);

  final RelatorioDia relatorio;

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;
    final letra = context.letra;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${relatorio.dia.day}',
                style: letra.pergunta.copyWith(
                  fontSize: 64,
                  height: 1.05,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -3,
                ),
              ),
              Text(
                relatorio.diaSemana,
                style: letra.tituloCartao.copyWith(
                  fontSize: 17,
                  color: cores.diaRelatorio,
                ),
              ),
            ],
          ),
          const SizedBox(width: 18),
          VerticalDivider(width: 1, thickness: 1, color: cores.separador),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  relatorio.titulo,
                  style: letra.tituloAba.copyWith(height: 1.15),
                ),
                const SizedBox(height: 4),
                Text(
                  relatorio.resumo,
                  style: letra.corpo.copyWith(fontSize: 17),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// «● 6 certas  ● 2 falhadas»: os números por escrito, além da cor.
class _Legenda extends StatelessWidget {
  const _Legenda(this.relatorio);

  final RelatorioDia relatorio;

  @override
  Widget build(BuildContext context) {
    final certas = relatorio.certas;
    final falhadas = relatorio.falhadas;
    return Wrap(
      spacing: 18,
      runSpacing: 4,
      children: [
        _Ponto(
          cor: context.cores.verde,
          texto: '$certas ${certas == 1 ? 'certa' : 'certas'}',
        ),
        _Ponto(
          cor: Cor.laranja,
          texto: '$falhadas ${falhadas == 1 ? 'falhada' : 'falhadas'}',
        ),
      ],
    );
  }
}

class _Ponto extends StatelessWidget {
  const _Ponto({required this.cor, required this.texto});

  final Color cor;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(texto, style: context.letra.corpo.copyWith(fontSize: 17)),
      ],
    );
  }
}

/// «O que marraste»: um cartão com uma linha por disciplina.
class _Disciplinas extends StatelessWidget {
  const _Disciplinas(this.linhas);

  final List<LinhaRelatorio> linhas;

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;
    return Container(
      decoration: BoxDecoration(
        color: cores.cartao,
        borderRadius: BorderRadius.circular(Raio.cartaoGrande),
        border: Border.all(color: cores.contornoBloco),
      ),
      child: Column(
        children: [
          for (final (i, linha) in linhas.indexed) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                indent: _inicioTexto,
                color: cores.separador,
              ),
            _LinhaDisciplina(linha),
          ],
        ],
      ),
    );
  }

  /// Onde começa o nome (e a linha que separa as disciplinas).
  static const _inicioTexto = 70.0;
}

/// «Matemática, 5 certas em 5», com um traço por resposta.
class _LinhaDisciplina extends StatelessWidget {
  const _LinhaDisciplina(this.linha);

  final LinhaRelatorio linha;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Row(
          children: [
            ExcludeSemantics(
              child: Imagem(linha.imagem, largura: 40, altura: 40),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 8,
                    children: [
                      Text(linha.nome, style: context.letra.tituloCartao),
                      Text(
                        linha.texto,
                        style: context.letra.corpo.copyWith(fontSize: 16),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TracosRespostas(
                    certas: linha.certas,
                    falhadas: linha.falhadas,
                    total: linha.respostas,
                    altura: 8,
                    intervalo: 4,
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

/// «Para amanhã»: o Dondo a ler e o conselho.
class _ParaAmanha extends StatelessWidget {
  const _ParaAmanha(this.conselho);

  final String conselho;

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 20, 16),
      decoration: BoxDecoration(
        color: cores.cartaoConselho,
        borderRadius: BorderRadius.circular(Raio.cartaoGrande),
      ),
      child: Row(
        children: [
          ExcludeSemantics(
            child: Imagem(PoseDondo.le.imagem, largura: 76, altura: 76),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              conselho,
              style: context.letra.opcao.copyWith(height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

/// O [_CartaoDia] a carregar.
class _EsqueletoDia extends StatelessWidget {
  const _EsqueletoDia();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.cores.cartao,
        borderRadius: BorderRadius.circular(Raio.cartaoGrande),
        boxShadow: Sombra.suave,
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Esqueleto.linha(largura: 72, altura: 72),
              SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Esqueleto.linha(altura: 22),
                    SizedBox(height: 10),
                    Esqueleto.linha(largura: 140, altura: 14),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          Esqueleto.linha(altura: 12),
          SizedBox(height: 14),
          Esqueleto.linha(largura: 180, altura: 14),
        ],
      ),
    );
  }
}
