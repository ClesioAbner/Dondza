import 'package:flutter_riverpod/flutter_riverpod.dart';

/// O pedido da cópia dos dados («Os teus dados»): o servidor junta tudo
/// num ficheiro e manda-o por e-mail (ou avisa na app, sem e-mail).
abstract interface class RepositorioDados {
  /// Lança sem rede: o pedido não fica feito.
  Future<void> pedirCopia();
}

/// Até haver servidor, o pedido dá sempre certo.
class RepositorioDadosFalso implements RepositorioDados {
  const RepositorioDadosFalso();

  @override
  Future<void> pedirCopia() async {}
}

final repositorioDadosProvider = Provider<RepositorioDados>(
  (_) => const RepositorioDadosFalso(),
);
