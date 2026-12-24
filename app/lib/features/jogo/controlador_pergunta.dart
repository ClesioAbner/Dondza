import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'domain/pergunta_jogo.dart';

/// Escolher uma opção e verificar (regras do fluxo: escolher → Verificar →
/// mostra certa ou errada → Continuar). Depois de verificar já não se muda.
class ControladorPergunta extends Notifier<EstadoPergunta> {
  @override
  EstadoPergunta build() => EstadoPergunta.inicial;

  void escolher(int indice) {
    if (state.verificada) return;
    state = EstadoPergunta(escolhida: indice);
  }

  void verificar() {
    final escolhida = state.escolhida;
    if (escolhida == null || state.verificada) return;
    state = EstadoPergunta(escolhida: escolhida, verificada: true);
  }
}

/// Recomeça sempre que se sai do ecrã.
final controladorPerguntaProvider =
    NotifierProvider.autoDispose<ControladorPergunta, EstadoPergunta>(
      ControladorPergunta.new,
    );
