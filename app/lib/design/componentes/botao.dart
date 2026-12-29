import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../icones.dart';
import '../letra.dart';
import '../medidas.dart';
import 'tocavel.dart';

/// Botão do design novo. Todos têm cantos de 18 e ocupam a largura toda,
/// menos o [Botao.claro]. Desligado (`onTap: null`) fica a 45 %.
///
/// - [Botao.new]: verde, o principal. Com [relevo], a base verde-escura
///   dos ecrãs de registo (`box-shadow: 0 4px 0 #1F4632`).
/// - [Botao.claro]: branco e à medida do texto, dentro de um cartão verde.
/// - [Botao.branco]: branco a toda a largura, sobre foto (Capa) ou num
///   cartão verde («Jogar agora», com um [simbolo] e [relevo]).
/// - [Botao.suave]: verde muito claro com texto escuro («Cancelar» da
///   procura).
/// - [Botao.contorno]: branco com contorno, para Google e Facebook.
/// - [Botao.contornoClaro]: transparente com contorno branco, sobre foto.
/// - [Botao.texto]: só o texto verde-escuro, 48 de altura, o segundo botão
///   de um ecrã (Resultado: «Voltar ao início»).
/// - [Botao.perigo]: vermelho, para apagar a conta (ApagarConta).
/// - [Botao.textoPerigo]: só o texto vermelho a 14 (Definições: «Apagar
///   conta»).
/// - [Botao.linha]: sem fundo, contorno de 1,5, 48 de altura e cantos de 16
///   (Perfil: «Editar perfil»).
class Botao extends StatelessWidget {
  const Botao(
    this.texto, {
    super.key,
    required this.onTap,
    this.icone,
    this.relevo = false,
  }) : _estilo = _Estilo.principal,
       simbolo = null;

  const Botao.claro(this.texto, {super.key, required this.onTap, this.icone})
    : _estilo = _Estilo.claro,
      relevo = false,
      simbolo = null;

  const Botao.branco(
    this.texto, {
    super.key,
    required this.onTap,
    this.simbolo,
    this.relevo = false,
  }) : _estilo = _Estilo.branco,
       icone = null;

  const Botao.suave(this.texto, {super.key, required this.onTap})
    : _estilo = _Estilo.suave,
      icone = null,
      relevo = false,
      simbolo = null;

  const Botao.contorno(
    this.texto, {
    super.key,
    required this.onTap,
    this.simbolo,
  }) : _estilo = _Estilo.contorno,
       icone = null,
       relevo = false;

  const Botao.contornoClaro(this.texto, {super.key, required this.onTap})
    : _estilo = _Estilo.contornoClaro,
      icone = null,
      relevo = false,
      simbolo = null;

  const Botao.texto(this.texto, {super.key, required this.onTap})
    : _estilo = _Estilo.texto,
      icone = null,
      relevo = false,
      simbolo = null;

  const Botao.perigo(this.texto, {super.key, required this.onTap})
    : _estilo = _Estilo.perigo,
      icone = null,
      relevo = false,
      simbolo = null;

  const Botao.textoPerigo(this.texto, {super.key, required this.onTap})
    : _estilo = _Estilo.textoPerigo,
      icone = null,
      relevo = false,
      simbolo = null;

  const Botao.linha(this.texto, {super.key, required this.onTap})
    : _estilo = _Estilo.linha,
      icone = null,
      relevo = false,
      simbolo = null;

  final String texto;

  /// `null` desliga o botão.
  final VoidCallback? onTap;

  /// Ícone de [Icones] antes do texto.
  final String? icone;

  /// Um símbolo a cores antes do texto (o «G» do Google).
  final Widget? simbolo;

  /// A base verde-escura do botão principal.
  final bool relevo;

  final _Estilo _estilo;

  /// `opacity: 0.45` dos HTML.
  static const _opacidadeDesligado = 0.45;

  @override
  Widget build(BuildContext context) {
    final cores = _estilo.cores;
    final claro = _estilo == _Estilo.claro;
    final peso = _estilo.peso;
    final estilo = Letra.botao.copyWith(
      fontSize: _estilo.tamanhoLetra,
      fontWeight: peso,
      color: cores.texto,
    );

    final botao = Container(
      height: _estilo.altura,
      width: claro ? null : double.infinity,
      padding: claro ? const EdgeInsets.symmetric(horizontal: 22) : null,
      alignment: claro ? null : Alignment.center,
      decoration: BoxDecoration(
        color: cores.fundo,
        borderRadius: BorderRadius.circular(_estilo.raio),
        border: cores.contorno == null
            ? null
            : Border.all(
                color: cores.contorno!,
                width: _estilo.larguraContorno,
              ),
        boxShadow: relevo ? Sombra.relevo : null,
      ),
      child: _conteudo(estilo, cores.texto),
    );

    return Tocavel(
      onTap: onTap,
      child: Opacity(
        opacity: onTap == null ? _opacidadeDesligado : 1,
        child: botao,
      ),
    );
  }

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
  contornoClaro(52, FontWeight.w600),
  suave(Altura.botao, FontWeight.w800),
  texto(Altura.toque, FontWeight.w700),
  perigo(Altura.botao, FontWeight.w700),
  textoPerigo(Altura.toque, FontWeight.w700),
  linha(Altura.toque, FontWeight.w700);

  const _Estilo(this.altura, this.peso);

  final double altura;
  final FontWeight peso;

  /// `inset 0 0 0 1.5px` (contorno) e `inset 0 0 0 2px` (contorno claro).
  double get larguraContorno => this == contornoClaro ? 2 : 1.5;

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

  ({Color? fundo, Color texto, Color? contorno}) get cores => switch (this) {
    principal => (fundo: Cor.verde, texto: CorExtra.branco, contorno: null),
    claro ||
    branco => (fundo: CorExtra.branco, texto: Cor.verdeEscuro, contorno: null),
    contorno => (
      fundo: CorExtra.branco,
      texto: Cor.texto,
      contorno: CorExtra.contorno,
    ),
    suave => (fundo: CorExtra.botaoSuave, texto: Cor.texto, contorno: null),
    contornoClaro => (
      fundo: null,
      texto: CorExtra.branco,
      contorno: CorExtra.brancoContorno,
    ),
    texto => (fundo: null, texto: Cor.verdeEscuro, contorno: null),
    perigo => (fundo: CorExtra.perigo, texto: CorExtra.branco, contorno: null),
    textoPerigo => (fundo: null, texto: CorExtra.perigo, contorno: null),
    linha => (fundo: null, texto: Cor.texto, contorno: CorExtra.contorno),
  };
}
