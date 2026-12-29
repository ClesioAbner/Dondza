import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../icones.dart';
import '../letra.dart';
import '../medidas.dart';
import 'tocavel.dart';

/// Uma linha da [ListaDondza].
class LinhaLista {
  const LinhaLista({
    required this.titulo,
    required this.onTap,
    this.icone,
    this.direita,
    this.rotulo,
    this.destacada = false,
    this.apagada = false,
  });

  final String titulo;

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
  });

  final List<LinhaLista> linhas;

  /// 60 nas listas, 62 no Perfil.
  final double alturaLinha;

  /// O ícone e onde começa o texto (e o separador).
  static const tamanhoIcone = 34.0;
  static const _margem = 14.0;
  static const _entreIconeTexto = 14.0;

  @override
  Widget build(BuildContext context) {
    final comIcone = linhas.any((l) => l.icone != null);
    final inicioTexto = comIcone
        ? _margem + tamanhoIcone + _entreIconeTexto
        : _margem + 4;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: CorExtra.branco,
        borderRadius: BorderRadius.circular(Raio.lista),
        border: Border.all(color: Cor.contornoBloco),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Raio.lista - 1),
        child: Column(
          children: [
            for (final (i, linha) in linhas.indexed) ...[
              if (i > 0)
                Padding(
                  padding: EdgeInsets.only(left: inicioTexto),
                  child: const SizedBox(
                    height: 1,
                    width: double.infinity,
                    child: ColoredBox(color: Cor.separador),
                  ),
                ),
              _Linha(linha, altura: alturaLinha, comIcone: comIcone),
            ],
          ],
        ),
      ),
    );
  }
}

class _Linha extends StatelessWidget {
  const _Linha(this.linha, {required this.altura, required this.comIcone});

  final LinhaLista linha;
  final double altura;
  final bool comIcone;

  @override
  Widget build(BuildContext context) {
    final linha = this.linha;
    final direita = linha.direita;
    final cor = linha.apagada ? Cor.textoApagado : Cor.texto;
    final conteudo = Container(
      constraints: BoxConstraints(minHeight: altura),
      color: linha.destacada ? Cor.menta : null,
      padding: const EdgeInsets.symmetric(
        horizontal: ListaDondza._margem,
        vertical: 6,
      ),
      child: Row(
        children: [
          if (comIcone) ...[
            SizedBox.square(
              dimension: ListaDondza.tamanhoIcone,
              child: Opacity(
                opacity: linha.apagada ? 0.45 : 1,
                child: linha.icone,
              ),
            ),
            const SizedBox(width: ListaDondza._entreIconeTexto),
          ],
          Expanded(
            child: Text(
              linha.titulo,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Letra.botao.copyWith(
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
                color: cor,
              ),
            ),
          ),
          if (direita != null) ...[
            const SizedBox(width: 8),
            Text(
              direita,
              style: Letra.apoio.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Cor.textoSecundario,
              ),
            ),
          ],
          if (linha.onTap != null) ...[
            const SizedBox(width: 6),
            const Icone(Icones.seguinte, cor: Cor.textoSecundario, tamanho: 20),
          ],
        ],
      ),
    );
    return Tocavel(
      onTap: linha.onTap,
      rotulo:
          linha.rotulo ??
          (direita == null ? linha.titulo : '${linha.titulo}, $direita'),
      child: conteudo,
    );
  }
}
