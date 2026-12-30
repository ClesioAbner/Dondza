import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/denuncia.dart';

/// Para onde vão as denúncias de perguntas. Até haver servidor, ficam no
/// [RepositorioDenunciasFalso].
abstract interface class RepositorioDenuncias {
  Future<void> enviar(Denuncia denuncia);
}

/// Guarda as denúncias em memória, como se as mandasse ao painel.
class RepositorioDenunciasFalso implements RepositorioDenuncias {
  /// As denúncias enviadas, pela ordem.
  final enviadas = <Denuncia>[];

  @override
  Future<void> enviar(Denuncia denuncia) async {
    enviadas.add(denuncia);
    debugPrint(
      'Denúncia: ${denuncia.idPergunta} (${denuncia.motivo.name}, '
      '${denuncia.origem.name})',
    );
  }
}

final repositorioDenunciasProvider = Provider<RepositorioDenuncias>(
  (_) => RepositorioDenunciasFalso(),
);
