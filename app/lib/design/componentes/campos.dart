import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../cores.dart';
import '../cores_tema.dart';
import '../letra.dart';
import '../medidas.dart';

/// Os campos de escrever do design novo.
///
/// - [CampoTexto]: rótulo de 17 e caixa branca de 56 com contorno de 1,5
///   (EditarPerfil); [CampoEscolha] tem o mesmo ar e abre uma lista.
/// - [CampoEmail]: o email, numa caixa de 60 com contorno verde (Email).
/// - [CampoNome]: o nome, na mesma caixa (Nome).
/// - [CampoCodigo]: as 6 casas do código enviado por email (Codigo).
///
/// Os três da conta não têm rótulo à vista: o título do painel diz o que
/// escrever, e o leitor de ecrã lê o rótulo.

/// O rótulo por cima de um campo: 17, peso 700; «(opcional)» sem negrito.
class _Rotulo extends StatelessWidget {
  const _Rotulo(this.texto, {this.opcional = false});

  final String texto;
  final bool opcional;

  static TextStyle _estilo(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 17,
    fontWeight: FontWeight.w700,
    height: Letra.alturaNormal,
    color: context.cores.texto,
  );

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Text.rich(
      TextSpan(
        text: texto,
        children: [
          if (opcional)
            TextSpan(
              text: ' (opcional)',
              style: TextStyle(
                fontWeight: FontWeight.w400,
                color: context.cores.textoSecundario,
              ),
            ),
        ],
      ),
      style: _estilo(context),
    ),
  );
}

/// A caixa branca dos campos: 56, cantos de 16, contorno de 1,5 (2 e verde
/// quando está a escrever) e o texto a 16 da borda.
class _Caixa extends StatelessWidget {
  const _Caixa({required this.activa, required this.child});

  final bool activa;
  final Widget child;

  /// O texto fica sempre no mesmo sítio: 1,5 de contorno + 16.
  static const _recuo = 17.5;

  @override
  Widget build(BuildContext context) {
    final contorno = activa
        ? BorderSide(color: context.cores.verde, width: 2)
        : BorderSide(color: context.cores.contorno, width: 1.5);
    return Container(
      height: Altura.botao,
      alignment: Alignment.centerLeft,
      padding: EdgeInsets.symmetric(horizontal: _recuo - contorno.width),
      decoration: BoxDecoration(
        color: context.cores.cartao,
        borderRadius: BorderRadius.circular(Raio.campo),
        border: Border.fromBorderSide(contorno),
      ),
      child: child,
    );
  }
}

/// O texto dentro da caixa: 18.
TextStyle _textoCampo(BuildContext context) => TextStyle(
  fontFamily: Letra.familia,
  fontSize: 18,
  fontWeight: FontWeight.w500,
  height: Letra.alturaNormal,
  color: context.cores.texto,
);

/// Campo de uma linha com rótulo por cima (EditarPerfil).
class CampoTexto extends StatefulWidget {
  const CampoTexto({
    super.key,
    required this.rotulo,
    required this.controller,
    this.teclado = TextInputType.text,
    this.maiusculas = TextCapitalization.sentences,
    this.onChanged,
    this.opcional = false,
    this.filtros,
  });

  final String rotulo;
  final TextEditingController controller;
  final TextInputType teclado;
  final TextCapitalization maiusculas;
  final ValueChanged<String>? onChanged;

  /// Mostra «(opcional)» a seguir ao rótulo.
  final bool opcional;

  /// O que se pode escrever (o nome: só letras, até 40).
  final List<TextInputFormatter>? filtros;

  @override
  State<CampoTexto> createState() => _EstadoCampoTexto();
}

class _EstadoCampoTexto extends State<CampoTexto> {
  final _foco = FocusNode();

