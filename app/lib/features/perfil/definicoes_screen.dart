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
import 'widgets/folha_sair.dart';

/// Definições (`2-definicoes-claro`), em grupos de um só cartão:
/// «Marrar» (meta, lembrete, desafios dos amigos), «Conta» (com que entras,
/// privacidade) e, a pedido do utilizador, «Ajuda» e «Sobre». O grupo
/// «Tema» do fluxo fica escondido até haver modo escuro. Em baixo,
/// terminar sessão (com confirmação) e apagar a conta.
///
/// Sem licença de notificações, os dois interruptores aparecem desligados
/// e ligá-los pede a licença. Ao voltar das definições do Android, a
/// licença lê-se outra vez.
class EcraDefinicoes extends ConsumerStatefulWidget {
  const EcraDefinicoes({super.key});

  /// As metas que se podem escolher (perguntas por dia).
  static const metas = [5, 10, 15, 20];

  /// As horas do lembrete: das 6:00 às 21:00.
  static final horas = [for (var h = 6; h <= 21; h++) h];

  @override
  ConsumerState<EcraDefinicoes> createState() => _EstadoDefinicoes();
}

class _EstadoDefinicoes extends ConsumerState<EcraDefinicoes> {
  /// O espaço entre os grupos.
  static const _entreGrupos = 18.0;

  /// O `--d` de cada grupo que entra a subir.
  static const _atraso = Duration(milliseconds: 60);

  late final AppLifecycleListener _vida;

  @override
  void initState() {
    super.initState();
    // Pode ter mudado a licença nas definições do Android.
    _vida = AppLifecycleListener(
      onResume: () => ref.invalidate(permissaoNotificacoesProvider),
    );
  }

