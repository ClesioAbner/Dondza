import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../design/design.dart';
import 'controlador_estudo.dart';
import 'domain/estudo.dart';
import 'widgets/excerto_documento.dart';
import 'widgets/redirecionar.dart';

/// O fim da sessão (`11-resultado`): «8 certas em 10», o tempo e uma
/// marca por pergunta; as que falhou, com a página, e «Marrar as 2 que
/// falhei». Sem falhas, a lista e esse botão desaparecem e fica «Nova
/// sessão».
class EcraFimEstudo extends ConsumerWidget {
  const EcraFimEstudo({super.key, required this.documento});

  final String documento;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resultado = ref.watch(fimEstudoProvider);
    if (resultado == null || resultado.documento != documento) {
      return const Redirecionar(Rotas.estudar);
    }
    void voltar() => context.go(Rotas.estudar);
    void novaSessao() => context.go(Rotas.estudoDoc(documento));
    final falhadas = resultado.falhadas;
    final certas = resultado.certas;
    final total = resultado.total;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) voltar();
      },
      child: Scaffold(
        backgroundColor: context.cores.fundo,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CabecaResultado(
              cor: CorCabeca.passou,
              numero: '$certas',
              subtitulo: '',
              titulo: '${certas == 1 ? 'certa' : 'certas'} em $total',
              corpo: resultado.textoTempo,
              dondo: certas * 2 >= total
                  ? EstadoDondo.festeja
                  : EstadoDondo.explica,
              fundo: _Marcas(resultado.marcas),
              onFechar: voltar,
            ),
            Expanded(
              child: falhadas.isEmpty
                  ? const SizedBox.shrink()
                  : ListaQueEsbate(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 26, 20, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                'Falta-te perceber estas',
                                style: context.letra.titulo.copyWith(
                                  fontSize: 22,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            for (final (i, falhada) in falhadas.indexed) ...[
                              if (i > 0)
                                Divider(
                                  height: 1,
                                  color: context.cores.separador,
                                ),
                              _Falhada(falhada),
                            ],
                          ],
                        ),
                      ),
                    ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  Margem.ecra,
                  8,
                  Margem.ecra,
                  8,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (falhadas.isNotEmpty) ...[
                      Botao(
                        resultado.textoMarrar,
                        onTap: () =>
                            context.go(Rotas.estudoDoc(documento, erros: true)),
                      ),
                      const SizedBox(height: 6),
                      Botao.texto('Nova sessão', onTap: novaSessao),
                    ] else
                      Botao('Nova sessão', onTap: novaSessao),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Uma marca por pergunta: branca a certa, laranja a falhada.
class _Marcas extends StatelessWidget {
  const _Marcas(this.marcas);

  final List<bool> marcas;

  @override
  Widget build(BuildContext context) {
    final certas = marcas.where((c) => c).length;
    return Semantics(
      label: '$certas certas, ${marcas.length - certas} falhadas',
      excludeSemantics: true,
      child: Row(
        children: [
          for (final (i, certa) in marcas.indexed) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: Container(
                height: 10,
                decoration: BoxDecoration(
                  color: certa ? context.cores.cartao : CorExtra.haloLaranja,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// «Que organelo é este?» / «Pergunta 3, página 3». Tocar mostra o
/// pedaço do documento onde está a resposta.
class _Falhada extends StatelessWidget {
  const _Falhada(this.falhada);

  final FalhadaEstudo falhada;

  @override
  Widget build(BuildContext context) {
    final excerto = falhada.excerto;
    return Tocavel(
      rotulo: '${falhada.pergunta.enunciado}, ${falhada.detalhe}',
      onTap: excerto == null
          ? null
          : () => abrirFolha<void>(
              context,
              conteudo: (_) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    falhada.pergunta.enunciado,
                    style: context.letra.titulo.copyWith(fontSize: 22),
                  ),
                  const SizedBox(height: 16),
                  ExcertoDoDocumento(excerto),
                  const SizedBox(height: 24),
                ],
              ),
            ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    falhada.pergunta.enunciado,
                    style: context.letra.botao.copyWith(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: context.cores.texto,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    falhada.detalhe,
                    style: context.letra.apoio.copyWith(
                      fontSize: 14,
                      color: context.cores.textoSecundario,
                    ),
                  ),
                ],
              ),
            ),
            if (excerto != null)
              Icone(
                Icones.seguinte,
                cor: context.cores.textoSecundario,
                tamanho: 20,
              ),
          ],
        ),
      ),
    );
  }
}
