import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../cores_tema.dart';
import '../icones.dart';
import '../medidas.dart';
import '../movimento.dart';
import 'tocavel.dart';

/// Botão do design (`INTERFACE.md`, secção 2). Todos são lisos (sem sombra
/// nem rebordo em baixo), têm cantos de 18 e ocupam a largura toda, menos o
/// [Botao.claro]. Ao tocar, escurecem 8 % e encolhem (ver [Tocavel]).
/// Desligado (`onTap: null`), o principal fica cinzento-verde e os outros
/// a 45 %.
///
/// - [Botao.new]: verde, o principal: um por ecrã, em baixo.
/// - [Botao.claro]: branco e à medida do texto, dentro de um cartão verde.
/// - [Botao.branco]: branco a toda a largura, sobre foto (Capa) ou num
///   cartão verde («Jogar agora», com um [simbolo]).
/// - [Botao.suave]: verde muito claro com texto escuro («Cancelar» da
///   procura).
/// - [Botao.contorno]: branco com contorno, para Google e Facebook.
/// - [Botao.textoClaro]: só o texto branco, 48 de altura, sobre foto (Capa:
///   «Já tenho conta»).
/// - [Botao.texto]: só o texto verde-escuro, 48 de altura, o segundo botão
///   de um ecrã (Resultado: «Voltar ao início»).
/// - [Botao.perigo]: vermelho, só para apagar a conta (ApagarConta).
/// - [Botao.textoPerigo]: só o texto vermelho a 14 (Definições: «Apagar
///   conta»).
/// - [Botao.linha]: sem fundo, contorno de 1,5, 48 de altura e cantos de 16
///   (Perfil: «Editar perfil»).
class Botao extends StatelessWidget {
  const Botao(this.texto, {super.key, required this.onTap, this.icone})
    : _estilo = _Estilo.principal,
      simbolo = null;

  const Botao.claro(this.texto, {super.key, required this.onTap, this.icone})
    : _estilo = _Estilo.claro,
      simbolo = null;

  const Botao.branco(this.texto, {super.key, required this.onTap, this.simbolo})
    : _estilo = _Estilo.branco,
      icone = null;

  const Botao.suave(this.texto, {super.key, required this.onTap})
    : _estilo = _Estilo.suave,
      icone = null,
      simbolo = null;

  const Botao.contorno(
    this.texto, {
    super.key,
    required this.onTap,
    this.simbolo,
  }) : _estilo = _Estilo.contorno,
       icone = null;

  const Botao.textoClaro(this.texto, {super.key, required this.onTap})
    : _estilo = _Estilo.textoClaro,
      icone = null,
      simbolo = null;

  const Botao.texto(this.texto, {super.key, required this.onTap})
    : _estilo = _Estilo.texto,
      icone = null,
      simbolo = null;

  const Botao.perigo(this.texto, {super.key, required this.onTap})
    : _estilo = _Estilo.perigo,
      icone = null,
      simbolo = null;

  const Botao.textoPerigo(this.texto, {super.key, required this.onTap})
    : _estilo = _Estilo.textoPerigo,
      icone = null,
      simbolo = null;

  const Botao.linha(this.texto, {super.key, required this.onTap})
    : _estilo = _Estilo.linha,
      icone = null,
      simbolo = null;

  final String texto;

  /// `null` desliga o botão.
  final VoidCallback? onTap;

  /// Ícone de [Icones] antes do texto.
  final String? icone;

  /// Um símbolo a cores antes do texto (o «G» do Google).
  final Widget? simbolo;

  final _Estilo _estilo;

