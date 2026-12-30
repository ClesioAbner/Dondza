import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../domain/jogador.dart';
import 'avatar_jogador.dart';

/// O que se pode fazer a uma pessoa (`6-jogar/5-opcoes-da-pessoa`).
enum AccaoPessoa { desafiar, tirar, bloquear, denunciar }

/// As opções de uma pessoa: tocar nela na classificação ou no resultado,
/// ou carregar demoradamente num amigo. «Desafiar» e «Tirar dos amigos»
/// só aparecem entre [amigos]; «Bloquear» e «Denunciar nome ou
/// fotografia» valem para toda a gente. Devolve a escolha, ou `null` se
/// fechou a folha.
Future<AccaoPessoa?> abrirFolhaPessoa(
  BuildContext context,
  Jogador pessoa, {
  required bool amigos,
}) => abrirFolha<AccaoPessoa>(
  context,
  pega: false,
  conteudo: (context) {
    void escolher(AccaoPessoa accao) => Navigator.of(context).pop(accao);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            AvatarJogador(pessoa, tamanho: 56),
            const SizedBox(width: 16),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  pessoa.nome,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.letra.titulo.copyWith(
                    fontSize: 28,
                    letterSpacing: -0.6,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        ListaDondza(
          linhas: [
            if (amigos) ...[
              LinhaLista(
                titulo: 'Desafiar',
                cor: context.cores.verde,
                seta: false,
                onTap: () => escolher(AccaoPessoa.desafiar),
              ),
              LinhaLista(
                titulo: 'Tirar dos amigos',
                seta: false,
                onTap: () => escolher(AccaoPessoa.tirar),
              ),
            ],
            LinhaLista(
              titulo: 'Bloquear',
              seta: false,
              onTap: () => escolher(AccaoPessoa.bloquear),
            ),
            LinhaLista(
              titulo: 'Denunciar nome ou fotografia',
              cor: Cor.perigo,
              seta: false,
              onTap: () => escolher(AccaoPessoa.denunciar),
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  },
);
