import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/rotas.dart';
import '../../../design/design.dart';
import '../controlador_envio.dart';
import '../data/repositorio_estudo.dart';
import 'apontamentos.dart';

/// O que fazer com a Nova sessão depois de se escolher o ficheiro.
enum AbrirSessao {
  /// Por cima de Estudar.
  empilhar,

  /// No lugar do ecrã de erro («Escolher outro ficheiro»).
  substituir,

  /// Já está aberta («Trocar»): só muda o documento.
  ficar,
}

/// «Enviar PDF ou Word»: «Quem lê o teu documento» (só da primeira vez), a folha
/// Enviar e o seletor do Android; com um ficheiro escolhido, abre a Nova
/// sessão como diz [abrir].
Future<void> enviarDocumento(
  BuildContext context,
  WidgetRef ref, {
  AbrirSessao abrir = AbrirSessao.empilhar,
}) async {
  final repositorio = ref.read(repositorioEstudoProvider);
  if (!repositorio.consentiu) {
    final aceitou = await context.push<bool>(Rotas.estudoAntesDeEnviar);
    if (aceitou != true || !context.mounted) return;
    await repositorio.consentir();
    if (!context.mounted) return;
  }
  final escolher = await abrirFolha<bool>(
    context,
    conteudo: (_) => const _Enviar(),
  );
  if (escolher != true || !context.mounted) return;
  final bool escolheu;
  try {
    escolheu = await ref.read(envioProvider.notifier).escolher();
  } on Object {
    if (context.mounted) {
      avisarFalha(context, 'Não foi possível abrir os ficheiros.');
    }
    return;
  }
  if (!escolheu || !context.mounted) return;
  switch (abrir) {
    case AbrirSessao.empilhar:
      unawaited(context.push(Rotas.estudoSessao));
    case AbrirSessao.substituir:
      context.pushReplacement(Rotas.estudoSessao);
    case AbrirSessao.ficar:
      break;
  }
}

/// Enviar: «Escolhe os teus apontamentos», o que se vê do ficheiro e o
/// botão que abre o seletor do Android.
class _Enviar extends StatelessWidget {
  const _Enviar();

  /// A miniatura grande (75 × 100).
  static const _miniatura = 75.0;

  @override
  Widget build(BuildContext context) {
    final texto = context.letra.corpo.copyWith(fontSize: 16);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Row(
          children: [
            const Apontamentos(largura: _miniatura),
            const SizedBox(width: 24),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      'Escolhe os teus apontamentos',
                      style: context.letra.tituloAba.copyWith(fontSize: 28),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('PDF ou Word, até 10 MB', style: texto),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        Divider(height: 1, color: context.cores.linha),
        const SizedBox(height: 22),
        Text('Só vemos o ficheiro que escolheres.', style: texto),
        const SizedBox(height: 12),
        Text('As perguntas e as figuras saem todas dele.', style: texto),
        Align(
          alignment: Alignment.centerLeft,
          child: Tocavel(
            onTap: () => context.push(Rotas.politicaPrivacidade),
            child: SizedBox(
              height: Altura.toque,
              child: Align(
                alignment: Alignment.centerLeft,
                widthFactor: 1,
                child: Text(
                  'Como tratamos o ficheiro',
                  style: context.letra.botao.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: context.cores.verdeEscuro,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Botao(
          'Escolher no telemóvel',
          onTap: () => Navigator.of(context).pop(true),
        ),
        const SizedBox(height: 4),
        Botao.texto('Cancelar', onTap: () => Navigator.of(context).pop()),
        const SizedBox(height: 8),
      ],
    );
  }
}