  /// `opacity: 0.45` dos HTML.
  static const _opacidadeDesligado = 0.45;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      child: Builder(builder: _desenhar),
    );
  }

  /// Desenha o botão dentro do [Tocavel], para saber se está premido.
  Widget _desenhar(BuildContext context) {
    final desligado = onTap == null;
    final premido = Tocavel.premido(context);
    final apagado = desligado && _estilo == _Estilo.principal;
    final cores = apagado
        ? _Estilo.coresApagado(context.cores)
        : _estilo.cores(context.cores);
    final claro = _estilo == _Estilo.claro;
    final peso = _estilo.peso;
    final estilo = context.letra.botao.copyWith(
      fontSize: _estilo.tamanhoLetra,
      fontWeight: peso,
      color: premido && cores.fundo == null
          ? _escurecer(cores.texto)
          : cores.texto,
    );

    final fundo = cores.fundo;
    final botao = AnimatedContainer(
      duration: context.semMovimento
          ? Duration.zero
          : (premido ? Movimento.premir : Movimento.soltar),
      height: _estilo.altura,
      width: claro ? null : double.infinity,
      padding: claro ? const EdgeInsets.symmetric(horizontal: 22) : null,
      alignment: claro ? null : Alignment.center,
      decoration: BoxDecoration(
        color: premido && fundo != null ? _escurecer(fundo) : fundo,
        borderRadius: BorderRadius.circular(_estilo.raio),
        border: cores.contorno == null
            ? null
            : Border.all(
                color: cores.contorno!,
                width: _estilo.larguraContorno,
              ),
      ),
      child: _conteudo(estilo, cores.texto),
    );

    if (!desligado || apagado) return botao;
    return Opacity(opacity: _opacidadeDesligado, child: botao);
  }

  static Color _escurecer(Color cor) =>
      Color.lerp(cor, const Color(0xFF000000), Movimento.escurecerPremido)!;

  Widget _conteudo(TextStyle estilo, Color cor) {
    final icone = this.icone;
    final simbolo = this.simbolo;
    final claro = _estilo == _Estilo.claro;
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icone != null) ...[
          Icone(icone, cor: cor, tamanho: claro ? 16 : 20),
          const SizedBox(width: 8),
        ],
        if (simbolo != null) ...[simbolo, const SizedBox(width: 12)],
        Flexible(
          child: Text(
            texto,
            style: estilo,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

enum _Estilo {
  principal(Altura.botao, FontWeight.w700),
  claro(Altura.toque, FontWeight.w800),
  branco(Altura.botao, FontWeight.w700),
  contorno(Altura.botao, FontWeight.w700),
  textoClaro(Altura.toque, FontWeight.w700),
  suave(Altura.botao, FontWeight.w800),
  texto(Altura.toque, FontWeight.w700),
  perigo(Altura.botao, FontWeight.w700),
  textoPerigo(Altura.toque, FontWeight.w700),
  linha(Altura.toque, FontWeight.w700);

  const _Estilo(this.altura, this.peso);

  final double altura;
  final FontWeight peso;

  /// `inset 0 0 0 1.5px` dos botões com contorno.
  double get larguraContorno => 1.5;

  /// 15 nos botões dentro de cartões e no «Editar perfil», 14 no «Apagar
  /// conta» das Definições, 16 nos outros.
  double get tamanhoLetra => switch (this) {
    claro || linha => 15,
    textoPerigo => 14,
    _ => 16,
  };

  double get raio => switch (this) {
    claro => Raio.botaoCartao,
    linha => Raio.campo,
    _ => Raio.botao,
  };

  /// O principal desligado: falta escolher ou preencher.
  static ({Color? fundo, Color texto, Color? contorno}) coresApagado(
    CoresDondza tema,
  ) => (fundo: tema.apagado, texto: tema.textoApagado, contorno: null);

  /// As cores no [tema]. O vermelho de apagar é igual nos dois temas.
  ({Color? fundo, Color texto, Color? contorno}) cores(CoresDondza tema) =>
      switch (this) {
        principal => (
          fundo: tema.verdeCheio,
          texto: CorExtra.branco,
          contorno: null,
        ),
        claro || branco => (
          fundo: tema.botaoClaroFundo,
          texto: tema.botaoClaroTexto,
          contorno: null,
        ),
        contorno => (
          fundo: tema.cartao,
          texto: tema.texto,
          contorno: tema.contorno,
        ),
        suave => (fundo: tema.botaoSuave, texto: tema.texto, contorno: null),
        textoClaro => (fundo: null, texto: CorExtra.branco, contorno: null),
        texto => (fundo: null, texto: tema.verdeEscuro, contorno: null),
        perigo => (
          fundo: CorExtra.perigo,
          texto: CorExtra.branco,
          contorno: null,
        ),
        textoPerigo => (fundo: null, texto: tema.perigo, contorno: null),
        linha => (fundo: null, texto: tema.texto, contorno: tema.contorno),
      };
}
