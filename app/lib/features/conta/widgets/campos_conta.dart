import 'dart:async';

import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/rotas.dart';
import '../../../core/conta/regras_conta.dart';
import '../../../design/design.dart';
import 'simbolos_redes.dart';

/// As letras das páginas de conta (`autenticacao-dondza`).
abstract final class LetraConta {
  /// «E-mail», «Password»: por cima do campo, sempre à vista.
  static TextStyle rotulo(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.25,
    color: context.cores.texto,
  );

  /// O que se escreve dentro do campo.
  static TextStyle campo(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 18,
    fontWeight: FontWeight.w500,
    height: 1.25,
    color: context.cores.texto,
  );

  /// «Acontece, bro. Escreve o teu e-mail…».
  static TextStyle texto(BuildContext context) =>
      context.letra.corpo.copyWith(fontSize: 17, height: 1.45);

  /// «Esqueci a password», «Mudar», «Criar conta».
  static TextStyle ligacao(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 16,
    fontWeight: FontWeight.w800,
    height: 1.25,
    color: context.cores.conta.ligacao,
  );
}

/// O que se escreve num [CampoConta]: muda o teclado, o preenchimento do
/// telemóvel e o que se pode escrever.
enum TipoCampo {
  nome,
  email,

  /// A password de quem entra: vem escondida.
  password,

  /// A password de uma conta nova: vê-se enquanto se escreve; o olho
  /// esconde-a.
  passwordNova;

  bool get eSenha => this == password || this == passwordNova;
}

/// Um campo das páginas de conta: o nome por cima (e, à direita, uma
/// ligação como «Esqueci a password»), a caixa de 56 com cantos de 16 e,
/// por baixo, a [ajuda] (enquanto se escreve) ou o aviso de [erro].
///
/// O contorno é normal, verde enquanto se escreve e vermelho com erro; o
/// erro tem sempre o texto por baixo, nunca só a cor. O leitor de ecrã diz
/// o nome do campo e lê o erro quando aparece.
class CampoConta extends StatefulWidget {
  const CampoConta({
    super.key,
    required this.rotulo,
    required this.controller,
    required this.tipo,
    this.focusNode,
    this.erro,
    this.ligacaoErro,
    this.ajuda,
    this.ajudaErrada = false,
    this.depois,
    this.accao,
    this.accaoTeclado = TextInputAction.next,
    this.onEnviar,
    this.onChanged,
    this.onSair,
    this.autofocus = false,
    this.soLeitura = false,
  });

  final String rotulo;
  final TextEditingController controller;
  final TipoCampo tipo;
  final FocusNode? focusNode;

  /// O aviso vermelho por baixo (e o contorno vermelho).
  final String? erro;

  /// A ligação a seguir ao [erro] («Entrar nela»).
  final ({String texto, VoidCallback onTap})? ligacaoErro;

  /// O texto cinzento por baixo («Pelo menos 8 letras ou números.»).
  final String? ajuda;

  /// A [ajuda] fica vermelha: é ela que diz o que falta.
  final bool ajudaErrada;

  /// O que vem por baixo do campo, antes do erro («Querias dizer…?»).
  final Widget? depois;

  /// À direita do nome do campo («Esqueci a password», «Mudar»).
  final Widget? accao;

  final TextInputAction accaoTeclado;

  /// O botão do teclado ([accaoTeclado]).
  final VoidCallback? onEnviar;
  final ValueChanged<String>? onChanged;

  /// A pessoa saiu do campo: é aí que aparecem os erros.
  final VoidCallback? onSair;
  final bool autofocus;

  /// O e-mail que só se muda com «Mudar».
  final bool soLeitura;

  @override
  State<CampoConta> createState() => _EstadoCampoConta();
}

class _EstadoCampoConta extends State<CampoConta> {
  FocusNode? _proprio;
  FocusNode get _foco => widget.focusNode ?? (_proprio ??= FocusNode());
  late bool _escondida = widget.tipo == TipoCampo.password;
  var _tinhaFoco = false;

  @override
  void initState() {
    super.initState();
    _foco.addListener(_mudouFoco);
  }

