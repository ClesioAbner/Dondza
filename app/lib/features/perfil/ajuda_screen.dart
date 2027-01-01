import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/apoio.dart';
import '../../core/partilha.dart';
import '../../core/versao_app.dart';
import '../../design/design.dart';

/// Ajuda (`8-ajuda`), no Perfil: as perguntas de quem começa, uma aberta
/// de cada vez, e «Escreve-nos», que abre o e-mail com a versão da app e o
/// modelo do telemóvel já escritos.
class EcraAjuda extends ConsumerStatefulWidget {
  const EcraAjuda({super.key});

  /// As perguntas e as respostas.
  static const perguntas = [
    (
      'Como passo para o passo seguinte?',
      'Com 7 certas em 10. Se não chegares lá, repetes com as que falhaste '
          'e mais algumas novas.',
    ),
    (
      'Porque é que uma disciplina está fechada?',
      'Os níveis abrem por ordem: passas os passos de um nível e abre o '
          'seguinte. Se diz «em breve», ainda estamos a escrever as perguntas.',
    ),
    (
      'Posso marrar sem internet?',
      'Sim. Os passos guardados no telemóvel funcionam sem rede, e os '
          'resultados seguem sozinhos quando a rede voltar.',
    ),
    (
      'Uma pergunta está errada. E agora?',
      'Diz-nos em Definições, «Reportar um problema», com a disciplina e a '
          'pergunta. Nas perguntas dos teus documentos, toca em «Reportar».',
    ),
    (
      'Mudei de telemóvel. Perdi tudo?',
      'Não. Entra com a mesma conta, Google, Facebook ou e-mail, e o teu '
          'progresso volta.',
    ),
  ];

  @override
  ConsumerState<EcraAjuda> createState() => _EstadoAjuda();
}

class _EstadoAjuda extends ConsumerState<EcraAjuda> {
  var _aberta = 0;

  @override
  Widget build(BuildContext context) {
    return EcraPasso(
      titulo: 'Ajuda',
      onVoltar: () => context.voltarOuIr(Rotas.perfil),
      filhos: [
        const SizedBox(height: 8),
        const _Cabeca(),
        const SizedBox(height: 16),
        GrupoLinhas(
          linhas: [
            for (final (i, (pergunta, resposta)) in EcraAjuda.perguntas.indexed)
              _Pergunta(
                pergunta: pergunta,
                resposta: resposta,
                aberta: i == _aberta,
                onTap: () => setState(() => _aberta = i == _aberta ? -1 : i),
              ),
          ],
        ),
        const SizedBox(height: 24),
        GrupoLinhas(
          titulo: 'Não encontraste?',
          linhas: [
            LinhaGrupo(
              icone: Icones.email,
              titulo: 'Escreve-nos',
              subtitulo: 'Respondemos em até ${Apoio.diasResposta} dias',
              onTap: _escrever,
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Future<void> _escrever() async {
    final versao = await ref.read(versaoAppProvider.future);
    final modelo = await ref.read(modeloTelemovelProvider.future);
    try {
      await ref
          .read(partilhaProvider)
          .escreverEmail(
            para: Apoio.email,
            assunto: Apoio.assuntoAjuda,
            texto:
                '\n\n---\nVersão da app: ${versao ?? '?'}\n'
                'Telemóvel: ${modelo ?? '?'}',
          );
    } on Object {
      if (mounted) avisarFalha(context, 'Não foi possível abrir o e-mail.');
    }
  }
}

/// «Em que te posso ajudar?», com o Dondo a acenar.
class _Cabeca extends StatelessWidget {
  const _Cabeca();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 136,
      decoration: BoxDecoration(
        color: context.cores.mentaForte,
        borderRadius: BorderRadius.circular(28),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 22),
              child: Semantics(
                header: true,
                child: Text(
                  'Em que te posso ajudar?',
                  style: context.letra.titulo.copyWith(fontSize: 26),
                ),
              ),
            ),
          ),
          const Imagem(
            'dondo3d/dondo3d_ola.png',
            largura: 130,
            altura: 136,
            reduzir: true,
            ajuste: BoxFit.cover,
            alinhamento: Alignment.topCenter,
          ),
        ],
      ),
    );
  }
}

/// Uma pergunta: tocar abre a resposta e fecha a que estava aberta.
class _Pergunta extends StatelessWidget {
  const _Pergunta({
    required this.pergunta,
    required this.resposta,
    required this.aberta,
    required this.onTap,
  });

  final String pergunta;
  final String resposta;
  final bool aberta;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;
    return Semantics(
      expanded: aberta,
      child: Tocavel(
        onTap: onTap,
        rotulo: pergunta,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(pergunta, style: context.letra.tituloCartao),
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: aberta ? 0.5 : 0,
                    duration: context.semMovimento
                        ? Duration.zero
                        : Movimento.interruptor,
                    child: Transform.rotate(
                      angle: 1.5708,
                      child: Icone(
                        Icones.seguinte,
                        cor: cores.textoSecundario,
                        tamanho: 20,
                      ),
                    ),
                  ),
                ],
              ),
              AnimatedSize(
                duration: context.semMovimento
                    ? Duration.zero
                    : Movimento.interruptor,
                alignment: Alignment.topCenter,
                child: aberta
                    ? Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          resposta,
                          style: context.letra.corpo.copyWith(fontSize: 17),
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
