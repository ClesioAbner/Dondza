import '../../disciplinas/domain/caderno.dart';

/// O que o Início mostra: o caderno em curso (o cartão verde) e os três
/// seguintes (a pilha).
class ResumoInicio {
  const ResumoInicio({required this.atual, required this.seguintes});

  /// Em curso fica a última disciplina jogada; numa conta nova, Matemática.
  /// A pilha leva as três mais usadas a seguir, sem repetir, e completa-se
  /// pela ordem do catálogo.
  factory ResumoInicio.de(List<Caderno> cadernos, {String? ultima}) {
    Caderno? comId(String? id) =>
        cadernos.where((caderno) => caderno.id == id).firstOrNull;
    final atual = comId(ultima) ?? comId(primeira) ?? cadernos.first;
    final resto = [
      for (final (i, caderno) in cadernos.indexed)
        if (caderno != atual) (i, caderno),
    ];
    // Mais usadas primeiro; com o mesmo uso, a ordem do catálogo.
    resto.sort(
      (a, b) => b.$2.usos != a.$2.usos
          ? b.$2.usos.compareTo(a.$2.usos)
          : a.$1.compareTo(b.$1),
    );
    return ResumoInicio(
      atual: atual,
      seguintes: [for (final (_, caderno) in resto.take(_naPilha)) caderno],
    );
  }

  /// A disciplina do cartão numa conta nova.
  static const primeira = 'mat';

  static const _naPilha = 3;

  final Caderno atual;
  final List<Caderno> seguintes;
}
