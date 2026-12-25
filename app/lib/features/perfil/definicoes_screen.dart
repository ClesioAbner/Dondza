import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/account/controlador_conta.dart';
import '../../core/account/perfil.dart';
import '../../design/design.dart';
import '../lembretes/pedir_lembrete.dart';
import '../lembretes/servico_lembretes.dart';
import 'widgets/folha_escolha.dart';

/// Definições: a meta diária, a hora do lembrete, as notificações, a conta
/// e a privacidade; em baixo, terminar sessão e apagar a conta.
///
/// «Conta» e «Privacidade e dados» abrem os ecrãs antigos (o fluxo novo
/// não os redesenhou).
class EcraDefinicoes extends ConsumerWidget {
  const EcraDefinicoes({super.key});

  /// As metas que se podem escolher (perguntas por dia).
  static const metas = [5, 10, 15, 20];

  /// As horas do lembrete: das 6:00 às 21:00.
  static final horas = [for (var h = 6; h <= 21; h++) h];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perfil = ref.watch(contaProvider).profile;
    if (perfil == null) return const SizedBox.shrink();

    Widget linha(
      String icone,
      String titulo, {
      String? detalhe,
      VoidCallback? onTap,
      Widget? fim,
    }) => Padding(
      padding: const EdgeInsets.only(top: 10),
      child: CartaoLinha(
        inicio: _IconeLinha(icone),
        titulo: titulo,
        detalhe: detalhe,
        espacoDetalhe: 2,
        alturaMinima: 64,
        seta: onTap != null,
        tamanhoSeta: 18,
        onTap: onTap,
        fim: fim,
      ).entrar(context),
    );

    return EcraPasso(
      titulo: 'Definições',
      onVoltar: () => context.popOrGo(Rotas.perfil),
      filhos: [
        linha(
          Icones.estrela,
          'Meta diária',
          detalhe: '${perfil.dailyQuestions} perguntas',
          onTap: () => _mudarMeta(context, ref, perfil),
        ),
        linha(
          Icones.relogio,
          'Hora do lembrete',
          detalhe: textoHora(perfil.reminderHour),
          onTap: () => _mudarHora(context, ref, perfil),
        ),
        linha(
          Icones.sino,
          'Notificações',
          fim: Interruptor(
            ligado: perfil.reminder,
            rotulo: 'Notificações',
            onChanged: (ligar) => _notificacoes(context, ref, perfil, ligar),
          ),
        ),
        linha(
          Icones.perfil,
          'Conta',
          detalhe: 'Google, Facebook ou número',
          onTap: () => context.push(Rotas.contaSeguranca),
        ),
        linha(
          Icones.cadeado,
          'Privacidade e dados',
          onTap: () => context.push(Rotas.privacidade),
        ),
        const SizedBox(height: 16),
        const Spacer(),
        Botao.texto(
          'Terminar sessão',
          onTap: () {
            ref.read(contaProvider.notifier).signOut();
            context.go(Rotas.login);
          },
        ),
        Botao.textoPerigo(
          'Apagar conta',
          onTap: () => context.push(Rotas.apagarConta),
        ),
      ],
    );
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

/// O ícone verde numa caixa de 42 de fundo claro, à esquerda de cada linha.
class _IconeLinha extends StatelessWidget {
  const _IconeLinha(this.icone);

  final String icone;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Cor.superficie,
        borderRadius: BorderRadius.circular(Raio.botaoCartao),
      ),
      child: Icone(icone, cor: Cor.verde, tamanho: 22),
    );
  }
}
