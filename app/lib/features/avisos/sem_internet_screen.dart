import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/fila_envio.dart';
import '../../design/design.dart';
import '../caminho/passo_em_curso.dart';
import 'passos_guardados.dart';

/// «Sem internet» (`5-sem-internet`): um ecrã que precisa de rede, sem
/// ela. Mostra os passos guardados no telemóvel; sem nenhum, «Ainda não
/// tens passos guardados.» e só «Tentar ligar outra vez». O cartão laranja
/// só aparece com resultados por enviar. «Tentar ligar outra vez» fecha a
/// página com `true`, para quem a abriu repetir.
class EcraSemInternet extends ConsumerWidget {
  const EcraSemInternet({super.key});

  static const titulo = 'Sem internet';
  static const semPassos = 'Ainda não tens passos guardados.';

  void _tentar(BuildContext context) =>
      context.canPop() ? context.pop(true) : context.go(Rotas.inicio);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final passos = ref.watch(passosGuardadosProvider).value ?? const [];
    final porEnviar = ref.watch(resultadosPorEnviarProvider);
    final primeiro = passos.firstOrNull;
    final tentar = primeiro == null
        ? Botao('Tentar ligar outra vez', onTap: () => _tentar(context))
        : Botao.texto('Tentar ligar outra vez', onTap: () => _tentar(context));
    return PaginaAviso(
      topo: CapaPagina(
        titulo: titulo,
        texto: 'Mas dá para marrar na mesma.',
        pose: PoseDondo.sono,
        onFechar: () => context.voltarOuIr(Rotas.inicio),
      ),
      filhos: [
        const SizedBox(height: 28),
        if (passos.isEmpty)
          Text(semPassos, style: context.letra.corpo.copyWith(fontSize: 18))
        else
          GrupoLinhas(
            titulo: 'Guardados no telemóvel',
            linhas: [
              for (final (i, passo) in passos.indexed) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: 70,
                    color: context.cores.separador,
                  ),
                _LinhaPasso(
                  passo,
                  onTap: () => context.push(ref.passoEmCurso(passo.disciplina)),
                ),
              ],
            ],
          ),
        if (porEnviar > 0) ...[
          const SizedBox(height: 16),
          _PorEnviar(porEnviar),
        ],
      ],
      principal: primeiro == null
          ? tentar
          : Botao(
              'Continuar ${primeiro.nomeDisciplina}',
              onTap: () => context.push(ref.passoEmCurso(primeiro.disciplina)),
            ),
      segundo: primeiro == null ? null : tentar,
    );
  }
}

/// «Ao quadrado, Matemática, passo 3», com a seta.
class _LinhaPasso extends StatelessWidget {
  const _LinhaPasso(this.passo, {required this.onTap});

  final PassoGuardado passo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      rotulo:
          '${passo.assunto}, ${passo.nomeDisciplina}, passo ${passo.numero}',
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
        child: Row(
          children: [
            Imagem(passo.imagem, largura: 40, altura: 40),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(passo.assunto, style: context.letra.tituloCartao),
                  Text(
                    '${passo.nomeDisciplina}, passo ${passo.numero}',
                    style: context.letra.corpo.copyWith(fontSize: 16),
                  ),
                ],
              ),
            ),
            Icone(Icones.seguinte, cor: context.cores.textoSecundario),
          ],
        ),
      ),
    );
  }
}

/// «2 resultados por enviar. Seguem sozinhos quando a rede voltar.»
class _PorEnviar extends StatelessWidget {
  const _PorEnviar(this.quantos);

  final int quantos;

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;
    final estilo = context.letra.corpo.copyWith(
      fontSize: 17,
      color: cores.texto,
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 20, 16),
      decoration: BoxDecoration(
        color: cores.cartaoConselho,
        borderRadius: BorderRadius.circular(Raio.cartaoGrande),
      ),
      child: Row(
        children: [
          Icone(Icones.subir, cor: cores.laranjaTexto),
          const SizedBox(width: 14),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: quantos == 1
                        ? '1 resultado por enviar. '
                        : '$quantos resultados por enviar. ',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const TextSpan(text: 'Seguem sozinhos quando a rede voltar.'),
                ],
              ),
              style: estilo,
            ),
          ),
        ],
      ),
    );
  }
}
