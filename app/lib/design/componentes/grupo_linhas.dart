import 'package:flutter/widgets.dart';

import '../cores_tema.dart';
import '../icones.dart';
import '../medidas.dart';
import 'tocavel.dart';

/// Um grupo de definições: o título da secção («Geral», «Ajuda», «Sobre»)
/// e, por baixo, um só cartão branco com as [linhas] umas sobre as outras.
class GrupoLinhas extends StatelessWidget {
  const GrupoLinhas({super.key, this.titulo, required this.linhas});

  /// `null`: o cartão sozinho, sem título por cima.
  final String? titulo;

  /// Em geral [LinhaGrupo]; uma linha diferente («Como entras») também serve.
  final List<Widget> linhas;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (titulo case final titulo?) TituloGrupo(titulo),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: context.cores.cartao,
            borderRadius: BorderRadius.circular(Raio.cartao),
            boxShadow: Sombra.suave,
          ),
          child: Column(children: linhas),
        ),
      ],
    );
  }
}

/// O título de um grupo («Geral», «Ganhas», «Os teus dados»): 16, peso
/// 700, um pouco para dentro. Também por cima dos blocos que não são um
/// [GrupoLinhas] (os Segmentos da Privacidade, as grelhas das Medalhas).
class TituloGrupo extends StatelessWidget {
  const TituloGrupo(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 6),
      child: Semantics(
        header: true,
        child: Text(texto, style: context.letra.botao),
      ),
    );
  }
}

/// Uma linha de um [GrupoLinhas]: o ícone verde, o título (e, se houver,
/// o [subtitulo] cinzento por baixo), um valor cinzento opcional
/// («10 perguntas») e a seta «›»; ou, no lugar da seta, o widget [fim] (um
/// interruptor).
///
/// Com [onTap] e [fim] ao mesmo tempo (Lembrete), tocar no texto faz
/// [onTap] e o [fim] responde sozinho, cada um com o seu rótulo.
class LinhaGrupo extends StatelessWidget {
  const LinhaGrupo({
    super.key,
    required this.icone,
    required this.titulo,
    this.subtitulo,
    this.valor,
    this.onTap,
    this.fim,
  });

  /// Um traço de [Icones].
  final String icone;
  final String titulo;
  final String? subtitulo;
  final String? valor;

  /// Com ele, a linha é um botão com a seta.
  final VoidCallback? onTap;
  final Widget? fim;

  static const _alturaMinima = 52.0;
  static const _tamanhoIcone = 22.0;
  static const _tamanhoSeta = 18.0;

  static TextStyle _estiloTitulo(BuildContext context) =>
      context.letra.botao.copyWith(fontWeight: FontWeight.w500);
  static TextStyle _estiloValor(BuildContext context) =>
      context.letra.apoio.copyWith(fontSize: 15);

  @override
  Widget build(BuildContext context) {
    final subtitulo = this.subtitulo;
    final valor = this.valor;
    final fim = this.fim;
    final onTap = this.onTap;
    final texto = Row(
      children: [
        Icone(icone, cor: context.cores.verde, tamanho: _tamanhoIcone),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(titulo, style: _estiloTitulo(context)),
              if (subtitulo != null)
                Text(subtitulo, style: _estiloValor(context)),
            ],
          ),
        ),
        if (valor != null) ...[
          const SizedBox(width: 12),
          Text(valor, style: _estiloValor(context)),
        ],
        if (onTap != null && fim == null) ...[
          const SizedBox(width: 8),
          Icone(
            Icones.seguinte,
            cor: context.cores.textoSecundario,
            tamanho: _tamanhoSeta,
          ),
        ],
      ],
    );
    final rotulo = [titulo, ?subtitulo, ?valor].join(', ');
    Widget caixa(Widget filho) => Container(
      constraints: const BoxConstraints(minHeight: _alturaMinima),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      alignment: Alignment.centerLeft,
      child: filho,
    );

    if (fim == null) {
      if (onTap == null) {
        // Só de leitura («Entras com»): lida como uma frase.
        return MergeSemantics(child: caixa(texto));
      }
      return Tocavel(onTap: onTap, rotulo: rotulo, child: caixa(texto));
    }
    return Row(
      children: [
        Expanded(
          child: onTap == null
              ? MergeSemantics(child: caixa(texto))
              : Tocavel(onTap: onTap, rotulo: rotulo, child: caixa(texto)),
        ),
        Padding(padding: const EdgeInsets.fromLTRB(0, 8, 16, 8), child: fim),
      ],
    );
  }
}
