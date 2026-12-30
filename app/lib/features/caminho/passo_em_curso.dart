import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/rotas.dart';
import 'controlador_caminho.dart';
import 'data/repositorio_marra.dart';

extension PassoEmCurso on WidgetRef {
  /// Para onde vai o passo em curso da [disciplina] («Continuar», o passo
  /// actual no caminho): a Marra, se ficou a meio nesse passo; senão o
  /// quadro (Percebe).
  String passoEmCurso(String disciplina) {
    final progresso = read(caminhoProvider(disciplina));
    final aMeio = read(marrasAMeioProvider)[disciplina];
    return Rotas.passoEmCurso(
      disciplina,
      progresso,
      aMeio: aMeio?.em(progresso.nivel, progresso.passo + 1) ?? false,
    );
  }
}