  @override
  void didUpdateWidget(CampoConta antigo) {
    super.didUpdateWidget(antigo);
    if (antigo.focusNode != widget.focusNode) {
      (antigo.focusNode ?? _proprio)?.removeListener(_mudouFoco);
      _foco.addListener(_mudouFoco);
    }
  }

  @override
  void dispose() {
    _foco.removeListener(_mudouFoco);
    _proprio?.dispose();
    super.dispose();
  }

  void _mudouFoco() {
    if (_tinhaFoco && !_foco.hasFocus) widget.onSair?.call();
    _tinhaFoco = _foco.hasFocus;
    setState(() {});
  }

  static const _preencher = {
    TipoCampo.nome: AutofillHints.name,
    TipoCampo.email: AutofillHints.email,
    TipoCampo.password: AutofillHints.password,
    TipoCampo.passwordNova: AutofillHints.newPassword,
  };

  List<TextInputFormatter> get _filtros => switch (widget.tipo) {
    // Letras (com acentos), espaços, apóstrofo e hífen: «Zé-Maria», «N'Kosi».
    TipoCampo.nome => [
      FilteringTextInputFormatter.allow(
        RegExp(r"[\p{L}\p{M} '’-]", unicode: true),
      ),
      LengthLimitingTextInputFormatter(RegrasConta.maxNome),
    ],
    TipoCampo.email => [
      FilteringTextInputFormatter.deny(RegExp(r'\s')),
      LengthLimitingTextInputFormatter(254),
    ],
    _ => [LengthLimitingTextInputFormatter(128)],
  };

  @override
  Widget build(BuildContext context) {
    final conta = context.cores.conta;
    final erro = widget.erro;
    final comErro = erro != null;
    final activo = _foco.hasFocus && !widget.soLeitura;
    final contorno = comErro
        ? BorderSide(color: conta.erro, width: 2)
        : activo
        ? BorderSide(color: conta.activo, width: 2)
        : BorderSide(color: conta.contorno, width: 1.5);
    final senha = widget.tipo.eSenha;
    final accao = widget.accao;
    final ajuda = widget.ajuda;
    final depois = widget.depois;

    final caixa = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.soLeitura ? null : _foco.requestFocus,
      child: Container(
        height: Altura.botao,
        padding: EdgeInsets.only(
          left: 17.5 - contorno.width,
          right: senha ? 4 : 17.5 - contorno.width,
        ),
        decoration: BoxDecoration(
          color: conta.campo,
          borderRadius: BorderRadius.circular(Raio.campo),
          border: Border.fromBorderSide(contorno),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: widget.controller,
                focusNode: _foco,
                autofocus: widget.autofocus,
                readOnly: widget.soLeitura,
                obscureText: senha && _escondida,
                obscuringCharacter: '•',
                enableSuggestions: !senha && widget.tipo != TipoCampo.email,
                autocorrect: false,
                keyboardType: switch (widget.tipo) {
                  TipoCampo.email => TextInputType.emailAddress,
                  TipoCampo.nome => TextInputType.name,
                  _ => TextInputType.visiblePassword,
                },
                textCapitalization: widget.tipo == TipoCampo.nome
                    ? TextCapitalization.words
                    : TextCapitalization.none,
                textInputAction: widget.accaoTeclado,
                autofillHints: widget.soLeitura
                    ? null
                    : [_preencher[widget.tipo]!],
                inputFormatters: _filtros,
                onChanged: widget.onChanged,
                onSubmitted: (_) => widget.onEnviar?.call(),
                style: LetraConta.campo(context)
                    .copyWith(letterSpacing: senha && _escondida ? 2 : null),
                cursorColor: conta.activo,
                decoration: const InputDecoration.collapsed(hintText: null),
              ),
            ),
            if (senha)
              BotaoIcone(
                icone: _escondida
                    ? Icones.esconderPassword
                    : Icones.verPassword,
                rotulo: _escondida
                    ? 'Mostrar a password'
                    : 'Esconder a password',
                cor: context.cores.textoSecundario,
                onTap: () => setState(() => _escondida = !_escondida),
              ),
          ],
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: accao == null ? null : 24,
          child: Row(
            children: [
              Expanded(
                child: ExcludeSemantics(
                  child: Text(widget.rotulo, style: LetraConta.rotulo(context)),
                ),
              ),
              ?accao,
            ],
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          label: widget.rotulo,
          hint: comErro ? erro : null,
          textField: true,
          child: caixa,
        ),
        // A ajuda aparece enquanto se escreve no campo, ou vermelha quando
        // é ela que diz o que falta.
        if (ajuda != null && !comErro && (activo || widget.ajudaErrada))
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              ajuda,
              style: LetraConta.texto(context).copyWith(
                fontSize: 16,
                height: 1.3,
                color: widget.ajudaErrada ? conta.erro : null,
              ),
            ),
          ),
        ?depois,
        if (erro != null) AvisoConta(erro, ligacao: widget.ligacaoErro),
      ],
    );
  }
}

