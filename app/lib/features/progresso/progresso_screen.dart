import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../design/design.dart';
import '../caminho/controlador_caminho.dart';
import 'controlador_registo.dart';
import 'domain/registo_estudo.dart';
import 'widgets/anel_progresso.dart';
import 'widgets/grafico_barras.dart';

/// Prog7 e Prog30: a aba Progresso. As perguntas do período no anel, as
/// barras por dia ou por semana, a meta cumprida e as respostas certas.
/// Sem nada respondido ainda, o ProgVazio.
class EcraProgresso extends ConsumerStatefulWidget {
  const EcraProgresso({super.key});

  @override
  ConsumerState<EcraProgresso> createState() => _EstadoProgresso();
}

class _EstadoProgresso extends ConsumerState<EcraProgresso> {
  var _periodo = Periodo.semana;

  @override
  Widget build(BuildContext context) {
    final resumo = ref.watch(resumoProgressoProvider(_periodo));
    return SafeArea(
      bottom: false,
      child: resumo == null
          ? const _Vazio()
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                Margem.abas,
                4,
                Margem.abas,
                16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _Titulo(),
                  const SizedBox(height: 8),
                  Segmentos(
                    escolhida: _periodo.index,
                    opcoes: const [Segmento('7 dias'), Segmento('30 dias')],
                    onEscolher: (i) =>
                        setState(() => _periodo = Periodo.values[i]),
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: AnelProgresso(
                      // Outro período enche outra vez.
                      key: ValueKey(_periodo),
                      perguntas: resumo.perguntas,
                      fraccao: resumo.taxaCertas,
                    ),
                  ),
                  const SizedBox(height: 14),
                  GraficoBarras(
                    key: ValueKey(_periodo),
                    titulo: _periodo.tituloGrafico,
                    barras: resumo.barras,
                  ).entrar(context),
                  const SizedBox(height: 10),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _Numero('Meta cumprida', resumo.textoMeta),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _Numero(
                            'Respostas certas',
                            resumo.textoCertas,
                          ),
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

/// «Progresso», 48 de altura.
class _Titulo extends StatelessWidget {
  const _Titulo();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: Altura.toque,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Semantics(
          header: true,
          child: const Text('Progresso', style: Letra.tituloAba),
        ),
      ),
    );
  }
}

/// Um cartão pequeno: o rótulo e o número por baixo.
class _Numero extends StatelessWidget {
  const _Numero(this.rotulo, this.valor);

  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$rotulo: $valor',
      container: true,
      excludeSemantics: true,
      child: CartaoProgresso(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(rotulo, style: Letra.legenda),
            Text(valor, style: Letra.destaque.copyWith(fontSize: 20)),
          ],
        ),
      ).entrar(context),
    );
  }
}

/// ProgVazio: ainda sem nada respondido.
class _Vazio extends ConsumerWidget {
  const _Vazio();

  /// A primeira lição é a de Matemática, como no cartão «Continua».
  static const _primeira = 'mat';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final caminhos = ref.watch(caminhosProvider);
    final disciplina = caminhos.keys.firstOrNull ?? _primeira;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Margem.ecra, 4, Margem.ecra, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Titulo(),
          Expanded(
            child: LayoutBuilder(
              builder: (context, limites) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: limites.maxHeight),
                  child: const Center(
                    child: BlocoMascote(
                      imagem: 'masc_sono.png',
                      tamanho: 180,
                      titulo: 'Ainda sem dados',
                      texto: 'Faz a primeira lição para veres a tua evolução.',
                    ),
                  ),
                ),
              ),
            ),
          ),
          Botao(
            'Fazer a primeira lição',
            relevo: true,
            onTap: () => context.push(Rotas.caminho(disciplina)),
          ),
        ],
      ),
    );
  }
}
