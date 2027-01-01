import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/conta/controlador_conta.dart';
import '../../core/conta/forma_entrada.dart';
import '../../core/conta/perfil.dart';
import '../../design/design.dart';
import '../caminho/domain/caminho.dart';
import '../caminho/passo_em_curso.dart';
import '../disciplinas/data/repositorio_quiz.dart';
import '../disciplinas/domain/caderno.dart';
import 'controlador_inicio.dart';
import 'domain/resumo_inicio.dart';
import 'widgets/aviso_termos.dart';
import 'widgets/cabecalho_inicio.dart';
import 'widgets/cartao_confirmar_email.dart';
import 'widgets/cartao_sala.dart';

/// Início (design → 1-inicio): a raiz da aba Início. O menu
/// de baixo vem das abas (`EstruturaAbas`); este ecrã desenha só o
/// conteúdo, com scroll quando não cabe.
class EcraInicio extends ConsumerWidget {
  const EcraInicio({super.key});

  /// O e-mail das contas com e-mail e password ainda por confirmar.
  static String? _porConfirmar(Perfil perfil) =>
      perfil.emailPorConfirmar && perfil.entrada == FormaEntrada.email
      ? perfil.email
      : null;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perfil = ref.watch(contaProvider.select((conta) => conta.perfil));
    if (perfil == null) return const SizedBox.shrink();
    final resumo = ref.watch(resumoInicioProvider);
    final cabecalho = CabecalhoInicio(
      perfil: perfil,
      onPerfil: () => context.go(Rotas.perfil),
    );
    return SafeArea(
      bottom: false,
      child: switch (resumo) {
        AsyncValue(:final value?) => _Conteudo(
          resumo: value,
          avisoTermos: perfil.termosMudaram,
          emailPorConfirmar: _porConfirmar(perfil),
          cabecalho: cabecalho,
        ),
        // Tenta ler outra vez o catálogo; o resto recalcula-se a partir dele.
        AsyncError() => ErroCarregar(
          onTentar: () => ref.invalidate(disciplinasProvider),
        ),
        // SkHome: o mesmo ecrã, com o cartão e as disciplinas em cinzento.
        _ => ZonaEsqueleto(
          child: _Conteudo(
            resumo: null,
            avisoTermos: perfil.termosMudaram,
            emailPorConfirmar: _porConfirmar(perfil),
            cabecalho: cabecalho,
          ),
        ),
      },
    );
  }
}

class _Conteudo extends ConsumerWidget {
  const _Conteudo({
    required this.resumo,
    required this.cabecalho,
    required this.avisoTermos,
    required this.emailPorConfirmar,
  });

  /// `null`: ainda a carregar.
  final ResumoInicio? resumo;
  final Widget cabecalho;

  /// Os Termos mudaram desde que a pessoa os aceitou.
  final bool avisoTermos;

  /// O e-mail por confirmar: mostra o cartão «Confirma o teu e-mail».
  final String? emailPorConfirmar;

  /// O `--d` de cada bloco que entra a subir.
  static const _atrasoCartao = Duration(milliseconds: 80);
  static const _atrasoBaixo = Duration(milliseconds: 160);

  /// O cartão verde tem 224; as três linhas das disciplinas, 62.
  static const _alturaFoco = 224.0;
  static const _alturaLinha = 62.0;

  /// Tocar numa disciplina abre sempre o caminho dela.
  static void _abrir(BuildContext context, Caderno caderno) =>
      context.push(Rotas.caminho(caderno.id));

  /// «Continuar» (ou «Começar») salta o caminho e vai directo ao passo em
  /// curso: o quadro (Percebe), ou a Marra se ficou a meio. Voltar leva de
  /// novo ao Início.
  static void _continuar(
    BuildContext context,
    WidgetRef ref,
    Caderno caderno,
  ) => context.push(ref.passoEmCurso(caderno.id));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resumo = this.resumo;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        Margem.abas,
        9,
        Margem.abas,
        MenuDondza.espacoFim(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          cabecalho.entrar(context),
          const SizedBox(height: 18),
          if (emailPorConfirmar case final email?) ...[
            CartaoConfirmarEmail(
              email: email,
              onTap: () => context.push(Rotas.confirmarEmail),
            ),
            const SizedBox(height: 18),
          ],
          if (avisoTermos) ...[
            AvisoTermos(
              onVer: () {
                ref.read(contaProvider.notifier).aceitarTermos();
                context.push(Rotas.termos);
              },
              onFechar: () => ref.read(contaProvider.notifier).aceitarTermos(),
            ),
            const SizedBox(height: 18),
          ],
          if (resumo == null)
            const EsqueletoCartaoFoco(altura: _alturaFoco, progresso: true)
          else
            _Foco(
              caderno: resumo.atual,
              onTap: () => _continuar(context, ref, resumo.atual),
            ).entrar(context, atraso: _atrasoCartao),
          // O título tem 48 de altura por causa do toque em «Ver todas».
          const SizedBox(height: 12),
          CabecalhoSeccao(
            'Disciplinas',
            acao: 'Ver todas',
            onAcao: () => context.push(Rotas.disciplinas),
          ),
          if (resumo == null)
            const EsqueletoLista(linhas: 3, alturaLinha: _alturaLinha)
          else
            ListaDondza(
              alturaLinha: _alturaLinha,
              linhas: [
                for (final caderno in resumo.seguintes)
                  LinhaLista(
                    titulo: caderno.nome,
                    icone: Imagem(
                      caderno.disciplina.capa,
                      largura: ListaDondza.tamanhoIconeOmissao,
                      altura: ListaDondza.tamanhoIconeOmissao,
                    ),
                    // O passo em curso, só se já começou.
                    direita: caderno.comecado ? caderno.textoLicao : null,
                    onTap: () => _abrir(context, caderno),
                  ),
              ],
            ),
          const SizedBox(height: 22),
          CartaoSala(onTap: () => context.push(Rotas.criarSala))
              .entrar(context, atraso: _atrasoBaixo),
        ],
      ),
    );
  }
}

/// O cartão verde da disciplina em curso (`CartaoFoco` de 224): o nível e
/// o passo, a barra dos passos passados e «Continuar a marrar» (numa conta
/// nova, «Por começar» e «Começar»).
class _Foco extends StatelessWidget {
  const _Foco({required this.caderno, required this.onTap});

  final Caderno caderno;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CartaoFoco(
      titulo: caderno.nome,
      texto: caderno.textoNivel,
      progresso: caderno.feitas / RegrasCaminho.passosPorNivel,
      botao: caderno.comecado ? 'Continuar a marrar' : 'Começar',
      pose: PoseDondo.boa,
      altura: _Conteudo._alturaFoco,
      onTap: onTap,
    );
  }
}
