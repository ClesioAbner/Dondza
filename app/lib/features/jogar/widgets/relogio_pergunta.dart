import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';

/// O relógio de cada pergunta dos jogos com tempo (Duelo, salas): conta os
/// segundos, pára quando se responde e, a zero, manda a resposta vazia
/// (conta como errada). Sem rede, tenta outra vez daqui a pouco.
mixin RelogioPergunta<T extends StatefulWidget> on State<T> {
  static const _esperaSemRede = Duration(seconds: 3);

  Timer? _relogio;

  /// A pergunta a que o relógio está a contar.
  String? _pergunta;

  /// Os segundos que faltam na pergunta em jogo.
  int restantes = 0;

  @override
  void dispose() {
    _relogio?.cancel();
    super.dispose();
  }

  /// Chamar em cada `build`: uma [pergunta] nova recomeça os [segundos];
  /// [parado] (respondida ou acabada) pára o relógio.
  void acertarRelogio({
    required String pergunta,
    required bool parado,
    required int segundos,
    required Future<void> Function() esgotar,
  }) {
    if (parado) {
      pararRelogio();
      return;
    }
    if (_pergunta == pergunta) return;
    _pergunta = pergunta;
    restantes = segundos;
    _relogio?.cancel();
    _relogio = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => restantes--);
      if (restantes <= 0) {
        _relogio?.cancel();
        unawaited(_esgotar(esgotar));
      }
    });
  }

  void pararRelogio() => _relogio?.cancel();

  Future<void> _esgotar(Future<void> Function() esgotar) async {
    try {
      await esgotar();
    } on Object {
      if (!mounted) return;
      avisarFalha(context, 'Sem ligação. A tentar outra vez.');
      _relogio = Timer(_esperaSemRede, () => _esgotar(esgotar));
    }
  }
}
