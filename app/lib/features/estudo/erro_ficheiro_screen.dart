import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../design/design.dart';
import 'widgets/folhas_estudo.dart';

/// ErroFicheiro e ErroScan: «Não conseguimos ler». «Escolher outro
/// ficheiro» volta à folha Enviar.
class EcraErroFicheiro extends ConsumerWidget {
  const EcraErroFicheiro({super.key, required this.scan});

  /// ErroScan: um PDF só com imagens.
  final bool scan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void cancelar() => context.go(Rotas.estudar);
    return EcraPasso(
      onVoltar: cancelar,
      filhos: [
        const Spacer(),
        BlocoMascote(
          imagem: 'masc_ups.png',
          tamanho: 180,
          titulo: 'Não conseguimos ler',
          texto: scan
              ? 'Este PDF é só imagem. Envia um com texto que se possa '
                    'selecionar.'
              : 'Aceitamos PDF ou DOCX até 10 MB.',
        ),
        const Spacer(),
      ],
      rodape: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Botao(
            'Escolher outro ficheiro',
            relevo: true,
            onTap: () =>
                enviarDocumento(context, ref, abrir: AbrirSessao.substituir),
          ),
          const SizedBox(height: 8),
          Botao.texto('Cancelar', onTap: cancelar),
        ],
      ),
    );
  }
}
