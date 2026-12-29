import 'package:flutter_riverpod/flutter_riverpod.dart';

/// O aviso do JogarOk («Treino guardado: +20 XP»), depois de um treino.
/// A aba Jogar mostra-o ao voltar e apaga-o.
class ControladorAvisoJogar extends Notifier<String?> {
  @override
  String? build() => null;

  void mostrar(String texto) => state = texto;

  void limpar() => state = null;
}

final avisoJogarProvider = NotifierProvider<ControladorAvisoJogar, String?>(
  ControladorAvisoJogar.new,
);
