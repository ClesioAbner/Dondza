import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../design/design.dart';
import 'data/repositorio_estudo.dart';
import 'widgets/folhas_estudo.dart';
import 'widgets/redirecionar.dart';

/// Reportar e Reportado: a pergunta e a folha «Qual é o problema?». Depois
/// de escolher, o aviso «Obrigado. Vamos rever.» e «Próxima pergunta».
///
/// Fecha com `true` quando a pergunta foi reportada (o estudo salta-a) e
/// com `false` quando se fecha a folha sem escolher.
class EcraReportar extends ConsumerStatefulWidget {
  const EcraReportar({
    super.key,
    required this.documento,
    required this.pergunta,
  });

  final String documento;
  final String pergunta;

  @override
  ConsumerState<EcraReportar> createState() => _EstadoReportar();
}

class _EstadoReportar extends ConsumerState<EcraReportar> {
  var _reportada = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _escolher());
  }

  Future<void> _escolher() async {
    if (!mounted) return;
    final motivo = await escolherMotivo(context);
    if (!mounted) return;
    if (motivo == null) {
      context.pop(false);
      return;
    }
    try {
      await ref
          .read(repositorioEstudoProvider)
          .reportar(widget.documento, widget.pergunta, motivo);
    } on Object {
      if (!mounted) return;
      avisarFalha(context, 'Sem ligação. Tenta outra vez.');
      context.pop(false);
      return;
    }
    // Estudar mostra o documento já sem a pergunta.
    ref.invalidate(documentosProvider);
    if (mounted) setState(() => _reportada = true);
  }

  @override
  Widget build(BuildContext context) {
    final documentos = ref.watch(documentosProvider).value;
    if (documentos == null) return const Scaffold(body: ACarregar());
    final enunciado = documentos
        .where((d) => d.id == widget.documento)
        .expand((d) => d.perguntas)
        .where((p) => p.id == widget.pergunta)
        .firstOrNull
        ?.enunciado;
    if (enunciado == null) return const Redirecionar(Rotas.estudar);

    return PopScope(
      // Depois de reportar, voltar também passa à pergunta seguinte.
      canPop: !_reportada,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) context.pop(true);
      },
      child: EcraPasso(
        onVoltar: () => context.pop(_reportada),
        filhos: [const SizedBox(height: 28), TituloEcra(enunciado)],
        rodape: _reportada
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _Obrigado(),
                  const SizedBox(height: 20),
                  Botao(
                    'Próxima pergunta',
                    relevo: true,
                    onTap: () => context.pop(true),
                  ),
                ],
              )
            : null,
      ),
    );
  }
}

/// O aviso escuro «Obrigado. Vamos rever.» com o visto verde.
class _Obrigado extends StatelessWidget {
  const _Obrigado();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        // Cresce com a letra do sistema em vez de a cortar.
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Cor.texto,
          borderRadius: BorderRadius.circular(Raio.campo),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icone(
              Icones.certo,
              cor: CorExtra.certoNoite,
              tamanho: 20,
              espessura: 3,
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                'Obrigado. Vamos rever.',
                style: Letra.botao.copyWith(
                  fontWeight: FontWeight.w600,
                  color: CorExtra.branco,
                ),
              ),
            ),
          ],
        ),
      ).entrar(context),
    );
  }
}
