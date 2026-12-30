import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';
import 'data/repositorio_denuncias.dart';
import 'domain/denuncia.dart';
import 'widgets/folha_denuncia.dart';

/// A bandeirinha de uma pergunta: abre «O que se passa com esta
/// pergunta?», envia o motivo e diz «Obrigado. Vamos ver.»; a pessoa
/// continua onde estava. Com «É ofensiva» chama [onOfensiva], para a
/// pergunta não voltar a aparecer.
Future<void> denunciarPergunta(
  BuildContext context,
  WidgetRef ref, {
  required String idPergunta,
  required String enunciado,
  OrigemDenuncia origem = OrigemDenuncia.app,
  VoidCallback? onOfensiva,
}) async {
  final motivo = await abrirFolhaDenuncia(
    context,
    documento: origem == OrigemDenuncia.documento,
  );
  if (motivo == null || !context.mounted) return;
  if (motivo == MotivoDenuncia.ofensiva) onOfensiva?.call();
  try {
    await ref
        .read(repositorioDenunciasProvider)
        .enviar(
          Denuncia(
            idPergunta: idPergunta,
            enunciado: enunciado,
            motivo: motivo,
            origem: origem,
          ),
        );
  } on Object catch (erro) {
    // Sem servidor ainda: o aviso é o mesmo e a pessoa continua.
    debugPrint('Denúncia por enviar: $erro');
  }
  if (context.mounted) avisarFalha(context, obrigadoDenuncia);
}
