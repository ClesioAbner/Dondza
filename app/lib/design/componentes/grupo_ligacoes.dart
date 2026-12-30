import 'package:flutter/widgets.dart';

import '../cores_tema.dart';
import '../icones.dart';
import '../medidas.dart';
import 'tocavel.dart';

/// Uma ligação de um [GrupoLigacoes]: o ícone, o título, a frase de baixo
/// e para onde vai.
class Ligacao {
  const Ligacao({
    required this.icone,
    required this.titulo,
    required this.detalhe,
    required this.onTap,
  });

  /// Um traço de [Icones].
  final String icone;
  final String titulo;
  final String detalhe;
  final VoidCallback onTap;
}

/// Um cartão branco com ligações umas sobre as outras (Liga, Relatório do
/// dia e Definições no Perfil). Cada linha tem o ícone verde, o título, a
/// frase cinzenta e a seta; entre elas, um traço que começa no texto.
class GrupoLigacoes extends StatelessWidget {
  const GrupoLigacoes(this.ligacoes, {super.key});

  final List<Ligacao> ligacoes;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.cores.cartao,
        borderRadius: BorderRadius.circular(Raio.cartaoFoto),
        boxShadow: Sombra.suave,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Raio.cartaoFoto),
        child: Column(
          children: [
            for (final (i, ligacao) in ligacoes.indexed) ...[
              if (i > 0)
                Container(
                  height: 1,
                  margin: const EdgeInsets.only(
                    left: _LinhaLigacao.inicioTexto,
                  ),
                  color: context.cores.linha,
                ),
              _LinhaLigacao(ligacao),
            ],
          ],
        ),
      ),
    );
  }
}

class _LinhaLigacao extends StatelessWidget {
  const _LinhaLigacao(this.ligacao);

  final Ligacao ligacao;

  /// Onde começa o texto (e o traço entre linhas).
  static const inicioTexto = 54.0;

  static const _alturaMinima = 62.0;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: ligacao.onTap,
      rotulo: '${ligacao.titulo}, ${ligacao.detalhe}',
      child: Container(
        constraints: const BoxConstraints(minHeight: _alturaMinima),
        padding: const EdgeInsets.fromLTRB(16, 10, 18, 10),
        child: Row(
          children: [
            SizedBox(
              width: inicioTexto - 16,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Icone(
                  ligacao.icone,
                  cor: context.cores.verde,
                  tamanho: 24,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ligacao.titulo,
                    style: context.letra.botao.copyWith(fontSize: 17),
                  ),
                  Text(
                    ligacao.detalhe,
                    style: context.letra.apoio.copyWith(fontSize: 15),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icone(
              Icones.seguinte,
              cor: context.cores.textoSecundario,
              tamanho: 20,
            ),
          ],
        ),
      ),
    );
  }
}
