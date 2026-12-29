import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../icones.dart';
import '../letra.dart';
import '../medidas.dart';
import 'tocavel.dart';

/// Um grupo de definições: o título da secção («Geral», «Ajuda», «Sobre»)
/// e, por baixo, um só cartão branco com as [linhas] umas sobre as outras.
class GrupoLinhas extends StatelessWidget {
  const GrupoLinhas({super.key, required this.titulo, required this.linhas});

  final String titulo;
  final List<LinhaGrupo> linhas;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TituloGrupo(titulo),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: CorExtra.branco,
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
      child: Semantics(header: true, child: Text(texto, style: Letra.botao)),
    );
  }
}

/// Uma linha de um [GrupoLinhas]: o ícone verde, o título, um valor
/// cinzento opcional («10 perguntas») e a seta «›»; ou, no lugar da seta,
/// o widget [fim] (o interruptor das notificações).
class LinhaGrupo extends StatelessWidget {
  const LinhaGrupo({
    super.key,
    required this.icone,
    required this.titulo,
    this.valor,
    this.onTap,
    this.fim,
  });

  /// Um traço de [Icones].
  final String icone;
  final String titulo;
  final String? valor;

  /// Com ele, a linha é um botão com a seta.
  final VoidCallback? onTap;
  final Widget? fim;

  static const _alturaMinima = 52.0;
  static const _tamanhoIcone = 22.0;
  static const _tamanhoSeta = 18.0;

  static final _estiloTitulo = Letra.botao.copyWith(
    fontWeight: FontWeight.w500,
  );
  static final _estiloValor = Letra.apoio.copyWith(fontSize: 15);

  @override
  Widget build(BuildContext context) {
    final valor = this.valor;
    final fim = this.fim;
    final onTap = this.onTap;
    final linha = Container(
      constraints: const BoxConstraints(minHeight: _alturaMinima),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icone(icone, cor: Cor.verde, tamanho: _tamanhoIcone),
          const SizedBox(width: 14),
          Expanded(child: Text(titulo, style: _estiloTitulo)),
          if (valor != null) ...[
            const SizedBox(width: 12),
            Text(valor, style: _estiloValor),
          ],
          if (onTap != null && fim == null) ...[
            const SizedBox(width: 8),
            const Icone(
              Icones.seguinte,
              cor: Cor.textoSecundario,
              tamanho: _tamanhoSeta,
            ),
          ],
          if (fim != null) ...[const SizedBox(width: 12), fim],
        ],
      ),
    );
    if (onTap == null) {
      // Só de leitura («Conta», o email): lida como uma frase.
      return fim == null ? MergeSemantics(child: linha) : linha;
    }
    return Tocavel(
      onTap: onTap,
      rotulo: [titulo, ?valor].join(', '),
      child: linha,
    );
  }
}
