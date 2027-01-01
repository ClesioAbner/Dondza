import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../jogar/domain/jogador.dart';
import '../domain/turma.dart';

/// As turmas, no servidor. Procurar não junta ninguém: só [entrar] junta.
abstract interface class RepositorioTurmas {
  /// `GET /turmas/por-codigo/{codigo}`. Lança [TurmaNaoEncontrada],
  /// [TurmaCheia] ou [MuitasTentativas].
  Future<Turma> porCodigo(String codigo);

  /// Entra na turma do [codigo]. Lança como [porCodigo].
  Future<void> entrar(String codigo);
}

/// Sem backend: duas turmas de exemplo, uma cheia e a da própria pessoa.
/// Ao fim de [tentativas] códigos errados, pede para esperar.
class RepositorioTurmasFalso implements RepositorioTurmas {
  RepositorioTurmasFalso({
    Map<String, Turma>? turmas,
    Set<String>? cheias,
    this.tentativas = 5,
  }) : turmas = turmas ?? exemplo,
       cheias = cheias ?? {'11112222'};

  final Map<String, Turma> turmas;
  final Set<String> cheias;
  final int tentativas;

  var _erradas = 0;

  /// Os códigos em que se entrou.
  final entradas = <String>[];

  static const _caras = [
    Jogador(id: 'al', nome: 'Alda', iniciais: 'AL', foto: 's_aluno'),
    Jogador(id: 'ju', nome: 'Júlia', iniciais: 'JU', foto: 's_livro'),
    Jogador(id: 'ay', nome: 'Ayrton', iniciais: 'AY', foto: 's_splash'),
  ];

  static final exemplo = {
    '48291570': const Turma(
      codigo: '48291570',
      nome: '12.ª B',
      pessoas: 28,
      criador: 'Ayrton',
      caras: _caras,
    ),
    '00482915': const Turma(
      codigo: '00482915',
      nome: '10.ª A',
      pessoas: 1,
      criador: 'Nelson',
      caras: [Jogador(id: 'ne', nome: 'Nelson', iniciais: 'NE')],
    ),
    '10101010': const Turma(
      codigo: '10101010',
      nome: '10.ª B',
      pessoas: 31,
      criador: 'Célia',
      caras: _caras,
      souMembro: true,
    ),
  };

  Future<Turma> _procurar(String codigo) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (_erradas >= tentativas) throw const MuitasTentativas();
    if (cheias.contains(codigo)) throw const TurmaCheia();
    final turma = turmas[codigo];
    if (turma == null) {
      _erradas++;
      throw const TurmaNaoEncontrada();
    }
    return turma;
  }

  @override
  Future<Turma> porCodigo(String codigo) => _procurar(codigo);

  @override
  Future<void> entrar(String codigo) async {
    await _procurar(codigo);
    entradas.add(codigo);
  }
}

final repositorioTurmasProvider = Provider<RepositorioTurmas>(
  (_) => RepositorioTurmasFalso(),
);
