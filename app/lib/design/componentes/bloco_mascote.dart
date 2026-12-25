import 'package:flutter/widgets.dart';

import '../movimento.dart';
import 'cartao_numero.dart';
import 'ecra_passo.dart';
import 'imagem.dart';

/// A mascote ao centro com o título grande e o texto por baixo: os ecrãs
/// de fim e de aviso (Resultado, Subiu, SemPermissao, ProgVazio).
class BlocoMascote extends StatelessWidget {
  const BlocoMascote({
    super.key,
    required this.imagem,
    required this.tamanho,
    required this.titulo,
    required this.texto,
    this.surgir = false,
    this.espaco = 16,
  });

  /// O ficheiro em `assets/img/` (`masc_boa.png`).
  final String imagem;

  /// 220 nos fins de lição, 170–180 nos avisos.
  final double tamanho;
  final String titulo;
  final String texto;

  /// O `.pop` dos fins: a mascote cresce com um ressalto.
  final bool surgir;

  /// Entre a mascote e o título: 20 nos fins, 16 nos avisos.
  final double espaco;

  @override
  Widget build(BuildContext context) {
    final mascote = Center(
      child: Imagem(imagem, largura: tamanho, altura: tamanho),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (surgir) mascote.surgir(context) else mascote,
        SizedBox(height: espaco),
        TituloEcra(titulo, centrado: true),
        const SizedBox(height: 10),
        SubtituloEcra(texto, centrado: true),
      ],
    );
  }
}

/// Os números de um fim lado a lado, a entrar um a um (Resultado: «4/5
/// certas», «+40 XP», «1:52 tempo»).
class LinhaNumeros extends StatelessWidget {
  const LinhaNumeros(this.numeros, {super.key});

  final List<({String valor, String rotulo})> numeros;

  /// O `--d` do primeiro cartão e o que cada um espera a mais.
  static const _atraso = 200;
  static const _atrasoCada = 80;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final (i, numero) in numeros.indexed) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child:
                CartaoNumero.resultado(
                  valor: numero.valor,
                  rotulo: numero.rotulo,
                ).entrar(
                  context,
                  atraso: Duration(milliseconds: _atraso + _atrasoCada * i),
                ),
          ),
        ],
      ],
    );
  }
}
