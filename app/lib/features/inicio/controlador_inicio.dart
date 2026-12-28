import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../disciplinas/controlador_cadernos.dart';
import '../progresso/controlador_registo.dart';
import '../progresso/domain/registo_estudo.dart';
import 'domain/resumo_inicio.dart';

/// O cartão e a pilha do Início, a partir do que o aluno jogou.
final resumoInicioProvider = FutureProvider<ResumoInicio>((ref) async {
  final ultima = ultimaDisciplina(ref.watch(registoProvider));
  final cadernos = await ref.watch(cadernosProvider.future);
  return ResumoInicio.de(cadernos, ultima: ultima);
});
