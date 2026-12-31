import 'package:flutter/widgets.dart';

import '../cores_tema.dart';
import '../icones.dart';
import 'esqueleto.dart';
import 'tocavel.dart';

/// Uma linha de [ListaFina]: o nome e, à direita, a seta (com [onTap]),
/// um número a negrito ([valor]) ou outra coisa ([fim], um interruptor).
@immutable
class LinhaFina {
  const LinhaFina(
    this.titulo, {
    this.subtitulo,
    this.onTap,
    this.valor,
    this.fim,
    this.cor,
  });

  final String titulo;
  final String? subtitulo;
  final VoidCallback? onTap;

  /// Um número ou texto curto a negrito, à direita (Apagar a conta).
  final String? valor;

  /// Um botão ou interruptor à direita, no lugar da seta.
  final Widget? fim;

  /// A cor do nome (vermelho em «Desbloquear»…); por omissão, a do texto.
  final Color? cor;
}

/// Linhas finas no fundo da página, sem cartão (`7-privacidade-e-termos`,
/// `7-apagar-conta`): o [titulo] do grupo em cinzento, nomes de 18 e um
/// separador de 1 entre as linhas, de margem a margem.
class ListaFina extends StatelessWidget {
  const ListaFina({super.key, this.titulo, required this.linhas});

  final String? titulo;
  final List<LinhaFina> linhas;

  /// A altura mínima de cada linha.
  static const alturaLinha = 52.0;

  @override
  Widget build(BuildContext context) {
    final titulo = this.titulo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (titulo != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Semantics(
              header: true,
              child: Text(
                titulo,
                style: context.letra.apoio.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: context.cores.textoSecundario,
                ),
              ),
            ),
          ),
        for (final (i, linha) in linhas.indexed) ...[
          if (i > 0)
            SizedBox(
              height: 1,
              child: ColoredBox(color: context.cores.separador),
            ),
          _Linha(linha),
        ],
      ],
    );
  }
}

class _Linha extends StatelessWidget {
  const _Linha(this.linha);

  final LinhaFina linha;

  @override
  Widget build(BuildContext context) {
    final linha = this.linha;
    // O nome, o subtítulo e o valor lêem-se juntos («Passos feitos, 10»);
    // o interruptor ou o botão do fim fica à parte, com o seu nome.
    final texto = Row(
      children: [
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                linha.titulo,
                style: context.letra.corpo.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                  color: linha.cor ?? context.cores.texto,
                ),
              ),
              if (linha.subtitulo case final subtitulo?)
                Text(
                  subtitulo,
                  style: context.letra.apoio.copyWith(
                    fontSize: 14.5,
                    color: context.cores.textoSecundario,
                  ),
                ),
            ],
          ),
        ),
        if (linha.valor case final valor?) ...[
          const SizedBox(width: 12),
          Text(
            valor,
            style: context.letra.corpo.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: context.cores.texto,
            ),
          ),
        ],
        if (linha.onTap != null && linha.fim == null) ...[
          const SizedBox(width: 8),
          Icone(
            Icones.seguinte,
            cor: context.cores.textoSecundario,
            tamanho: 20,
          ),
        ],
      ],
    );
    final Widget parteTexto = linha.onTap == null
        ? MergeSemantics(child: texto)
        : Tocavel(
            onTap: linha.onTap,
            rotulo: [linha.titulo, ?linha.subtitulo].join(', '),
            child: texto,
          );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: ListaFina.alturaLinha),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(child: parteTexto),
            if (linha.fim case final fim?) ...[const SizedBox(width: 12), fim],
          ],
        ),
      ),
    );
  }
}

/// A [ListaFina] a carregar: [linhas] linhas com o nome (e, com [fim], o
/// texto da direita) em cinzento, com os mesmos separadores.
class EsqueletoListaFina extends StatelessWidget {
  const EsqueletoListaFina({super.key, required this.linhas, this.fim = false});

  final int linhas;
  final bool fim;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < linhas; i++) ...[
          if (i > 0)
            SizedBox(
              height: 1,
              child: ColoredBox(color: context.cores.separador),
            ),
          SizedBox(
            height: ListaFina.alturaLinha,
            child: Row(
              children: [
                Esqueleto.linha(
                  largura: Esqueleto.larguraDe(i) * 0.6,
                  altura: 16,
                ),
                const Spacer(),
                if (fim) const Esqueleto.linha(largura: 84, altura: 14),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
