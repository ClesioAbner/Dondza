import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/account/controlador_conta.dart';
import '../../core/account/email.dart';
import '../../core/account/perfil.dart';
import '../../core/partilha.dart';
import '../../design/design.dart';
import '../lembretes/pedir_lembrete.dart';
import '../lembretes/servico_lembretes.dart';
import 'data/repositorio_mensagens.dart';
import 'widgets/folha_escolha.dart';
import 'widgets/folha_mensagem.dart';

/// Definições, em grupos (pedido do utilizador, em vez das linhas soltas do
/// fluxo): «Geral» (meta, lembrete, notificações, o email da conta e a
/// privacidade),
/// «Ajuda» (reportar um problema, dar uma sugestão) e «Sobre» (partilhar e
/// avaliar a app, os Termos e a Política de privacidade); em baixo, terminar sessão e apagar a conta.
class EcraDefinicoes extends ConsumerWidget {
  const EcraDefinicoes({super.key});

  /// As metas que se podem escolher (perguntas por dia).
  static const metas = [5, 10, 15, 20];

  /// As horas do lembrete: das 6:00 às 21:00.
  static final horas = [for (var h = 6; h <= 21; h++) h];

  /// O espaço entre os grupos.
  static const _entreGrupos = 18.0;

  /// O `--d` de cada grupo que entra a subir.
  static const _atraso = Duration(milliseconds: 60);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perfil = ref.watch(contaProvider).profile;
    if (perfil == null) return const SizedBox.shrink();

