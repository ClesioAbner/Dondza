import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import '../caminho/data/repositorio_passos.dart';
import '../caminho/domain/passo.dart';
import '../caminho/passo_em_curso.dart';
import 'controlador_sozinho.dart';
import 'domain/sozinho.dart';
import 'primeiros_passos.dart';

/// O Sozinho (`11-sozinho`): só as disciplinas com passos passados, e só
/// com perguntas desses passos. Escolhe-se uma (ou «Tudo misturado») e
/// quantas perguntas; 20 e 30 só ficam activos se houver perguntas que
/// cheguem. Sem nenhum passo passado: `11-sozinho-sem-passos`.
class EcraSozinho extends ConsumerStatefulWidget {
  const EcraSozinho({super.key});

  @override
  ConsumerState<EcraSozinho> createState() => _EstadoSozinho();
}

class _EstadoSozinho extends ConsumerState<EcraSozinho> {
  var _escolhida = 0;
  var _quantidade = quantidadesSozinho.first;

  void _comecar(OpcaoSozinho opcao) =>
      context.push(Rotas.jogoSozinho(opcao.id, _quantidade));

  @override
  Widget build(BuildContext context) {
    final opcoes = ref.watch(opcoesSozinhoProvider);
    // Ainda sem passos passados: uma página inteira (1-sozinho-sem-passos).
    if (opcoes case AsyncData(value: [])) return const _SemPassos();
    return Scaffold(
      backgroundColor: context.cores.fundo,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Margem.abas),
              child: Topo(
                titulo: 'Sozinho',
                grande: true,
                onVoltar: () => context.voltarOuIr(Rotas.jogar),
              ),
            ),
            Expanded(
              child: switch (opcoes) {
                AsyncData(:final value) => _Escolhas(
                  opcoes: value,
                  escolhida: _escolhida.clamp(0, value.length - 1),
                  quantidade: _quantidade,
                  onEscolher: (i) => setState(() {
                    _escolhida = i;
                    // A quantidade que deixou de chegar volta a 10.
                    if (!value[i].chega(_quantidade)) {
                      _quantidade = quantidadesSozinho.first;
                    }
                  }),
                  onQuantidade: (n) => setState(() => _quantidade = n),
                  onComecar: () =>
                      _comecar(value[_escolhida.clamp(0, value.length - 1)]),
                ),
                AsyncError() => ErroCarregar(
                  onTentar: () => ref.invalidate(opcoesSozinhoProvider),
                ),
                _ => const ZonaEsqueleto(
                  child: _Pagina(
                    lista: EsqueletoLista(
                      linhas: 3,
                      alturaLinha: 61,
                      direita: true,
                      marca: true,
                    ),
                    quantidades: EsqueletoSegmentos(3, claro: true),
                    botao: Esqueleto.botao(),
                  ),
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// A lista das disciplinas, «Quantas perguntas» e «Começar».
class _Escolhas extends StatelessWidget {
  const _Escolhas({
    required this.opcoes,
    required this.escolhida,
    required this.quantidade,
    required this.onEscolher,
    required this.onQuantidade,
    required this.onComecar,
  });

  final List<OpcaoSozinho> opcoes;
  final int escolhida;
  final int quantidade;
  final ValueChanged<int> onEscolher;
  final ValueChanged<int> onQuantidade;
  final VoidCallback onComecar;

  @override
  Widget build(BuildContext context) {
    final opcao = opcoes[escolhida];
    return _Pagina(
      lista: ListaEscolha(
        marca: MarcaEscolha.visto,
        alturaLinha: 61,
        opcoes: [
          for (final o in opcoes)
            LinhaEscolha(
              o.nome,
              icone: IconeModo(o.imagem),
              direita: o.textoPassos,
            ),
        ],
        escolhida: escolhida,
        onEscolher: onEscolher,
      ),
      quantidades: Segmentos.claro(
        tamanhoLetra: 19,
        opcoes: [
          for (final n in quantidadesSozinho)
            Segmento('$n', bloqueado: !opcao.chega(n), rotulo: '$n perguntas'),
        ],
        escolhida: quantidadesSozinho.indexOf(quantidade),
        onEscolher: (i) => onQuantidade(quantidadesSozinho[i]),
      ),
      botao: Botao('Começar', onTap: onComecar),
    );
  }
}

/// O que se vê em Sozinho, com os dados ou a carregar: as duas notas, a
/// [lista], «Quantas perguntas», as [quantidades] e o [botao].
class _Pagina extends StatelessWidget {
  const _Pagina({
    required this.lista,
    required this.quantidades,
    required this.botao,
  });

  final Widget lista;
  final Widget quantidades;
  final Widget botao;

  static TextStyle _cinzento(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 17,
    fontWeight: FontWeight.w400,
    height: 1.35,
    color: context.cores.textoSecundario,
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              Margem.abas,
              10,
              Margem.abas,
              24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    'Só com perguntas dos\npassos que já passaste.',
                    style: _cinzento(context),
                  ),
                ),
                const SizedBox(height: 20),
                lista,
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    'As outras disciplinas aparecem aqui\nquando passares '
                    'o primeiro passo.',
                    style: _cinzento(context),
                  ),
                ),
                const SizedBox(height: 32),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Semantics(
                    header: true,
                    child: Text(
                      'Quantas perguntas',
                      style: context.letra.titulo.copyWith(fontSize: 22),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                quantidades,
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Margem.ecra, 8, Margem.ecra, 8),
          child: botao,
        ),
      ],
    );
  }
}

