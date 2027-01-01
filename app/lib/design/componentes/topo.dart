import 'package:flutter/widgets.dart';

import '../cores_tema.dart';
import '../icones.dart';
import '../medidas.dart';
import 'esqueleto.dart';
import 'tocavel.dart';

/// Topo dos ecrãs sem abas: 52 de altura, a seta «Voltar» de 48 (10 dp
/// para fora da margem, como o `margin-left: -10px` dos HTML) e o título
/// opcional ao centro.
///
/// Com [grande] (Disciplinas, o caminho), o título fica à esquerda, logo a
/// seguir à seta, em 24/800, numa linha de 60.
class Topo extends StatelessWidget {
  const Topo({
    super.key,
    required this.onVoltar,
    this.titulo,
    this.icone = Icones.voltar,
    this.rotulo = 'Voltar',
    this.direita,
    this.grande = false,
    this.corIcone,
  });

  final VoidCallback onVoltar;

  /// A cor da seta ou do ×: branca sobre um cabeçalho verde.
  final Color? corIcone;
  final String? titulo;

  /// A seta por omissão; o × nos ecrãs que se fecham.
  final String icone;

  /// O `aria-label` do botão.
  final String rotulo;

  /// Um botão à direita (ex.: «Saltar»).
  final Widget? direita;

  /// O título grande à esquerda.
  final bool grande;

  /// O que o botão sai da margem para a esquerda.
  static const recuo = 10.0;

  /// Onde começa o título grande: logo depois da seta.
  static const _inicioTituloGrande = Altura.toque - recuo - 2;

  @override
  Widget build(BuildContext context) {
    final titulo = this.titulo;
    return SizedBox(
      height: grande ? Altura.topoGrande : Altura.topo,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (titulo != null && grande)
            Positioned(
              left: _inicioTituloGrande,
              right: direita == null ? 0 : Altura.toque,
              child: Semantics(
                header: true,
                child: Text(
                  titulo,
                  style: context.letra.titulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            )
          else if (titulo != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Altura.toque),
              child: Semantics(
                header: true,
                child: Text(
                  titulo,
                  style: context.letra.botao,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          Positioned(
            left: -recuo,
            child: BotaoIcone(
              icone: icone,
              rotulo: rotulo,
              onTap: onVoltar,
              cor: corIcone,
            ),
          ),
          if (direita case final direita?) Positioned(right: 0, child: direita),
        ],
      ),
    );
  }
}

/// Botão só com ícone, de 48 × 48 (alvo de toque mínimo).
class BotaoIcone extends StatelessWidget {
  const BotaoIcone({
    super.key,
    required this.icone,
    required this.rotulo,
    required this.onTap,
    this.cor,
  });

  final String icone;

  /// O `aria-label` dos HTML: é o que o leitor de ecrã diz.
  final String rotulo;
  final VoidCallback onTap;
  final Color? cor;

  @override
  Widget build(BuildContext context) {
    final cor = this.cor ?? context.cores.texto;
    return Tocavel(
      onTap: onTap,
      rotulo: rotulo,
      child: SizedBox.square(
        dimension: Altura.toque,
        child: Center(child: Icone(icone, cor: cor)),
      ),
    );
  }
}

/// O título de uma aba («Estudar», «Progresso»): 26, peso 800, numa linha
/// de 48.
class TituloAba extends StatelessWidget {
  const TituloAba(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: Altura.toque,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Semantics(
          header: true,
          child: Text(texto, style: context.letra.tituloAba),
        ),
      ),
    );
  }
}

/// O topo dos ecrãs de conta (Editar perfil, Privacidade e termos): a
/// seta e, logo a seguir, o título em 28/800.
class TopoTitulo extends StatelessWidget {
  const TopoTitulo(this.titulo, {super.key, required this.onVoltar});

  final String titulo;
  final VoidCallback onVoltar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Margem.ecra - Topo.recuo,
        8,
        Margem.ecra,
        4,
      ),
      child: Row(
        children: [
          BotaoIcone(icone: Icones.voltar, rotulo: 'Voltar', onTap: onVoltar),
          const SizedBox(width: 6),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                titulo,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.letra.tituloAba.copyWith(fontSize: 28),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// O [Topo] de um ecrã cujo título ainda não chegou: a seta, que já volta,
/// e o título em cinzento.
class EsqueletoTopo extends StatelessWidget {
  const EsqueletoTopo({
    super.key,
    required this.onVoltar,
    this.grande = false,
    this.icone = Icones.voltar,
    this.rotulo = 'Voltar',
  });

  final VoidCallback onVoltar;
  final bool grande;
  final String icone;
  final String rotulo;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: grande ? Altura.topoGrande : Altura.topo,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (grande)
            const Positioned(
              left: Topo._inicioTituloGrande,
              child: Esqueleto.linha(largura: 150, altura: 24),
            )
          else
            const Esqueleto.linha(largura: 120, altura: 14),
          Positioned(
            left: -Topo.recuo,
            child: BotaoIcone(icone: icone, rotulo: rotulo, onTap: onVoltar),
          ),
        ],
      ),
    );
  }
}
