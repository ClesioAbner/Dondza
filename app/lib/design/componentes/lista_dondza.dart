import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../cores_tema.dart';
import '../icones.dart';
import '../medidas.dart';
import '../movimento.dart';
import 'esqueleto.dart';
import 'tocavel.dart';

/// Uma linha da [ListaDondza].
class LinhaLista {
  const LinhaLista({
    required this.titulo,
    required this.onTap,
    this.subtitulo,
    this.icone,
    this.direita,
    this.rotulo,
    this.destacada = false,
    this.apagada = false,
    this.cor,
    this.seta = true,
    this.chave,
  });

  final String titulo;

  /// A linha cinzenta por baixo do título («Matemática, passo 3»).
  final String? subtitulo;

  /// `null`: a linha não se toca (e não tem seta).
  final VoidCallback? onTap;

  /// A imagem à esquerda (a disciplina, o modo de jogo).
  final Widget? icone;

  /// O texto à direita, só quando diz alguma coisa («3 de 5», «Feita»).
  final String? direita;

  /// O que o leitor de ecrã diz, se não for o título e o [direita].
  final String? rotulo;

  /// A linha da própria pessoa (classificação): fundo menta.
  final bool destacada;

  /// Ainda não se pode escolher (a cinzento).
  final bool apagada;

  /// A cor do título, se não for a do texto (as acções de uma pessoa:
  /// «Desafiar» a verde, «Denunciar» a vermelho).
  final Color? cor;

  /// A seta das linhas que se tocam; as acções não a têm.
  final bool seta;

  /// Quem é a linha (a pessoa na sala): uma linha nova aparece em 200 ms.
  final Object? chave;
}

/// A lista da Dondza (Disciplinas, Jogar, sala): um só bloco branco, com
/// cantos de 22 e contorno fino, sem sombra. Cada linha tem o ícone, o nome,
/// o texto à direita e a seta; o separador começa no texto. Tudo alinhado,
/// sem desvios.
class ListaDondza extends StatelessWidget {
  const ListaDondza({
    super.key,
    required this.linhas,
    this.alturaLinha = Altura.linha,
    this.tamanhoIcone = tamanhoIconeOmissao,
    this.grande = false,
  });

  final List<LinhaLista> linhas;

  /// 60 nas listas, 62 no Perfil.
  final double alturaLinha;

  /// O ícone (34; os avatares da sala, 40).
  final double tamanhoIcone;

  /// Linhas grandes, com a letra maior (18 e 16): as Bandeiras.
  final bool grande;

  /// O ícone e onde começa o texto (e o separador).
  static const tamanhoIconeOmissao = 34.0;

  /// Quanto demora a aparecer uma linha nova.
  static const _aparecer = Duration(milliseconds: 200);
  static const _margem = 14.0;
  static const _entreIconeTexto = 14.0;

  Widget _linha(LinhaLista linha, double margem) => _Linha(
    linha,
    altura: alturaLinha,
    comIcone: linhas.any((l) => l.icone != null),
    tamanhoIcone: tamanhoIcone,
    margem: margem,
    grande: grande,
  );

  @override
  Widget build(BuildContext context) {
    final comIcone = linhas.any((l) => l.icone != null);
    final margem = tamanhoIcone > tamanhoIconeOmissao ? 16.0 : _margem;
    final inicioTexto = comIcone
        ? margem + tamanhoIcone + _entreIconeTexto
        : _margem + 4;
    final semMovimento = context.semMovimento;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.cores.cartao,
        borderRadius: BorderRadius.circular(Raio.lista),
        border: Border.all(color: context.cores.contornoBloco),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Raio.lista - 1),
        child: Column(
          children: [
            for (final (i, linha) in linhas.indexed) ...[
              if (i > 0)
                Padding(
                  padding: EdgeInsets.only(left: inicioTexto),
                  child: SizedBox(
                    height: 1,
                    width: double.infinity,
                    child: ColoredBox(color: context.cores.separador),
                  ),
                ),
              if (linha.chave case final chave?)
                KeyedSubtree(
                  key: ValueKey(chave),
                  child: semMovimento
                      ? _linha(linha, margem)
                      : _linha(
                          linha,
                          margem,
                        ).animate().fadeIn(duration: _aparecer),
                )
              else
                _linha(linha, margem),
            ],
          ],
        ),
      ),
    );
  }
}

class _Linha extends StatelessWidget {
  const _Linha(
    this.linha, {
    required this.altura,
    required this.comIcone,
    required this.tamanhoIcone,
    required this.margem,
    required this.grande,
  });

  final LinhaLista linha;
  final double altura;
  final bool comIcone;
  final double tamanhoIcone;
  final double margem;
  final bool grande;

