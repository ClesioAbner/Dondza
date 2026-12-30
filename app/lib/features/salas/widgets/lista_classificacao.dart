import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../jogar/domain/jogador.dart';
import '../../jogar/widgets/avatar_jogador.dart';
import '../domain/jogo_grupo.dart';

/// A classificação da sala (`10-classificacao-da-sala`): o lugar (o 1.º a
/// laranja), o avatar, o nome e as certas. Quem empata fica com o mesmo
/// número. A tua linha tem fundo menta e diz «Tu». Tocar noutra pessoa
/// abre as opções dela.
class ListaClassificacao extends StatelessWidget {
  const ListaClassificacao({
    super.key,
    required this.classificacao,
    required this.onPessoa,
  });

  final List<Classificado> classificacao;
  final ValueChanged<Jogador> onPessoa;

  /// Onde começa o separador: depois do lugar e do avatar.
  static const _inicioSeparador = 94.0;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.cores.cartao,
        borderRadius: BorderRadius.circular(Raio.lista),
        border: Border.all(color: context.cores.contornoBloco),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Raio.lista - 1),
        child: Column(
          children: [
            for (final (i, c) in classificacao.indexed) ...[
              if (i > 0)
                Padding(
                  padding: const EdgeInsets.only(left: _inicioSeparador),
                  child: SizedBox(
                    height: 1,
                    width: double.infinity,
                    child: ColoredBox(color: context.cores.separador),
                  ),
                ),
              _Linha(
                classificado: c,
                onTap: c.jogador.souEu ? null : () => onPessoa(c.jogador),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Linha extends StatelessWidget {
  const _Linha({required this.classificado, required this.onTap});

  final Classificado classificado;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (:jogador, :pontos, :lugar) = classificado;
    final nome = jogador.souEu ? 'Tu' : jogador.nome;
    final certas = pontos == 1 ? '1 certa' : '$pontos certas';
    return Tocavel(
      onTap: onTap,
      rotulo: '$lugar.º, $nome, $certas',
      child: Container(
        constraints: const BoxConstraints(minHeight: Altura.linha),
        color: jogador.souEu ? context.cores.menta : null,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            SizedBox(
              width: 24,
              child: Text(
                '$lugar',
                style: context.letra.titulo.copyWith(
                  fontSize: 20,
                  color: lugar == 1
                      ? Cor.laranja
                      : context.cores.textoSecundario,
                ),
              ),
            ),
            const SizedBox(width: 14),
            AvatarJogador(jogador, tamanho: 40),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                nome,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.letra.botao.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: context.cores.texto,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              certas,
              style: context.letra.corpo.copyWith(
                fontSize: 15,
                color: context.cores.textoSecundario,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
