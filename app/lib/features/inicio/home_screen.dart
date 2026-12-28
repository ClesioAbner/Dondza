import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/account/controlador_conta.dart';
import '../../design/design.dart';
import '../disciplinas/data/repositorio_quiz.dart';
import '../disciplinas/domain/caderno.dart';
import '../disciplinas/widgets/pilha_cadernos.dart';
import 'controlador_inicio.dart';
import 'domain/resumo_inicio.dart';
import 'widgets/cabecalho_inicio.dart';
import 'widgets/cartao_continuar.dart';
import 'widgets/cartao_sala.dart';
import 'widgets/linha_duelo.dart';

/// Início (`actualizacao-fluxo → 1-inicio`): a raiz da aba Início. O menu
/// de baixo vem das abas (`EstruturaAbas`); este ecrã desenha só o
/// conteúdo, com scroll quando não cabe.
class EcraInicio extends ConsumerWidget {
  const EcraInicio({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perfil = ref.watch(contaProvider.select((conta) => conta.profile));
    if (perfil == null) return const SizedBox.shrink();
    final resumo = ref.watch(resumoInicioProvider);
    return SafeArea(
      bottom: false,
      child: switch (resumo) {
        AsyncValue(:final value?) => _Conteudo(
          resumo: value,
          cabecalho: CabecalhoInicio(
            perfil: perfil,
            onPerfil: () => context.go(Rotas.perfil),
          ),
        ),
        // Tenta ler outra vez o catálogo; o resto recalcula-se a partir dele.
        AsyncError() => ErroCarregar(
          onTentar: () => ref.invalidate(disciplinasProvider),
        ),
        _ => const ACarregar(),
      },
    );
  }
}

class _Conteudo extends StatelessWidget {
  const _Conteudo({required this.resumo, required this.cabecalho});

  final ResumoInicio resumo;
  final Widget cabecalho;

  /// O `--d` de cada bloco que entra a subir.
  static const _atrasoCartao = Duration(milliseconds: 80);
  static const _atrasoBaixo = Duration(milliseconds: 160);

  /// Tocar num caderno abre sempre a explicação do tema (Percebe).
  static void _abrir(BuildContext context, Caderno caderno) =>
      context.go(Rotas.percebe(caderno.id));

  /// «Continuar» volta ao que está em curso no Caminho; num tema novo,
  /// «Começar» abre a explicação.
  static void _continuar(BuildContext context, Caderno caderno) =>
      caderno.comecado
      ? context.push(Rotas.caminho(caderno.id))
      : _abrir(context, caderno);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(Margem.abas, 9, Margem.abas, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          cabecalho.entrar(context),
          const SizedBox(height: 27),
          CartaoContinuar(
            caderno: resumo.atual,
            onContinuar: () => _continuar(context, resumo.atual),
          ).entrar(context, atraso: _atrasoCartao),
          // O título tem 48 de altura por causa do toque em «Ver todas».
          const SizedBox(height: 12),
          CabecalhoSeccao(
            'Disciplinas',
            acao: 'Ver todas',
            onAcao: () => context.push(Rotas.disciplinas),
          ),
          PilhaCadernos(
            cadernos: resumo.seguintes,
            comecar: true,
            onAbrir: (caderno) => _abrir(context, caderno),
          ),
          const SizedBox(height: 22),
          CartaoSala(onTap: () => context.push(Rotas.criarSala))
              .entrar(context, atraso: _atrasoBaixo),
          const SizedBox(height: 12),
          LinhaDuelo(onTap: () => context.push(Rotas.bandeiras))
              .entrar(context, atraso: _atrasoBaixo),
        ],
      ),
    );
  }
}
