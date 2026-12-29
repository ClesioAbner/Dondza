import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/repositorio_estudo.dart';
import 'domain/documento.dart';
import 'domain/estudo.dart';

/// Uma sessão de estudo a ser criada (A criar), do documento [lido] com o
/// [pedido] da Nova sessão.
sealed class Criacao {
  const Criacao(this.lido, this.pedido);

  final DocumentoLido lido;
  final PedidoPerguntas pedido;
}

/// A IA está a ler o documento. [progresso] só vem se o servidor o der.
final class ACriar extends Criacao {
  const ACriar(super.lido, super.pedido, {this.progresso});

  final ProgressoCriacao? progresso;
}

/// As perguntas estão prontas: o documento já aparece em Estudar.
final class Pronta extends Criacao {
  const Pronta(super.lido, super.pedido, this.documento);

  final DocumentoEstudo documento;
}

/// Não se conseguiu: sem rede, falha da IA, ou [SemPerguntas].
final class Falhou extends Criacao {
  const Falhou(super.lido, super.pedido, this.erro);

  final Object erro;
}

/// A criação de uma sessão. Vive fora do ecrã A criar: sair dele não
/// cancela, e a sessão aparece em Estudar quando estiver pronta. Só
/// «Cancelar» cancela; se as perguntas chegam depois, apagam-se. Começar
/// outra não cancela a primeira.
///
/// Não repete sozinho («Tentar outra vez»), para não gastar a IA.
class ControladorCriacao extends Notifier<Criacao?> {
  /// Cada criação tem a sua vez. O ecrã mostra só a última; uma anterior
  /// que acabe depois ainda fica em Estudar (ninguém a cancelou).
  var _vez = 0;

  /// As vezes canceladas: o que chegar delas apaga-se.
  final _canceladas = <int>{};

  @override
  Criacao? build() => null;

  /// Começa a criar. Os erros ficam em [Falhou]; nunca lança.
  Future<void> criar(DocumentoLido lido, PedidoPerguntas pedido) async {
    final vez = ++_vez;
    bool eAUltima() => ref.mounted && _vez == vez && !_canceladas.contains(vez);

    state = ACriar(lido, pedido);
    final repositorio = ref.read(repositorioEstudoProvider);
    final DocumentoEstudo documento;
    try {
      documento = await repositorio.criar(
        lido,
        pedido,
        aoAvancar: (progresso) {
          if (eAUltima()) state = ACriar(lido, pedido, progresso: progresso);
        },
      );
    } on Object catch (erro) {
      if (eAUltima()) state = Falhou(lido, pedido, erro);
      _canceladas.remove(vez);
      return;
    }
    if (_canceladas.remove(vez) || !ref.mounted) {
      // Cancelada enquanto a IA trabalhava (ou a conta foi apagada): o
      // documento não fica.
      await repositorio.apagar(documento.id);
      return;
    }
    // Pronta: aparece em Estudar, seja a última ou não.
    ref.invalidate(documentosProvider);
    if (eAUltima()) state = Pronta(lido, pedido, documento);
  }

  /// «Tentar outra vez» depois de [Falhou].
  Future<void> tentarOutraVez() async {
    if (state case Falhou(:final lido, :final pedido)) {
      await criar(lido, pedido);
    }
  }

  /// «Cancelar»: esquece a criação que o ecrã mostra.
  void cancelar() {
    if (state is ACriar) _canceladas.add(_vez);
    state = null;
  }
}

final controladorCriacaoProvider =
    NotifierProvider<ControladorCriacao, Criacao?>(ControladorCriacao.new);