/// A ligação pequena ao lado do nome de um campo («Esqueci a password»,
/// «Mudar»), com 48 de altura para o dedo.
class LigacaoCampo extends StatelessWidget {
  const LigacaoCampo(this.texto, {super.key, required this.onTap});

  final String texto;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // Fica com a largura do texto e a altura da linha do rótulo; os 48 do
    // dedo saem para cima e para baixo.
    return OverflowBox(
      maxHeight: Altura.toque,
      fit: OverflowBoxFit.deferToChild,
      child: Tocavel(
        onTap: onTap,
        rotulo: texto,
        child: SizedBox(
          height: Altura.toque,
          child: Center(
            widthFactor: 1,
            child: Text(texto, style: LetraConta.ligacao(context)),
          ),
        ),
      ),
    );
  }
}

/// O aviso vermelho por baixo de um campo: o círculo com «!», o texto e,
/// se houver, uma ligação sublinhada («Entrar nela»). É lido pelo leitor de
/// ecrã quando aparece.
class AvisoConta extends StatelessWidget {
  const AvisoConta(this.texto, {super.key, this.ligacao});

  final String texto;
  final ({String texto, VoidCallback onTap})? ligacao;

  @override
  Widget build(BuildContext context) {
    final cor = context.cores.conta.erro;
    final estilo = context.letra.corpo.copyWith(
      fontSize: 16,
      height: 1.35,
      color: cor,
    );
    final ligacao = this.ligacao;
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icone(Icones.aviso, cor: cor, tamanho: 18),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ligacao == null
                  ? Text(texto, style: estilo)
                  : _ComLigacao(
                      texto: texto,
                      ligacao: ligacao,
                      estilo: estilo,
                      cor: cor,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// O texto do aviso e, na linha de baixo, a ligação. A linha da ligação
/// tem só a altura da letra, como no design; o toque tem 48 e sobe por
/// cima do texto do aviso (que não se toca), sem abrir espaço por baixo.
class _ComLigacao extends StatelessWidget {
  const _ComLigacao({
    required this.texto,
    required this.ligacao,
    required this.estilo,
    required this.cor,
  });

  final String texto;
  final ({String texto, VoidCallback onTap}) ligacao;
  final TextStyle estilo;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    final estiloLigacao = estilo.copyWith(
      fontWeight: FontWeight.w800,
      decoration: TextDecoration.underline,
      decorationColor: cor,
    );
    final ligacaoVisivel = Text(ligacao.texto, style: estiloLigacao);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(texto, style: estilo),
            // Guarda o lugar da ligação, que se desenha por cima.
            ExcludeSemantics(
              child: Visibility.maintain(visible: false, child: ligacaoVisivel),
            ),
          ],
        ),
        Positioned(
          left: 0,
          bottom: 0,
          height: Altura.toque,
          child: Tocavel(
            onTap: ligacao.onTap,
            rotulo: ligacao.texto,
            child: Align(
              alignment: Alignment.bottomLeft,
              widthFactor: 1,
              child: ligacaoVisivel,
            ),
          ),
        ),
      ],
    );
  }
}

