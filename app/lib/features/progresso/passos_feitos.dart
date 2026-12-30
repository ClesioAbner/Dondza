import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../caminho/controlador_caminho.dart';

/// Os passos passados, somados em todas as disciplinas: andam com a
/// viagem do Progresso e são o «passos feitos» do Perfil. Repetir um passo
/// já passado não conta outra vez.
final passosFeitosProvider = Provider<int>(
  (ref) => ref
      .watch(caminhosProvider)
      .values
      .fold(0, (soma, caminho) => soma + caminho.total),
);
