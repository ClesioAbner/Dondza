import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import 'agradecimentos.dart';
import 'documento_legal_screen.dart';
import 'widgets/capa_legal.dart';
import 'widgets/esqueleto_pagina_legal.dart';
import 'widgets/pagina_com_capa.dart';
import 'widgets/partes_legais.dart';

/// Khanimambo (`7-agradecimentos`), aberto em «Privacidade e termos»: a
/// capa laranja com o Dondo a acenar e a frase; por baixo, cada grupo com
/// as suas pessoas (o nome a 18/700 e o que fez a 15,5), uma linha fina
/// entre pessoas do mesmo grupo; no fim, a frase a negrito.
class EcraAgradecimentos extends ConsumerStatefulWidget {
  const EcraAgradecimentos({super.key});

  /// O Dondo a acenar.
  static const dondo = 'assets/img/dondo3d/dondo3d_ola.png';

  @override
  ConsumerState<EcraAgradecimentos> createState() => _EstadoAgradecimentos();
}

class _EstadoAgradecimentos extends ConsumerState<EcraAgradecimentos> {
  final _deslizar = ScrollController();

  @override
  void dispose() {
    _deslizar.dispose();
    super.dispose();
  }

  void _voltar() => context.voltarOuIr(Rotas.privacidade);

  @override
  Widget build(BuildContext context) {
    return switch (ref.watch(agradecimentosProvider)) {
      AsyncData(:final value) => _pagina(value),
      AsyncError() => PaginaSimples(
        onVoltar: _voltar,
        child: ErroCarregar(
          onTentar: () => ref.invalidate(agradecimentosProvider),
        ),
      ),
      _ => EsqueletoPaginaLegal.agradecimentos(onVoltar: _voltar),
    };
  }

  Widget _pagina(Agradecimentos agradecimentos) {
    final texto = LetraLegal.texto(context);
    return PaginaComCapa(
      titulo: agradecimentos.titulo,
      cor: CorCapa.laranja,
      deslizar: _deslizar,
      onVoltar: _voltar,
      capa: CapaLegal(
        titulo: agradecimentos.titulo,
        cor: CorCapa.laranja,
        dondo: EcraAgradecimentos.dondo,
        linhas: [Pedaco(agradecimentos.frase)],
        linhasGrandes: true,
        onVoltar: _voltar,
      ),
      folha: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, grupo) in agradecimentos.grupos.indexed) ...[
            if (i > 0) const SizedBox(height: 36),
            Semantics(
              header: true,
              child: Text(
                grupo.nome,
                style: LetraLegal.rotulo(context)
                    .copyWith(fontSize: 16.5, height: 1.3),
              ),
            ),
            for (final (j, pessoa) in grupo.pessoas.indexed) ...[
              if (j > 0)
                ColoredBox(
                  color: CoresLegal.de(context).linha,
                  child: const SizedBox(height: 1),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pessoa.nome,
                        style: context.letra.titulo.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        pessoa.texto,
                        style: texto.copyWith(
                          fontSize: 15.5,
                          height: 22 / 15.5,
                          color: CoresLegal.de(context).explicacao,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
          if (agradecimentos.fim.isNotEmpty) ...[
            const SizedBox(height: 32),
            Text(agradecimentos.fim, style: LetraLegal.forte(context)),
          ],
        ],
      ),
    );
  }
}