/// O botão cheio das páginas de conta. Com [aEspera] mostra a roda e o
/// [textoEspera] («A entrar»), e não aceita toques.
class BotaoConta extends StatelessWidget {
  const BotaoConta(
    this.texto, {
    super.key,
    required this.onTap,
    this.aEspera = false,
    this.textoEspera,
  });

  final String texto;
  final VoidCallback? onTap;
  final bool aEspera;
  final String? textoEspera;

  @override
  Widget build(BuildContext context) {
    final fundo = context.cores.conta.botao;
    final estilo = context.letra.botao.copyWith(
      fontSize: 18,
      fontWeight: FontWeight.w800,
      color: CorExtra.branco,
    );
    return Tocavel(
      onTap: aEspera ? null : onTap,
      rotulo: aEspera ? (textoEspera ?? texto) : null,
      child: Builder(
        builder: (context) {
          final premido = Tocavel.premido(context);
          return Container(
            height: Altura.botao,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: premido
                  ? Color.lerp(
                      fundo,
                      const Color(0xFF000000),
                      Movimento.escurecerPremido,
                    )
                  : fundo,
              borderRadius: BorderRadius.circular(Raio.botao),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (aEspera) ...[
                  const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: CorExtra.branco,
                      backgroundColor: Color(0x4DFFFFFF),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Flexible(
                  child: Text(
                    aEspera ? (textoEspera ?? texto) : texto,
                    style: estilo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// A linha com «ou» (ou «ou com o e-mail») entre duas formas de entrar.
class DivisorConta extends StatelessWidget {
  const DivisorConta(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) {
    final linha = Expanded(
      child: Container(height: 1, color: context.cores.conta.divisor),
    );
    return Row(
      children: [
        linha,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            texto,
            style: context.letra.corpo.copyWith(fontSize: 16, height: 1.2),
          ),
        ),
        linha,
      ],
    );
  }
}

/// Os botões do Google e do Facebook, lado a lado. Enquanto uma rede
/// responde, o botão dela mostra a roda; com [desligados], os dois ficam
/// apagados e não aceitam toques.
class BotoesRedes extends StatelessWidget {
  const BotoesRedes({
    super.key,
    required this.onGoogle,
    required this.onFacebook,
    this.aEntrar,
    this.desligados = false,
  });

  final VoidCallback onGoogle;
  final VoidCallback onFacebook;

  /// 0: o Google; 1: o Facebook.
  final int? aEntrar;
  final bool desligados;

  @override
  Widget build(BuildContext context) {
    final livre = !desligados && aEntrar == null;
    return Row(
      children: [
        Expanded(
          child: BotaoRede(
            texto: 'Google',
            rotulo: 'Continuar com Google',
            simbolo: const SimboloGoogle(),
            aEntrar: aEntrar == 0,
            desligado: desligados,
            onTap: livre ? onGoogle : null,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: BotaoRede(
            texto: 'Facebook',
            rotulo: 'Continuar com Facebook',
            simbolo: const SimboloFacebook(),
            aEntrar: aEntrar == 1,
            desligado: desligados,
            onTap: livre ? onFacebook : null,
          ),
        ),
      ],
    );
  }
}

/// Um botão de rede com contorno: o símbolo e o [texto] («Google» ou
/// «Continuar com Google»). O leitor de ecrã diz sempre o [rotulo].
class BotaoRede extends StatelessWidget {
  const BotaoRede({
    super.key,
    required this.texto,
    required this.simbolo,
    required this.onTap,
    this.rotulo,
    this.aEntrar = false,
    this.desligado = false,
    this.destaque = false,
  });

  final String texto;
  final Widget simbolo;
  final VoidCallback? onTap;
  final String? rotulo;
  final bool aEntrar;
  final bool desligado;

  /// O contorno verde de «Continuar com Google» (Já usou este telemóvel):
  /// o símbolo fica à esquerda e o texto ao centro.
  final bool destaque;

  @override
  Widget build(BuildContext context) {
    final conta = context.cores.conta;
    final roda = SizedBox.square(
      dimension: 20,
      child: CircularProgressIndicator(strokeWidth: 2.5, color: conta.activo),
    );
    final letra = context.letra.botao.copyWith(
      fontSize: 18,
      fontWeight: FontWeight.w700,
      color: context.cores.texto,
    );
    final conteudo = destaque
        ? Stack(
            alignment: Alignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: aEntrar ? roda : simbolo,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  texto,
                  style: letra,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (aEntrar) roda else simbolo,
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  texto,
                  style: letra,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );
    return Opacity(
      opacity: desligado ? 0.5 : 1,
      child: Tocavel(
        onTap: onTap,
        rotulo: rotulo ?? texto,
        child: Container(
          height: Altura.botao,
          padding: EdgeInsets.symmetric(horizontal: destaque ? 20 : 12),
          decoration: BoxDecoration(
            color: conta.campo,
            borderRadius: BorderRadius.circular(Raio.botao),
            border: Border.all(
              color: destaque ? conta.activo : conta.contorno,
              width: destaque ? 2 : 1.5,
            ),
          ),
          child: ExcludeSemantics(child: conteudo),
        ),
      ),
    );
  }
}

/// O rodapé: «Já tens conta? Entrar», «Ainda não tens conta? Criar conta».
class RodapeConta extends StatelessWidget {
  const RodapeConta({
    super.key,
    required this.pergunta,
    required this.ligacao,
    required this.onTap,
  });

  final String pergunta;
  final String ligacao;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final estilo = context.letra.corpo.copyWith(fontSize: 17, height: 1.3);
    return Tocavel(
      onTap: onTap,
      rotulo: '$pergunta $ligacao',
      child: SizedBox(
        height: Altura.toque,
        child: Center(
          child: ExcludeSemantics(
            child: Text.rich(
              TextSpan(
                style: estilo,
                children: [
                  TextSpan(text: '$pergunta '),
                  TextSpan(
                    text: ligacao,
                    style: LetraConta.ligacao(context).copyWith(fontSize: 17),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// «Ao criar a conta aceitas os Termos / e a Política de privacidade.», em
/// duas linhas. Cada ligação tem 48 de altura para o dedo, por isso as
/// linhas sobrepõem-se; só as ligações recebem toques. Com a letra grande
/// do sistema, as linhas partem-se e ficam uma por baixo da outra.
class TermosConta extends StatelessWidget {
  const TermosConta({super.key});

  static const _entreLinhas = 20.0;

  @override
  Widget build(BuildContext context) {
    final estilo = context.letra.corpo.copyWith(fontSize: 15, height: 1.3);
    final primeira = _LinhaTermos(
      antes: 'Ao criar a conta aceitas os ',
      ligacao: 'Termos',
      rota: Rotas.termos,
      estilo: estilo,
    );
    final segunda = _LinhaTermos(
      antes: 'e a ',
      ligacao: 'Política de privacidade',
      depois: '.',
      rota: Rotas.politicaPrivacidade,
      estilo: estilo,
    );
    if (MediaQuery.textScalerOf(context).scale(1) > 1.2) {
      return Column(children: [primeira, segunda]);
    }
    return SizedBox(
      height: Altura.toque + _entreLinhas,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: _entreLinhas,
            height: Altura.toque,
            child: segunda,
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: Altura.toque,
            child: primeira,
          ),
        ],
      ),
    );
  }
}

class _LinhaTermos extends StatelessWidget {
  const _LinhaTermos({
    required this.antes,
    required this.ligacao,
    required this.rota,
    required this.estilo,
    this.depois = '',
  });

  final String antes;
  final String ligacao;
  final String depois;
  final String rota;
  final TextStyle estilo;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        IgnorePointer(child: Text(antes, style: estilo)),
        Tocavel(
          onTap: () => context.push(rota),
          rotulo: ligacao,
          child: SizedBox(
            height: Altura.toque,
            child: Center(
              widthFactor: 1,
              child: Text(
                ligacao,
                style: estilo.copyWith(
                  color: context.cores.textoSecundario,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ),
        if (depois.isNotEmpty)
          IgnorePointer(child: Text(depois, style: estilo)),
      ],
    );
  }
}

/// Os passos numerados num cartão («1 Abre o e-mail do Dondza.»).
class PassosConta extends StatelessWidget {
  const PassosConta(this.passos, {super.key});

  final List<String> passos;

  @override
  Widget build(BuildContext context) {
    final conta = context.cores.conta;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 17),
      decoration: BoxDecoration(
        color: conta.campo,
        borderRadius: BorderRadius.circular(Raio.cartao),
        border: Border.all(color: context.cores.contornoBloco, width: 1.5),
      ),
      child: Column(
        children: [
          for (final (i, passo) in passos.indexed) ...[
            if (i > 0) Container(height: 1, color: conta.divisor),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 15),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: conta.passoFundo,
                      shape: BoxShape.circle,
                    ),
                    child: ExcludeSemantics(
                      child: Text(
                        '${i + 1}',
                        style: TextStyle(
                          fontFamily: Letra.familia,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: conta.passoTexto,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      passo,
                      semanticsLabel: '${i + 1}. $passo',
                      style: TextStyle(
                        fontFamily: Letra.familia,
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                        height: 1.3,
                        color: context.cores.texto,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// «Querias dizer gmail.com?», por baixo do e-mail: um toque corrige.
class SugestaoEmail extends StatelessWidget {
  const SugestaoEmail(this.fim, {super.key, required this.onTap});

  final String fim;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Tocavel(
        onTap: onTap,
        rotulo: 'Querias dizer $fim? Corrigir',
        child: SizedBox(
          height: Altura.toque,
          child: Center(
            widthFactor: 1,
            child: ExcludeSemantics(
              child: Text.rich(
                TextSpan(
                  style: context.letra.corpo.copyWith(fontSize: 16),
                  children: [
                    const TextSpan(text: 'Querias dizer '),
                    TextSpan(text: fim, style: LetraConta.ligacao(context)),
                    const TextSpan(text: '?'),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// «Mandar outra vez»: depois de mandar, espera [espera] com «Mandar outra
/// vez em 0:42»; depois fica a ligação. O plano grátis do Firebase só manda
/// 150 e-mails de password por dia.
class ReenviarConta extends StatefulWidget {
  const ReenviarConta({
    super.key,
    required this.onMandar,
    this.comecarAEsperar = true,
  });

  /// Manda outra vez; se lançar, a espera não recomeça.
  final Future<void> Function() onMandar;

  /// Começa já a contar (acabou de mandar o primeiro).
  final bool comecarAEsperar;

  static const espera = Duration(seconds: 60);

  @override
  State<ReenviarConta> createState() => _EstadoReenviar();
}

class _EstadoReenviar extends State<ReenviarConta> {
  Timer? _timer;
  var _segundos = 0;

  @override
  void initState() {
    super.initState();
    if (widget.comecarAEsperar) _contar();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _contar() {
    _timer?.cancel();
    _segundos = ReenviarConta.espera.inSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _segundos--);
      if (_segundos <= 0) timer.cancel();
    });
  }

  Future<void> _mandar() async {
    try {
      await widget.onMandar();
    } on Object {
      return;
    }
    if (mounted) setState(_contar);
  }

  @override
  Widget build(BuildContext context) {
    if (_segundos > 0) {
      final tempo =
          '${_segundos ~/ 60}:${(_segundos % 60).toString().padLeft(2, '0')}';
      return SizedBox(
        height: Altura.toque,
        child: Center(
          child: Text(
            'Mandar outra vez em $tempo',
            style: context.letra.corpo.copyWith(fontSize: 17),
          ),
        ),
      );
    }
    return Center(
      child: Tocavel(
        onTap: _mandar,
        rotulo: 'Mandar outra vez',
        child: SizedBox(
          height: Altura.toque,
          child: Center(
            widthFactor: 1,
            child: Text(
              'Mandar outra vez',
              style: LetraConta.ligacao(context).copyWith(fontSize: 17),
            ),
          ),
        ),
      ),
    );
  }
}
