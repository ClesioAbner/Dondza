import 'package:flutter/widgets.dart';

import '../cores.dart';
import '../icones.dart';
import '../letra.dart';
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
  }) : _compacta = false;

  /// A opção dos jogos das disciplinas (Q_xxx, Geo…): 56 de altura e
  /// letra de 16.
  const OpcaoResposta.compacta({
    super.key,
    required this.texto,
    required this.onTap,
    this.estado = EstadoOpcao.normal,
  }) : _compacta = true;

  final String texto;
  final EstadoOpcao estado;

  /// `null` depois de verificar: a opção deixa de se poder tocar.
  final VoidCallback? onTap;

  final bool _compacta;

  @override
  Widget build(BuildContext context) {
    final (:borda, :fundo) = _cores;
    return Tocavel(
      onTap: onTap,
      escolhido: estado != EstadoOpcao.normal,
      rotulo: _rotulo,
      child: Container(
        constraints: BoxConstraints(
          minHeight: _compacta ? Altura.botao : Altura.opcao,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: _compacta ? 18 : 20,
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
                style: _compacta
                    ? Letra.opcao.copyWith(fontSize: 16, height: 1.25)
                    : Letra.opcao,
              ),
            ),
            ?_marca,
          ],
        ),
      ),
    );
  }

  ({Color borda, Color fundo}) get _cores => switch (estado) {
    EstadoOpcao.normal => (borda: Cor.linha, fundo: CorExtra.branco),
    EstadoOpcao.escolhida => (borda: Cor.verde, fundo: Cor.superficie),
    EstadoOpcao.certa => (borda: Cor.verde, fundo: Cor.superficie),
    EstadoOpcao.errada => (borda: Cor.laranja, fundo: CorExtra.branco),
  };

  String get _rotulo => switch (estado) {
    EstadoOpcao.certa => '$texto, resposta certa',
    EstadoOpcao.errada => '$texto, resposta errada',
    _ => texto,
  };

  /// O `<span style="font-size:13px">` da direita, vazio nos HTML.
  Widget? get _marca => switch (estado) {
    EstadoOpcao.certa => const _Marca(
      icone: Icones.certo,
      texto: 'Certa',
      corIcone: Cor.verde,
      corTexto: Cor.verde,
    ),
    EstadoOpcao.errada => const _Marca(
      icone: Icones.fechar,
      texto: 'Errada',
      corIcone: Cor.laranja,
      corTexto: CorExtra.laranjaTexto,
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
        Text(texto, style: Letra.contador.copyWith(color: corTexto)),
      ],
    );
  }
}
