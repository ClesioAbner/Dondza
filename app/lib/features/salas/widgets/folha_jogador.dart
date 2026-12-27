import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../jogar/domain/jogador.dart';
import '../../jogar/widgets/linha_atividade.dart';

/// O que se escolheu na folha do Jogador.
enum AccaoJogador { reportar, bloquear }

/// Jogador: um colega da sala, com «Reportar nome ou comportamento» e
/// «Bloquear jogador». Devolve a escolha, ou `null` se fechou a folha.
Future<AccaoJogador?> abrirFolhaJogador(
  BuildContext context,
  Jogador jogador,
) => abrirFolha<AccaoJogador>(
  context,
  titulo: jogador.nome,
  conteudo: (context) {
    void escolher(AccaoJogador accao) => Navigator.of(context).pop(accao);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 4),
        const Text('Jogador desta sala', style: Letra.apoio),
        const SizedBox(height: 10),
        LinhaAtividade(
          icone: (
            traco: Icones.bandeira,
            cor: Cor.verde,
            fundo: Cor.superficie,
          ),
          titulo: 'Reportar nome ou comportamento',
          onTap: () => escolher(AccaoJogador.reportar),
        ),
        const SizedBox(height: 10),
        LinhaAtividade(
          icone: (
            traco: Icones.fechar,
            cor: CorExtra.perigo,
            fundo: CorExtra.perigoFundo,
          ),
          titulo: 'Bloquear jogador',
          detalhe: 'Não voltam a jogar juntos',
          onTap: () => escolher(AccaoJogador.bloquear),
        ),
        const SizedBox(height: 8),
      ],
    );
  },
);