/// Ainda sem passos passados (`1-sozinho-sem-passos`): a capa, os passos
/// 1 das disciplinas mais usadas, cada um com «Começar», e «Ver todas as
/// disciplinas».
class _SemPassos extends ConsumerWidget {
  const _SemPassos();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final passos = ref.watch(primeirosPassosProvider).value ?? const [];
    final regras =
        ref.watch(regrasPassosProvider).value ?? const RegrasPassos();
    return PaginaAviso(
      topo: CapaPagina(
        titulo: 'Sozinho',
        texto: 'Aqui treinas o que já passaste.',
        pose: PoseDondo.ola,
        onFechar: () => context.voltarOuIr(Rotas.jogar),
      ),
      filhos: [
        const SizedBox(height: 28),
        if (passos.isNotEmpty) ...[
          GrupoLinhas(
            titulo: 'Passa um destes e abre já',
            linhas: [
              for (final (i, passo) in passos.indexed) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: 70,
                    color: context.cores.separador,
                  ),
                _LinhaPrimeiroPasso(
                  passo,
                  onComecar: () =>
                      context.push(ref.passoEmCurso(passo.disciplina)),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              'São ${regras.perguntasPorPasso} perguntas. Passas com '
              '${regras.certasParaPassar} certas.',
              style: context.letra.corpo.copyWith(fontSize: 16),
            ),
          ),
        ],
      ],
      principal: Botao(
        'Ver todas as disciplinas',
        onTap: () => context.go(Rotas.disciplinas),
      ),
    );
  }
}

/// «A ordem das contas, Matemática, passo 1», com «Começar».
class _LinhaPrimeiroPasso extends StatelessWidget {
  const _LinhaPrimeiroPasso(this.passo, {required this.onComecar});

  final PrimeiroPasso passo;
  final VoidCallback onComecar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      child: Row(
        children: [
          ExcludeSemantics(
            child: Imagem(passo.imagem, largura: 40, altura: 40),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(passo.assunto, style: context.letra.tituloCartao),
                  Text(
                    '${passo.nomeDisciplina}, passo 1',
                    style: context.letra.corpo.copyWith(fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          BotaoNaLinha(
            'Começar',
            rotulo: 'Começar ${passo.assunto}',
            onTap: onComecar,
          ),
        ],
      ),
    );
  }
}
