/// O Dondo, a mascote: um pangolim de barro verde com capulana laranja.
///
/// Regras (HANDOFF, secção 8): uma pose por ecrã, que reage ao que a pessoa
/// fez; nunca por cima de botões, respostas ou texto; imagem decorativa
/// (sem semântica).
library;

import 'package:flutter/widgets.dart';

import 'imagens.dart';

/// As 8 poses do Dondo.
enum PoseDondo {
  /// Login, trilha sem perfil.
  ola,

  /// Ao fazer a pergunta da lição.
  pensa,

  /// Resposta certa, dicas, criar perfil.
  boa,

  /// Resposta errada (encoraja, nunca castiga).
  ups,

  /// Lição completa, perfil criado, nível novo.
  festa,

  /// Vitória na batalha, pódio.
  trofeu,

  /// Estudo (a preparar o documento).
  le,

  /// Sem vidas.
  sono;

  String get asset => Imagens.mascot(name);
}

/// Imagem do Dondo numa pose, num quadrado de [size] dp.
class Dondo extends StatelessWidget {
  const Dondo(this.pose, {super.key, required this.size});

  final PoseDondo pose;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Image.asset(
        pose.asset,
        width: size,
        height: size,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}
