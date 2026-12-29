import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/rotas.dart';
import '../../../design/design.dart';
import '../controlador_envio.dart';
import '../data/repositorio_estudo.dart';
import '../domain/estudo.dart';
import 'caixa_ficheiro.dart';

/// «Enviar documento»: o Consentimento (só da primeira vez), a folha
/// Enviar e o seletor do Android; com um ficheiro escolhido, abre Opcoes.
/// Dos ecrãs de erro, Opcoes [substitui] o erro.
Future<void> enviarDocumento(
  BuildContext context,
  WidgetRef ref, {
  bool substitui = false,
}) async {
  final repositorio = ref.read(repositorioEstudoProvider);
  if (!repositorio.consentiu) {
    final aceitou = await abrirFolha<bool>(
      context,
      titulo: 'Antes de enviares',
      conteudo: (_) => const _Consentimento(),
    );
    if (aceitou != true || !context.mounted) return;
    await repositorio.consentir();
    if (!context.mounted) return;
  }
  final escolher = await abrirFolha<bool>(
    context,
    titulo: 'Enviar documento',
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
  if (substitui) {
    context.pushReplacement(Rotas.estudoOpcoes);
  } else {
    unawaited(context.push(Rotas.estudoOpcoes));
  }
}

/// Consentimento: o documento vai para a IA.
class _Consentimento extends StatelessWidget {
  const _Consentimento();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 6),
          child: Text(
            'O documento é enviado a um serviço de inteligência artificial '
            'para gerar perguntas. Não envies dados pessoais. Podes apagá-lo '
            'quando quiseres.',
            style: Letra.corpo.copyWith(fontSize: 14, height: 1.55),
          ),
        ),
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
                  'Política de privacidade',
                  style: Letra.seccao.copyWith(
                    fontSize: 14,
                    color: Cor.verdeEscuro,
                  ),
                ),
              ),
            ),
          ),
        ),
        Botao(
          'Aceito e continuo',
          relevo: true,
          onTap: () => Navigator.of(context).pop(true),
        ),
        const SizedBox(height: 4),
        Botao.texto('Agora não', onTap: () => Navigator.of(context).pop()),
      ],
    );
  }
}

/// Enviar: a caixa que abre o seletor.
class _Enviar extends StatelessWidget {
  const _Enviar();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        CaixaFicheiro(onTap: () => Navigator.of(context).pop(true)),
        const SizedBox(height: 12),
        const Text(
          'Abre o seletor do Android. Só vemos o ficheiro que escolheres.',
          style: Letra.apoio,
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

/// Reportar: «Qual é o problema?». `null` se fechou sem escolher.
Future<MotivoReporte?> escolherMotivo(BuildContext context) {
  return abrirFolha<MotivoReporte>(
    context,
    titulo: 'Qual é o problema?',
    conteudo: (context) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final motivo in MotivoReporte.values) ...[
          const SizedBox(height: 10),
          CartaoLinha(
            titulo: motivo.texto,
            seta: true,
            tamanhoSeta: 18,
            onTap: () => Navigator.of(context).pop(motivo),
          ).entrar(context),
        ],
        const SizedBox(height: 8),
      ],
    ),
  );
}