  @override
  void dispose() {
    _vida.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final perfil = ref.watch(contaProvider).profile;
    if (perfil == null) return const SizedBox.shrink();
    final permitido = ref.watch(permissaoNotificacoesProvider).value ?? true;

    return EcraPasso(
      titulo: 'Definições',
      onVoltar: () => context.popOrGo(Rotas.perfil),
      filhos: [
        const SizedBox(height: 8),
        GrupoLinhas(
          titulo: 'Marrar',
          linhas: [
            LinhaGrupo(
              icone: Icones.alvo,
              titulo: 'Meta diária',
              valor: '${perfil.dailyQuestions} perguntas',
              onTap: () => _mudarMeta(perfil),
            ),
            LinhaGrupo(
              icone: Icones.sino,
              titulo: 'Lembrete',
              subtitulo: 'Todos os dias às ${textoHora(perfil.reminderHour)}',
              onTap: () => _mudarHora(perfil),
              fim: Interruptor(
                ligado: permitido && perfil.reminder,
                rotulo: 'Lembrete',
                onChanged: (ligar) => _lembrete(perfil, ligar),
              ),
            ),
            LinhaGrupo(
              icone: Icones.desafio,
              titulo: 'Desafios dos amigos',
              subtitulo: 'Avisar quando te desafiarem',
              fim: Interruptor(
                ligado: permitido && perfil.avisosDesafios,
                rotulo: 'Desafios dos amigos',
                onChanged: _desafios,
              ),
            ),
          ],
        ).entrar(context),
        const SizedBox(height: _entreGrupos),
        GrupoLinhas(
          titulo: 'Conta',
          linhas: [
            LinhaGrupo(
              icone: Icones.perfil,
              titulo: 'Entras com',
              subtitulo: perfil.email == null
                  ? null
                  : Email.escondido(perfil.email!),
              valor: perfil.entrada?.nome,
            ),
            LinhaGrupo(
              icone: Icones.cadeado,
              titulo: 'Privacidade e dados',
              onTap: () => context.push(Rotas.privacidade),
            ),
          ],
        ).entrar(context, atraso: _atraso),
        const SizedBox(height: _entreGrupos),
        GrupoLinhas(
          titulo: 'Ajuda',
          linhas: [
            LinhaGrupo(
              icone: Icones.bandeira,
              titulo: 'Reportar um problema',
              onTap: () => _escrever(TipoMensagem.problema),
            ),
            LinhaGrupo(
              icone: Icones.lampada,
              titulo: 'Dar uma sugestão',
              onTap: () => _escrever(TipoMensagem.sugestao),
            ),
          ],
        ).entrar(context, atraso: _atraso * 2),
        const SizedBox(height: _entreGrupos),
        GrupoLinhas(
          titulo: 'Sobre',
          linhas: [
            LinhaGrupo(
              icone: Icones.enviar,
              titulo: 'Partilhar a app',
              onTap: () => _abrir(
                () => ref.read(partilhaProvider).partilhar(Partilha.convite),
                falha: 'Não foi possível partilhar.',
              ),
            ),
            LinhaGrupo(
              icone: Icones.estrela,
              titulo: 'Avaliar a app',
              onTap: () => _abrir(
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
        ).entrar(context, atraso: _atraso * 3),
        const SizedBox(height: 8),
        const Spacer(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Botao.texto('Terminar sessão', onTap: () => _sair(perfil)),
            ),
            Flexible(
              child: Botao.textoPerigo(
                'Apagar conta',
                onTap: () => context.push(Rotas.apagarConta),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Pergunta antes de sair; ao sair, volta à Capa.
  Future<void> _sair(Perfil perfil) async {
    final sair = await abrirFolhaSair(context, perfil.entrada);
    if (sair != true || !mounted) return;
    ref.read(contaProvider.notifier).signOut();
    context.go(Rotas.capa);
  }

  /// «Reportar um problema» e «Dar uma sugestão»: a folha para escrever e,
  /// depois de enviar, o obrigado.
  Future<void> _escrever(TipoMensagem tipo) async {
    final enviou = await abrirFolhaMensagem(context, tipo);
    if (enviou != true || !mounted) return;
    avisarFalha(context, 'Obrigado! Recebemos a tua mensagem.');
  }

  /// Abre outra app (a partilha, a Play Store); se falhar, diz [falha].
  Future<void> _abrir(
    Future<void> Function() accao, {
    required String falha,
  }) async {
    try {
      await accao();
    } on Object {
      if (mounted) avisarFalha(context, falha);
    }
  }

  void _mudarPerfil(Perfil Function(Perfil) mudanca) =>
      ref.read(contaProvider.notifier).update(mudanca);

  Future<void> _mudarMeta(Perfil perfil) async {
    final meta = await abrirFolhaEscolha(
      context,
      titulo: 'Meta diária',
      opcoes: EcraDefinicoes.metas,
      atual: perfil.dailyQuestions,
      texto: (n) => '$n',
    );
    if (meta == null) return;
    _mudarPerfil((p) => p.copyWith(dailyQuestions: meta));
  }

  /// Tocar na linha do Lembrete: muda a hora; com o lembrete ligado, passa
  /// a avisar à hora nova.
  Future<void> _mudarHora(Perfil perfil) async {
    final hora = await abrirFolhaEscolha(
      context,
      titulo: 'Hora do lembrete',
      opcoes: EcraDefinicoes.horas,
      atual: perfil.reminderHour,
      texto: textoHora,
    );
    if (hora == null) return;
    _mudarPerfil((p) => p.copyWith(reminderHour: hora));
    if (perfil.reminder) {
      await semFalhar(() => ref.read(servicoLembretesProvider).agendar(hora));
    }
  }

  /// O interruptor do Lembrete: desligar desmarca o aviso; ligar pede a
  /// licença, se faltar, e marca-o à hora escolhida.
  Future<void> _lembrete(Perfil perfil, bool ligar) async {
    final servico = ref.read(servicoLembretesProvider);
    if (!ligar) {
      await semFalhar(servico.cancelar);
      _mudarPerfil((p) => p.copyWith(reminder: false));
      return;
    }
    if (!await _comLicenca()) return;
    await semFalhar(() => servico.agendar(perfil.reminderHour));
    _mudarPerfil((p) => p.copyWith(reminder: true));
  }

  /// O interruptor dos Desafios dos amigos: ligar também pede a licença.
  Future<void> _desafios(bool ligar) async {
    if (ligar && !await _comLicenca()) return;
    _mudarPerfil((p) => p.copyWith(avisosDesafios: ligar));
  }

  /// Já tem licença, ou pede-a agora. Recusada, abre o SemPermissao, que
  /// leva às definições do Android; volta-se depois às Definições.
  Future<bool> _comLicenca() async {
    final servico = ref.read(servicoLembretesProvider);
    if (await semFalhar(servico.temPermissao) ?? false) return true;
    final deixou = await semFalhar(servico.pedirPermissao) ?? false;
    ref.invalidate(permissaoNotificacoesProvider);
    if (!mounted) return false;
    if (!deixou) {
      context.go(Rotas.lembretesDepois(Rotas.definicoes));
      return false;
    }
    // Com a licença nova, o lembrete que já estava ligado passa a avisar.
    final perfil = ref.read(contaProvider).profile;
    if (perfil != null && perfil.reminder) {
      await semFalhar(() => servico.agendar(perfil.reminderHour));
    }
    return true;
  }
}
