import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import '../domain/dicas.dart';

/// O botão «Dica» no topo das perguntas de um lugar: a lâmpada, o texto e
/// um ponto por cada dica de hoje (laranja as que faltam). Sem dicas fica
/// cinzento e diz «Amanhã há mais».
class BotaoDica extends StatelessWidget {
  const BotaoDica({
    super.key,
    required this.restantes,
    required this.ativo,
    required this.onTap,
  });

  /// As dicas que ainda há hoje (0 a 3).
  final int restantes;

  /// Pode pedir: ainda há dicas, ou a desta pergunta já foi pedida.
  final bool ativo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cor = ativo ? Cor.laranja : context.cores.vaga;
    final texto = ativo ? 'Dica' : 'Amanhã há mais';
    return Tocavel(
      onTap: ativo ? onTap : null,
      rotulo: ativo
          ? 'Dica, ${_faltam(restantes)} hoje'
          : 'Sem dicas, amanhã há mais',
      child: Container(
        height: Altura.toque,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: context.cores.cartao,
          borderRadius: BorderRadius.circular(Raio.cartao),
          boxShadow: Sombra.suave,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icone(Icones.lampada, cor: cor, tamanho: 22, cheio: ativo),
            const SizedBox(width: 8),
            Text(
              texto,
              style: context.letra.botao.copyWith(
                fontSize: 16,
                color: ativo
                    ? context.cores.texto
                    : context.cores.textoSecundario,
              ),
            ),
            if (ativo) ...[
              const SizedBox(width: 10),
              for (var i = 0; i < DicasDoDia.porDia; i++) ...[
                if (i > 0) const SizedBox(width: 4),
                _Ponto(cheio: i < restantes),
              ],
            ],
          ],
        ),
      ),
    );
  }

  static String _faltam(int n) => switch (n) {
    0 => 'sem mais',
    1 => 'falta 1',
    _ => 'faltam $n',
  };
}

class _Ponto extends StatelessWidget {
  const _Ponto({required this.cheio});

  final bool cheio;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: cheio ? Cor.laranja : context.cores.linha,
      ),
    );
  }
}
