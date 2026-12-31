import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/nivel_trilha.dart';
import '../../design/design.dart';
import 'data/repositorio_quiz.dart';
import 'domain/disciplina.dart';

/// D_xxx: uma disciplina, as perguntas de cada nível e «Jogar 10
/// perguntas». A Geografia tem o seu menu (EcraGeografia).
class EcraDisciplina extends ConsumerWidget {
  const EcraDisciplina({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final disciplina = ref.watch(disciplinaProvider(id));
    void voltar() => context.voltarOuIr(Rotas.disciplinas);
    return switch (disciplina) {
      AsyncData(value: final Disciplina valor) => EcraPasso(
        onVoltar: voltar,
        filhos: _conteudo(context, valor),
        rodape: Botao(
          'Jogar ${valor.perguntasNaRonda} perguntas',
          onTap: () => context.push(Rotas.jogoDisciplina(id)),
        ),
      ),
      AsyncData() => EcraPasso(
        onVoltar: voltar,
        filhos: [
          Expanded(
            child: Center(
              child: Text(
                'Esta disciplina não existe.',
                style: context.letra.corpo,
              ),
            ),
          ),
        ],
      ),
      AsyncError() => EcraPasso(
        onVoltar: voltar,
        filhos: [
          Expanded(
            child: ErroCarregar(
              onTentar: () => ref.invalidate(disciplinasProvider),
            ),
          ),
        ],
      ),
      // A carregar: o mesmo ecrã, com o que vem do catálogo em cinzento.
      _ => ZonaEsqueleto(
        child: EcraPasso(
          onVoltar: voltar,
          filhos: _esqueleto(context),
          rodape: const Esqueleto.botao(),
        ),
      ),
    };
  }

  List<Widget> _conteudo(BuildContext context, Disciplina disciplina) {
    return [
      Center(
        child: Imagem(
          disciplina.imagem,
          largura: _ladoImagem,
          altura: _ladoImagem,
        ),
      ).surgir(context),
      const SizedBox(height: 8),
      TituloEcra(disciplina.nome, centrado: true),
      const SizedBox(height: 10),
      SubtituloEcra(disciplina.resumo, centrado: true),
      const SizedBox(height: 20),
      Row(
        children: [
          for (final (i, nivel) in NivelTrilha.values.indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: CartaoNumero(
                valor: '${disciplina.porNivel[nivel] ?? 0}',
                rotulo: nivel.texto,
              ).entrar(context, atraso: Duration(milliseconds: 100 + 60 * i)),
            ),
          ],
        ],
      ),
      const SizedBox(height: 18),
      Text(
        disciplina.temas,
        textAlign: TextAlign.center,
        style: context.letra.corpo.copyWith(fontSize: 14, height: 1.6),
      ),
      const SizedBox(height: 22),
      // O fluxo só abre o Caminho pelo «Continuar» do Início; daqui vê-se o
      // de qualquer disciplina, com os 3 níveis.
      _verCaminho(context).entrar(context, atraso: _atrasoCaminho),
      const SizedBox(height: 16),
      const Spacer(),
    ];
  }

  /// A imagem, o nome, o resumo, os três níveis e os temas em cinzento.
  List<Widget> _esqueleto(BuildContext context) => [
    const Center(child: Esqueleto.circulo(_ladoImagem)),
    const SizedBox(height: 14),
    const Center(child: Esqueleto.linha(largura: 230, altura: 26)),
    const SizedBox(height: 14),
    const Center(child: Esqueleto.linha(largura: 190)),
    const SizedBox(height: 22),
    Row(
      children: [
        for (var i = 0; i < NivelTrilha.values.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          const Expanded(child: EsqueletoCartaoNumero()),
        ],
      ],
    ),
    const SizedBox(height: 22),
    const Center(child: Esqueleto.linha(largura: 250, altura: 12)),
    const SizedBox(height: 24),
    _verCaminho(context),
    const SizedBox(height: 16),
    const Spacer(),
  ];

  /// «Ver o caminho»: não depende do catálogo, aparece já a carregar.
  Widget _verCaminho(BuildContext context) => CartaoLinha(
    inicio: Icone(Icones.bandeira, cor: context.cores.verde, tamanho: 22),
    titulo: 'Ver o caminho',
    detalhe: 'Lições do nível Iniciante ao Difícil',
    espacoDetalhe: 2,
    alturaMinima: 64,
    seta: true,
    tamanhoSeta: 18,
    onTap: () => context.push(Rotas.caminho(id)),
  );

  static const _ladoImagem = 148.0;

  /// Entra depois dos 3 cartões dos níveis.
  static const _atrasoCaminho = Duration(milliseconds: 300);
}