  @override
  Widget build(BuildContext context) {
    final linha = this.linha;
    final direita = linha.direita;
    final cor = linha.apagada
        ? context.cores.textoApagado
        : (linha.cor ?? context.cores.texto);
    final conteudo = Container(
      constraints: BoxConstraints(minHeight: altura),
      color: linha.destacada ? context.cores.menta : null,
      padding: EdgeInsets.symmetric(horizontal: margem, vertical: 6),
      child: Row(
        children: [
          if (comIcone) ...[
            SizedBox.square(
              dimension: tamanhoIcone,
              child: Opacity(
                opacity: linha.apagada ? 0.45 : 1,
                child: linha.icone,
              ),
            ),
            const SizedBox(width: ListaDondza._entreIconeTexto),
          ],
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  linha.titulo,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.letra.botao.copyWith(
                    fontSize: grande ? 18 : 16.5,
                    fontWeight: FontWeight.w700,
                    color: cor,
                  ),
                ),
                if (linha.subtitulo case final subtitulo?)
                  Text(
                    subtitulo,
                    style: context.letra.apoio.copyWith(
                      fontSize: grande ? 16 : 14.5,
                      color: context.cores.textoSecundario,
                    ),
                  ),
              ],
            ),
          ),
          if (direita != null) ...[
            const SizedBox(width: 8),
            Text(
              direita,
              style: context.letra.apoio.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: context.cores.textoSecundario,
              ),
            ),
          ],
          if (linha.onTap != null && linha.seta) ...[
            const SizedBox(width: 6),
            Icone(
              Icones.seguinte,
              cor: context.cores.textoSecundario,
              tamanho: 20,
            ),
          ],
        ],
      ),
    );
    return Tocavel(
      onTap: linha.onTap,
      rotulo:
          linha.rotulo ?? [linha.titulo, ?linha.subtitulo, ?direita].join(', '),
      child: conteudo,
    );
  }
}

/// A [ListaDondza] a carregar: o mesmo bloco, com [linhas] linhas em
/// cinzento (o ícone, o nome, com [subtitulo] a linha de baixo, e a seta).
class EsqueletoLista extends StatelessWidget {
  const EsqueletoLista({
    super.key,
    required this.linhas,
    this.alturaLinha = Altura.linha,
    this.tamanhoIcone = ListaDondza.tamanhoIconeOmissao,
    this.icone = true,
    this.iconeRedondo = false,
    this.subtitulo = false,
    this.direita = false,
    this.seta = true,
    this.marca = false,
  });

  final int linhas;
  final double alturaLinha;
  final double tamanhoIcone;

  /// Com o ícone à esquerda; [iconeRedondo] nas pessoas (avatares).
  final bool icone;
  final bool iconeRedondo;

  /// Com a linha cinzenta por baixo do nome.
  final bool subtitulo;

  /// Com o texto curto à direita («3 de 5», «Criou a sala»).
  final bool direita;
  final bool seta;

  /// Com a marca redonda da [ListaEscolha] no lugar da seta.
  final bool marca;

  /// O lado da marca redonda.
  static const _marca = 24.0;

  @override
  Widget build(BuildContext context) {
    final margem = tamanhoIcone > ListaDondza.tamanhoIconeOmissao
        ? 16.0
        : ListaDondza._margem;
    final inicioTexto = icone
        ? margem + tamanhoIcone + ListaDondza._entreIconeTexto
        : ListaDondza._margem + 4;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.cores.cartao,
        borderRadius: BorderRadius.circular(Raio.lista),
        border: Border.all(color: context.cores.contornoBloco),
      ),
      child: Column(
        children: [
          for (var i = 0; i < linhas; i++) ...[
            if (i > 0)
              Padding(
                padding: EdgeInsets.only(left: inicioTexto),
                child: SizedBox(
                  height: 1,
                  width: double.infinity,
                  child: ColoredBox(color: context.cores.separador),
                ),
              ),
            Container(
              constraints: BoxConstraints(minHeight: alturaLinha),
              padding: EdgeInsets.symmetric(horizontal: margem, vertical: 6),
              child: Row(
                children: [
                  if (icone) ...[
                    Esqueleto(
                      largura: tamanhoIcone,
                      altura: tamanhoIcone,
                      raio: iconeRedondo ? tamanhoIcone / 2 : 10,
                    ),
                    const SizedBox(width: ListaDondza._entreIconeTexto),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Esqueleto.linha(
                          largura: Esqueleto.larguraDe(i),
                          altura: 16,
                        ),
                        if (subtitulo) ...[
                          const SizedBox(height: 8),
                          Esqueleto.linha(
                            largura: Esqueleto.larguraDe(i + 3) * 0.7,
                            altura: 12,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (direita) ...[
                    const SizedBox(width: 8),
                    const Esqueleto.linha(largura: 56, altura: 12),
                  ],
                  if (marca) ...[
                    const SizedBox(width: 14),
                    const Esqueleto.circulo(_marca),
                  ] else if (seta) ...[
                    const SizedBox(width: 6),
                    Icone(
                      Icones.seguinte,
                      cor: context.cores.esqueleto,
                      tamanho: 20,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
