import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/conta/controlador_conta.dart';
import '../../core/fila_envio.dart';
import 'widgets/folha_sair.dart';

/// «Terminar sessão» (Definições, A tua conta): pergunta antes, avisa se
/// houver resultados por enviar e, ao sair, volta à Capa. Os avisos
/// marcados apagam-se sozinhos (sem sessão não há nenhum).
Future<void> terminarSessao(BuildContext context, WidgetRef ref) async {
  final perfil = ref.read(contaProvider).perfil;
  final sair = await abrirFolhaSair(
    context,
    perfil?.entrada,
    porEnviar: ref.read(resultadosPorEnviarProvider),
  );
  if (sair != true || !context.mounted) return;
  ref.read(contaProvider.notifier).sair();
  context.go(Rotas.capa);
}