  @override
  void initState() {
    super.initState();
    _foco.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _foco.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Rotulo(widget.rotulo, opcional: widget.opcional),
        const SizedBox(height: 8),
        // Toda a caixa abre o teclado, não só a linha do texto.
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _foco.requestFocus,
          child: _Caixa(
            activa: _foco.hasFocus,
            child: Semantics(
              label: widget.rotulo,
              child: TextField(
                controller: widget.controller,
                focusNode: _foco,
                keyboardType: widget.teclado,
                textCapitalization: widget.maiusculas,
                inputFormatters: widget.filtros,
                onChanged: widget.onChanged,
                style: _textoCampo(context),
                cursorColor: context.cores.verde,
                decoration: const InputDecoration.collapsed(hintText: null),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Um campo que abre uma lista (a classe no EditarPerfil): o mesmo rótulo e
/// a mesma caixa do [CampoTexto], com o valor escolhido ou a [dica].
class CampoEscolha extends StatelessWidget {
  const CampoEscolha({
    super.key,
    required this.rotulo,
    required this.valor,
    required this.onTap,
    this.dica = 'Escolher',
    this.opcional = false,
  });

  final String rotulo;

  /// O valor escolhido; `null` mostra a [dica].
  final String? valor;
  final VoidCallback onTap;
  final String dica;
  final bool opcional;

  @override
  Widget build(BuildContext context) {
    final valor = this.valor;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Rotulo(rotulo, opcional: opcional),
        const SizedBox(height: 8),
        Semantics(
          button: true,
          label: '$rotulo: ${valor ?? dica}',
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: _Caixa(
              activa: false,
              child: Text(
                valor ?? dica,
                style: valor == null
                    ? _textoCampo(context)
                          .copyWith(color: context.cores.textoApagado)
                    : _textoCampo(context),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// O email de quem entra: uma caixa de 60 com contorno verde, o teclado
/// de email e o preenchimento automático do Android.
class CampoEmail extends StatelessWidget {
  const CampoEmail({
    super.key,
    required this.controller,
    this.onChanged,
    this.onEnviar,
    this.autofocus = true,
    this.errado = false,
  });

  final TextEditingController controller;
  final ValueChanged<String>? onChanged;

  /// O «Enviar» do teclado.
  final VoidCallback? onEnviar;
  final bool autofocus;

  /// Contorno vermelho; o aviso por baixo diz o que falhou.
  final bool errado;

  static const rotulo = 'Email';

  @override
  Widget build(BuildContext context) {
    return _CaixaGrande(
      rotulo: rotulo,
      dica: 'nome@exemplo.com',
      controller: controller,
      onChanged: onChanged,
      onEnviar: onEnviar,
      autofocus: autofocus,
      errado: errado,
      teclado: TextInputType.emailAddress,
      accao: TextInputAction.send,
      preencher: AutofillHints.email,
      maiusculas: TextCapitalization.none,
      corrigir: false,
      filtros: [
        FilteringTextInputFormatter.deny(RegExp(r'\s')),
        LengthLimitingTextInputFormatter(254),
      ],
    );
  }
}

/// O nome de quem cria conta (Nome), na mesma caixa do [CampoEmail].
class CampoNome extends StatelessWidget {
  const CampoNome({
    super.key,
    required this.controller,
    this.onChanged,
    this.onEnviar,
    this.maximo = 40,
  });

  final TextEditingController controller;
  final ValueChanged<String>? onChanged;

  /// O «Concluído» do teclado.
  final VoidCallback? onEnviar;

  /// As letras que cabem.
  final int maximo;

  static const rotulo = 'Nome';

  @override
  Widget build(BuildContext context) {
    return _CaixaGrande(
      rotulo: rotulo,
      dica: 'O teu nome',
      controller: controller,
      onChanged: onChanged,
      onEnviar: onEnviar,
      autofocus: true,
      teclado: TextInputType.name,
      accao: TextInputAction.done,
      preencher: AutofillHints.name,
      maiusculas: TextCapitalization.words,
      corrigir: false,
      filtros: [
        // Letras (com acentos), espaços, apóstrofo e hífen: «Zé-Maria», «N'Kosi».
        FilteringTextInputFormatter.allow(
          RegExp(r"[\p{L}\p{M} '’-]", unicode: true),
        ),
        LengthLimitingTextInputFormatter(maximo),
      ],
    );
  }
}

/// A caixa de 60 com contorno verde do [CampoEmail] e do [CampoNome].
class _CaixaGrande extends StatelessWidget {
  const _CaixaGrande({
    required this.rotulo,
    required this.dica,
    required this.controller,
    required this.onChanged,
    required this.onEnviar,
    required this.autofocus,
    this.errado = false,
    required this.teclado,
    required this.accao,
    required this.preencher,
    required this.maiusculas,
    required this.corrigir,
    required this.filtros,
  });

  final String rotulo;
  final String dica;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onEnviar;
  final bool autofocus;
  final bool errado;
  final TextInputType teclado;
  final TextInputAction accao;
  final String preencher;
  final TextCapitalization maiusculas;
  final bool corrigir;
  final List<TextInputFormatter> filtros;

  @override
  Widget build(BuildContext context) {
    final onEnviar = this.onEnviar;
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: context.cores.cartao,
        borderRadius: BorderRadius.circular(Raio.botao),
        border: Border.all(
          color: errado ? Cor.perigo : context.cores.verde,
          width: 2,
        ),
      ),
      child: Semantics(
        label: rotulo,
        child: TextField(
          controller: controller,
          autofocus: autofocus,
          onChanged: onChanged,
          onSubmitted: onEnviar == null ? null : (_) => onEnviar(),
          keyboardType: teclado,
          textInputAction: accao,
          textCapitalization: maiusculas,
          autofillHints: [preencher],
          autocorrect: corrigir,
          enableSuggestions: corrigir,
          inputFormatters: filtros,
          style: context.letra.opcao.copyWith(fontWeight: FontWeight.w600),
          cursorColor: context.cores.verde,
          decoration: InputDecoration.collapsed(hintText: dica),
        ),
      ),
    );
  }
}

/// As 6 casas do código. Um campo invisível recebe os números; as
/// casas mostram-nos. A casa seguinte tem contorno verde de 2.
///
/// [sobreFoto] é a versão do Jogar («Ou escreve o código»): casas brancas
/// sem contorno e um traço laranja na casa seguinte.
class CampoCodigo extends StatefulWidget {
  const CampoCodigo({
    super.key,
    required this.controller,
    this.casas = 6,
    this.onCompleto,
    this.autofocus = true,
    this.sobreFoto = false,
    this.errado = false,
    this.rotulo,
    this.grupo,
  });

  final TextEditingController controller;
  final int casas;

  /// Casas por grupo, com mais espaço entre grupos («4829 1570»);
  /// `null`, todas seguidas.
  final int? grupo;
  final ValueChanged<String>? onCompleto;
  final bool autofocus;
  final bool sobreFoto;

  /// Código errado: as casas ficam com contorno vermelho (o aviso por
  /// baixo diz o que falhou).
  final bool errado;

  /// O que o leitor de ecrã diz; por omissão, «Código de 6 dígitos».
  final String? rotulo;

  @override
  State<CampoCodigo> createState() => _EstadoCampoCodigo();
}

class _EstadoCampoCodigo extends State<CampoCodigo> {
  final _foco = FocusNode();

  /// O último código visto, para avisar [CampoCodigo.onCompleto] uma vez.
  String _ultimo = '';

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_mudou);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_mudou);
    _foco.dispose();
    super.dispose();
  }

  void _mudou() {
    setState(() {});
    final codigo = widget.controller.text;
    if (codigo == _ultimo) return;
    _ultimo = codigo;
    if (codigo.length == widget.casas) widget.onCompleto?.call(codigo);
  }

  @override
  Widget build(BuildContext context) {
    final codigo = widget.controller.text;
    return Semantics(
      label: widget.rotulo ?? 'Código de ${widget.casas} dígitos',
      value: codigo.split('').join(' '),
      textField: true,
      child: GestureDetector(
        onTap: _foco.requestFocus,
        child: Stack(
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: 0,
                child: ExcludeSemantics(
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _foco,
                    autofocus: widget.autofocus,
                    keyboardType: TextInputType.number,
                    showCursor: false,
                    enableInteractiveSelection: false,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(widget.casas),
                    ],
                  ),
                ),
              ),
            ),
            Row(
              spacing: widget.sobreFoto ? 7 : 8,
              children: [
                for (var i = 0; i < widget.casas; i++) ...[
                  if (widget.grupo case final g? when i > 0 && i % g == 0)
                    const SizedBox(width: 4),
                  Expanded(
                    child: _Casa(
                      digito: i < codigo.length ? codigo[i] : null,
                      seguinte: i == codigo.length,
                      sobreFoto: widget.sobreFoto,
                      errado: widget.errado,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Uma casa de 60, cantos de 14, número 22/800. Sobre a foto, 46 de
/// altura e sem contorno.
class _Casa extends StatelessWidget {
  const _Casa({
    required this.digito,
    required this.seguinte,
    required this.sobreFoto,
    required this.errado,
  });

  final String? digito;
  final bool seguinte;
  final bool sobreFoto;
  final bool errado;

  @override
  Widget build(BuildContext context) {
    if (sobreFoto) {
      return Container(
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.cores.cartao,
          borderRadius: BorderRadius.circular(Raio.botaoPequeno),
        ),
        child: seguinte
            ? const SizedBox(
                width: 2,
                height: 22,
                child: ColoredBox(color: Cor.laranja),
              )
            : Text(
                digito ?? '',
                style: context.letra.destaque.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
      );
    }
    return Container(
      height: 60,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.cores.cartao,
        borderRadius: BorderRadius.circular(Raio.casaCodigo),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Raio.casaCodigo),
        border: Border.all(
          color: errado
              ? Cor.perigo
              : (seguinte ? context.cores.verde : context.cores.contorno),
          width: errado || seguinte ? 2 : 1.5,
        ),
      ),
      child: Text(
        digito ?? '',
        style: context.letra.destaque.copyWith(
          fontSize: 22,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
