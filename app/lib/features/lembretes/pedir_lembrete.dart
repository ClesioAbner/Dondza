import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/conta/controlador_conta.dart';
import '../../design/design.dart';
import 'servico_lembretes.dart';

/// A resposta à folha do lembrete (Permissoes).
enum EscolhaLembrete { activar, agoraNao }

/// Depois da primeira lição, pergunta uma vez se o aluno quer o lembrete
/// diário e depois segue para [depois]:
///
/// - «Ativar lembrete» mostra o pedido do Android (Notificacao). Se deixar,
///   marca o lembrete; se não, abre os Lembretes desligados (SemPermissao).
/// - «Agora não» segue sem lembrete.
/// - O × ou tocar fora fecham a folha e ficam onde estavam.
Future<void> perguntarLembrete(
  BuildContext context,
  WidgetRef ref, {
  required String depois,
}) async {
  final repositorio = ref.read(repositorioLembretesProvider);
  if (repositorio.perguntado) {
    context.go(depois);
    return;
  }
  final hora = ref.read(contaProvider).perfil?.horaLembrete ?? horaLembrete;
  final escolha = await abrirFolha<EscolhaLembrete>(
    context,
    titulo: 'Queres um lembrete diário?',
    conteudo: (context) => _ConteudoLembrete(hora: hora),
  );
  if (escolha == null || !context.mounted) return;
  await repositorio.marcarPerguntado();
  if (!context.mounted) return;
  if (escolha == EscolhaLembrete.agoraNao) {
    context.go(depois);
    return;
  }
  final servico = ref.read(servicoLembretesProvider);
  final deixou = await semFalhar(servico.pedirPermissao) ?? false;
  if (!context.mounted) return;
  if (!deixou) {
    context.go(Rotas.lembretesDepois(depois));
    return;
  }
  await semFalhar(() => servico.agendar(hora));
  ref
      .read(contaProvider.notifier)
      .actualizar(
        (perfil) => perfil.copyWith(lembrete: true, horaLembrete: hora),
      );
  if (context.mounted) context.go(depois);
}

/// A hora do lembrete quando o perfil não tem nenhuma (conta nova: 18:00).
const horaLembrete = 18;

/// «18:00».
String textoHora(int hora) => '${hora.toString().padLeft(2, '0')}:00';

class _ConteudoLembrete extends StatelessWidget {
  const _ConteudoLembrete({required this.hora});

  final int hora;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 16),
          child: Text(
            'Avisamos-te às ${textoHora(hora)} para não perderes a '
            'sequência.',
            style: Letra.corpo.copyWith(fontSize: 14),
          ),
        ),
        Botao(
          'Ativar lembrete',
          relevo: true,
          onTap: () => Navigator.of(context).pop(EscolhaLembrete.activar),
        ),
        const SizedBox(height: 6),
        Botao.texto(
          'Agora não',
          onTap: () => Navigator.of(context).pop(EscolhaLembrete.agoraNao),
        ),
      ],
    );
  }
}
