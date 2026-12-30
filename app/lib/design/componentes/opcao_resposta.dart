import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../cores_tema.dart';
import '../icones.dart';
import '../medidas.dart';
import 'tocavel.dart';

/// Os estados de uma opção de resposta.
enum EstadoOpcao {
  /// Ainda por escolher (o único estado que os HTML desenham).
  normal,

  /// Escolhida, antes de «Verificar».
  escolhida,

  /// Depois de «Verificar»: a resposta certa.
  certa,

  /// Depois de «Verificar»: a escolhida, se estava errada.
  errada,
}

/// Opção de resposta: 62 de altura, cantos de 18, borda de 2 com 4 em
/// baixo.
///
/// Os HTML só desenham a opção por escolher. Os outros estados usam só as
/// cores dos tokens e, depois de verificar, dizem «Certa» ou «Errada» em
/// texto, para o estado nunca depender só da cor.
class OpcaoResposta extends StatelessWidget {
  const OpcaoResposta({
    super.key,
    required this.texto,
    required this.onTap,
    this.estado = EstadoOpcao.normal,
  }) : _tamanho = _Tamanho.normal,
       centrada = false;

  /// A opção dos jogos das disciplinas (Q_xxx, Geo…): 56 de altura e
  /// letra de 16.
  const OpcaoResposta.compacta({
    super.key,
    required this.texto,
    required this.onTap,
    this.estado = EstadoOpcao.normal,
    this.centrada = false,
  }) : _tamanho = _Tamanho.compacta;

  /// A opção do estudo com documentos (QuizDoc): 60 de altura e letra de 17.
  const OpcaoResposta.estudo({
    super.key,
    required this.texto,
    required this.onTap,
    this.estado = EstadoOpcao.normal,
  }) : _tamanho = _Tamanho.estudo,
       centrada = false;

  final String texto;
  final EstadoOpcao estado;

  /// `null` depois de verificar: a opção deixa de se poder tocar.
  final VoidCallback? onTap;

  /// O texto ao centro (as grelhas de 2 × 2 do Duelo de bandeiras).
  final bool centrada;

  final _Tamanho _tamanho;

  @override
  Widget build(BuildContext context) {
    final (:borda, :fundo) = _cores(context);
    return Tocavel(
      onTap: onTap,
      escolhido: estado != EstadoOpcao.normal,
      rotulo: _rotulo,
      child: Container(
        constraints: BoxConstraints(minHeight: _tamanho.altura),
        padding: EdgeInsets.symmetric(
          horizontal: _tamanho == _Tamanho.compacta ? 18 : 20,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: fundo,
          borderRadius: BorderRadius.circular(Raio.opcao),
          border: Border(
            top: BorderSide(color: borda, width: 2),
            left: BorderSide(color: borda, width: 2),
            right: BorderSide(color: borda, width: 2),
            bottom: BorderSide(color: borda, width: 4),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                texto,
                textAlign: centrada ? TextAlign.center : null,
                style: switch (_tamanho) {
                  _Tamanho.normal => context.letra.opcao,
                  _Tamanho.estudo => context.letra.opcao.copyWith(fontSize: 17),
                  _Tamanho.compacta => context.letra.opcao.copyWith(
                    fontSize: 16,
                    height: 1.25,
                  ),
                },
              ),
            ),
            ?_marca(context),
          ],
        ),
      ),
    );
  }

  ({Color borda, Color fundo}) _cores(BuildContext context) => switch (estado) {
    EstadoOpcao.normal => (
      borda: context.cores.linha,
      fundo: context.cores.cartao,
    ),
    EstadoOpcao.escolhida => (
      borda: context.cores.verde,
      fundo: context.cores.superficie,
    ),
    EstadoOpcao.certa => (
      borda: context.cores.verde,
      fundo: context.cores.superficie,
    ),
    EstadoOpcao.errada => (borda: Cor.laranja, fundo: context.cores.cartao),
  };

  String get _rotulo => switch (estado) {
    EstadoOpcao.certa => '$texto, resposta certa',
    EstadoOpcao.errada => '$texto, resposta errada',
    _ => texto,
  };

  /// O `<span style="font-size:13px">` da direita, vazio nos HTML.
  Widget? _marca(BuildContext context) => switch (estado) {
    EstadoOpcao.certa => _Marca(
      icone: Icones.certo,
      texto: 'Certa',
      corIcone: context.cores.verde,
      corTexto: context.cores.verde,
    ),
    EstadoOpcao.errada => _Marca(
      icone: Icones.fechar,
      texto: 'Errada',
      corIcone: Cor.laranja,
      corTexto: context.cores.laranjaTexto,
    ),
    _ => null,
  };
}

class _Marca extends StatelessWidget {
  const _Marca({
    required this.icone,
    required this.texto,
    required this.corIcone,
    required this.corTexto,
  });

  final String icone;
  final String texto;
  final Color corIcone;
  final Color corTexto;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icone(icone, cor: corIcone, tamanho: 18),
        const SizedBox(width: 4),
        Text(texto, style: context.letra.contador.copyWith(color: corTexto)),
      ],
    );
  }
}

/// Os tamanhos da opção: a Pergunta, o estudo e os jogos das disciplinas.
enum _Tamanho {
  normal(Altura.opcao),
  estudo(60),
  compacta(Altura.botao);

  const _Tamanho(this.altura);

  final double altura;
}
