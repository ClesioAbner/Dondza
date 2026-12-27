import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/imagens.dart';
import '../../design/design.dart';
import 'data/repositorio_inicio.dart';
import 'domain/resumo_inicio.dart';
import 'widgets/cabecalho_inicio.dart';
import 'widgets/cartao_continuar.dart';
import 'widgets/cartao_sala.dart';

/// Home (Início): a raiz da aba Início. A barra de baixo vem das abas
/// (`EstruturaAbas`); este ecrã desenha só o conteúdo.
///
/// Os destinos que o fluxo novo ainda não tem (salas e duelos) abrem por
/// agora os ecrãs antigos equivalentes.
class EcraInicio extends ConsumerWidget {
  const EcraInicio({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resumo = ref.watch(resumoInicioProvider);
    // O esqueleto, o vazio e o sem rede têm desenho próprio no fluxo (SkHome,
    // HomeVazio, SemLigacao) e chegam na etapa deles; até lá, os estados
    // gerais.
    return switch (resumo) {
      AsyncData(:final value) => _Conteudo(value),
      AsyncError() => SafeArea(
        child: ErroCarregar(
          onTentar: () => ref.invalidate(resumoInicioProvider),
        ),
      ),
      _ => const ACarregar(),
    };
  }
}

class _Conteudo extends StatelessWidget {
  const _Conteudo(this.resumo);

  final ResumoInicio resumo;

  /// O `--d` de cada bloco que entra a subir.
  static const _atrasoCartao = Duration(milliseconds: 80);
  static const _atrasoBaixo = Duration(milliseconds: 160);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Margem.abas, 4, Margem.abas, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CabecalhoInicio(
              resumo: resumo,
              onPerfil: () => context.go(Rotas.perfil),
            ).entrar(context),
            const SizedBox(height: 14),
            CartaoContinuar(
              licao: resumo.continuar,
              onContinuar: () =>
                  context.push(Rotas.caminho(resumo.continuar.idDisciplina)),
            ).entrar(context, atraso: _atrasoCartao),
            const SizedBox(height: 18),
            Semantics(
              header: true,
              child: const Text('Disciplinas', style: Letra.seccao),
            ),
            const SizedBox(height: 8),
            _Disciplinas(resumo.disciplinas),
            const SizedBox(height: 16),
            CartaoSala(onTap: () => context.push(Rotas.criarSala))
                .entrar(context, atraso: _atrasoBaixo),
            const SizedBox(height: 10),
            CartaoDuelo(onTap: () => context.push(Rotas.bandeiras))
                .entrar(context, atraso: _atrasoBaixo),
          ],
        ),
      ),
    );
  }
}

/// As 3 disciplinas em destaque e «Ver todas», lado a lado.
class _Disciplinas extends StatelessWidget {
  const _Disciplinas(this.disciplinas);

  final List<DisciplinaDestaque> disciplinas;

  @override
  Widget build(BuildContext context) {
    void abrir(String id) => context.push(Rotas.disciplina(id));
    return Row(
      children: [
        for (final disciplina in disciplinas) ...[
          Expanded(
            child: CartaoDisciplina(
              nome: disciplina.nome,
              imagem: Imagens.file(disciplina.icone),
              onTap: () => abrir(disciplina.id),
            ),
          ),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: CartaoDisciplina.verTodas(
            onTap: () => context.push(Rotas.disciplinas),
          ),
        ),
      ],
    );
  }
}