    return EcraPasso(
      titulo: 'Definições',
      onVoltar: () => context.popOrGo(Rotas.perfil),
      filhos: [
        const SizedBox(height: 8),
        GrupoLinhas(
          titulo: 'Geral',
          linhas: [
            LinhaGrupo(
              icone: Icones.alvo,
              titulo: 'Meta diária',
              valor: '${perfil.dailyQuestions} perguntas',
              onTap: () => _mudarMeta(context, ref, perfil),
            ),
            LinhaGrupo(
              icone: Icones.relogio,
              titulo: 'Hora do lembrete',
              valor: textoHora(perfil.reminderHour),
              onTap: () => _mudarHora(context, ref, perfil),
            ),
            LinhaGrupo(
              icone: Icones.sino,
              titulo: 'Notificações',
              fim: Interruptor(
                ligado: perfil.reminder,
                rotulo: 'Notificações',
                onChanged: (ligar) =>
                    _notificacoes(context, ref, perfil, ligar),
              ),
            ),
            // Só mostra com que email entrou: não há nada a mudar aqui.
            if (perfil.email case final email?)
              LinhaGrupo(
                icone: Icones.perfil,
                titulo: 'Conta',
                valor: Email.escondido(email),
              ),
            LinhaGrupo(
              icone: Icones.cadeado,
              titulo: 'Privacidade e dados',
              onTap: () => context.push(Rotas.privacidade),
            ),
          ],
        ).entrar(context),
        const SizedBox(height: _entreGrupos),
        GrupoLinhas(
          titulo: 'Ajuda',
          linhas: [
            LinhaGrupo(
              icone: Icones.bandeira,
              titulo: 'Reportar um problema',
              onTap: () => _escrever(context, TipoMensagem.problema),
            ),
            LinhaGrupo(
              icone: Icones.lampada,
              titulo: 'Dar uma sugestão',
              onTap: () => _escrever(context, TipoMensagem.sugestao),
            ),
          ],
        ).entrar(context, atraso: _atraso),
        const SizedBox(height: _entreGrupos),
        GrupoLinhas(
          titulo: 'Sobre',
          linhas: [
            LinhaGrupo(
              icone: Icones.enviar,
              titulo: 'Partilhar a app',
              onTap: () => _abrir(
                context,
                () => ref.read(partilhaProvider).partilhar(Partilha.convite),
                falha: 'Não foi possível partilhar.',
              ),
            ),
            LinhaGrupo(
              icone: Icones.estrela,
              titulo: 'Avaliar a app',
              onTap: () => _abrir(
                context,
                ref.read(partilhaProvider).abrirLoja,
                falha: 'Não foi possível abrir a Play Store.',
              ),
            ),
            LinhaGrupo(
              icone: Icones.relatorio,
              titulo: 'Termos',
              onTap: () => context.push(Rotas.termos),
            ),
            LinhaGrupo(
              icone: Icones.cadeado,
              titulo: 'Política de privacidade',
              onTap: () => context.push(Rotas.politicaPrivacidade),
            ),
          ],
        ).entrar(context, atraso: _atraso * 2),
        const SizedBox(height: 8),
        const Spacer(),
        Botao.texto(
          'Terminar sessão',
          onTap: () {
            ref.read(contaProvider.notifier).signOut();
            context.go(Rotas.capa);
          },
        ),
        Botao.textoPerigo(
          'Apagar conta',
          onTap: () => context.push(Rotas.apagarConta),
        ),
      ],
    );
  }

  /// «Reportar um problema» e «Dar uma sugestão»: a folha para escrever e,
  /// depois de enviar, o obrigado.
  Future<void> _escrever(BuildContext context, TipoMensagem tipo) async {
    final enviou = await abrirFolhaMensagem(context, tipo);
    if (enviou != true || !context.mounted) return;
    avisarFalha(context, 'Obrigado! Recebemos a tua mensagem.');
  }

  /// Abre outra app (a partilha, a Play Store); se falhar, diz [falha].
  Future<void> _abrir(
    BuildContext context,
    Future<void> Function() accao, {
    required String falha,
  }) async {
    try {
      await accao();
    } on Object {
      if (context.mounted) avisarFalha(context, falha);
    }
  }

  Future<void> _mudarMeta(
    BuildContext context,
    WidgetRef ref,
    Perfil perfil,
  ) async {
    final meta = await abrirFolhaEscolha(
      context,
      titulo: 'Meta diária',
      opcoes: metas,
      atual: perfil.dailyQuestions,
      texto: (n) => '$n',
    );
    if (meta == null) return;
    ref
        .read(contaProvider.notifier)
        .update((p) => p.copyWith(dailyQuestions: meta));
  }

  Future<void> _mudarHora(
    BuildContext context,
    WidgetRef ref,
    Perfil perfil,
  ) async {
    final hora = await abrirFolhaEscolha(
      context,
      titulo: 'Hora do lembrete',
      opcoes: horas,
      atual: perfil.reminderHour,
      texto: textoHora,
    );
    if (hora == null) return;
    ref
        .read(contaProvider.notifier)
        .update((p) => p.copyWith(reminderHour: hora));
    // Com o lembrete ligado, passa a avisar à hora nova.
    if (perfil.reminder) {
      await semFalhar(() => ref.read(servicoLembretesProvider).agendar(hora));
    }
  }

  /// Ligar pede a licença do Android (sem ela, os Lembretes desligados);
  /// desligar desmarca o lembrete.
  Future<void> _notificacoes(
    BuildContext context,
    WidgetRef ref,
    Perfil perfil,
    bool ligar,
  ) async {
    final servico = ref.read(servicoLembretesProvider);
    if (!ligar) {
      await semFalhar(servico.cancelar);
      ref
          .read(contaProvider.notifier)
          .update((p) => p.copyWith(reminder: false));
      return;
    }
    final deixou = await semFalhar(servico.pedirPermissao) ?? false;
    if (!context.mounted) return;
    if (!deixou) {
      context.go(Rotas.lembretesDepois(Rotas.definicoes));
      return;
    }
    await semFalhar(() => servico.agendar(perfil.reminderHour));
    ref.read(contaProvider.notifier).update((p) => p.copyWith(reminder: true));
  }
}
