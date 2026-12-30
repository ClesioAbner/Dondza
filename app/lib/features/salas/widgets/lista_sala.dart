import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../jogar/domain/jogador.dart';
import '../../jogar/widgets/avatar_jogador.dart';
import '../domain/sala.dart';

/// «Na sala» (`6-sala-de-…`): uma [ListaDondza] com linhas de 60, por
/// ordem de chegada. Quem criou a sala diz «Criou a sala»; a tua linha diz
/// «Tu». Quem entra aparece em 200 ms. A última linha diz quantas pessoas
/// faltam e desaparece com a sala cheia. Tocar num colega abre as opções
/// dele.
class ListaSala extends StatelessWidget {
  const ListaSala({
    super.key,
    required this.sala,
    required this.nome,
    required this.onPessoa,
  });

  final Sala sala;

  /// O nome a mostrar (tu, com o teu primeiro nome).
  final String Function(Jogador) nome;
  final ValueChanged<Jogador> onPessoa;

  static const _avatar = 40.0;

  @override
  Widget build(BuildContext context) {
    final faltam = sala.faltam;
    return ListaDondza(
      tamanhoIcone: _avatar,
      linhas: [
        for (final jogador in sala.jogadores)
          LinhaLista(
            chave: jogador.id,
            titulo: nome(jogador),
            icone: AvatarJogador(jogador, tamanho: _avatar),
            direita: jogador.id == sala.anfitriao.id
                ? 'Criou a sala'
                : jogador.souEu
                ? 'Tu'
                : null,
            seta: false,
            onTap: jogador.souEu ? null : () => onPessoa(jogador),
          ),
        if (faltam > 0)
          LinhaLista(
            chave: 'faltam',
            titulo: faltam == 1 ? 'Falta 1 pessoa' : 'Faltam $faltam pessoas',
            icone: const _LugarVazio(_avatar),
            cor: context.cores.textoSecundario,
            onTap: null,
          ),
      ],
    );
  }
}

/// O círculo tracejado de um lugar por ocupar.
class _LugarVazio extends StatelessWidget {
  const _LugarVazio(this.tamanho);

  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(tamanho),
      painter: _Tracejado(cores: context.cores),
    );
  }
}

class _Tracejado extends CustomPainter {
  const _Tracejado({required this.cores});

  /// As cores do tema (claro ou escuro).
  final CoresDondza cores;

  static const _tracos = 12;

  @override
  void paint(Canvas canvas, Size size) {
    final pincel = Paint()
      ..color = cores.contorno
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final rect = Offset.zero & size;
    const passo = 2 * 3.141592653589793 / _tracos;
    for (var i = 0; i < _tracos; i++) {
      canvas.drawArc(rect.deflate(1), i * passo, passo * 0.55, false, pincel);
    }
  }

  @override
  bool shouldRepaint(_Tracejado antigo) => antigo.cores != cores;
}
