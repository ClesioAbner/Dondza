import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'imagem.dart';

/// A cor do nome desenhado (um SVG por cor, em `assets/img/marca/`).
enum CorLogo {
  branco('nome-branco.svg'),
  verde('nome-verde.svg'),
  preto('nome-preto.svg');

  const CorLogo(this.ficheiro);

  final String ficheiro;
}

/// O logo da Dondza: o nome desenhado e, com [comIcone], o ícone da app à
/// esquerda. O nome é sempre o SVG, nunca texto.
///
/// [altura] é a do ícone; o nome tem 0,6 dela e fica a 0,26 do ícone. Sem
/// ícone, o nome tem a [altura] toda. Não cresce com a letra do telemóvel:
/// é um desenho.
class LogoDondza extends StatelessWidget {
  const LogoDondza({
    super.key,
    this.altura = 46,
    this.comIcone = true,
    this.cor = CorLogo.verde,
  });

  final double altura;
  final bool comIcone;
  final CorLogo cor;

  /// A caixa dos SVG do nome (`viewBox`), para a largura sair certa.
  static const _proporcaoNome = 3226.4 / 695;
  static const _nomeNoIcone = 0.6;
  static const _intervalo = 0.26;

  /// Os cantos do ícone adaptável do Android: cerca de 22 %.
  static const _cantos = 0.22;

  @override
  Widget build(BuildContext context) {
    final alturaNome = comIcone ? altura * _nomeNoIcone : altura;
    final nome = SvgPicture.asset(
      'assets/img/marca/${cor.ficheiro}',
      height: alturaNome,
      width: alturaNome * _proporcaoNome,
    );
    return Semantics(
      label: 'Dondza',
      image: true,
      child: ExcludeSemantics(
        child: comIcone
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(altura * _cantos),
                    child: Imagem(
                      'marca/icone_dondza.png',
                      largura: altura,
                      altura: altura,
                      reduzir: true,
                    ),
                  ),
                  SizedBox(width: altura * _intervalo),
                  nome,
                ],
              )
            : nome,
      ),
    );
  }
}
