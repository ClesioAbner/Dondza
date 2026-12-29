import '../../caminho/domain/caminho.dart';
import 'disciplina.dart';

/// Um caderno da pilha (Início e Disciplinas): a disciplina, até onde o
/// aluno chegou no Caminho dela e quanto a usou.
class Caderno {
  const Caderno({
    required this.disciplina,
    this.caminho = const ProgressoCaminho(),
    this.usos = 0,
  });

  final Disciplina disciplina;
  final ProgressoCaminho caminho;

  /// Respostas dadas nesta disciplina, nos dias guardados no registo.
  final int usos;

  String get id => disciplina.id;
  String get nome => disciplina.nome;

  /// Já respondeu a perguntas desta disciplina, ou já passou um passo.
  bool get comecado => usos > 0 || caminho.comecado;

  /// O passo em curso no nível, de 1 a 5 (o fim conta como 5).
  int get licao => (caminho.passo + 1).clamp(1, RegrasCaminho.passosPorNivel);

  /// Os passos do nível já passados (os traços cheios do cartão).
  int get feitas => caminho.passo.clamp(0, RegrasCaminho.passosPorNivel);

  /// «3 de 5».
  String get textoLicao => '$licao de ${RegrasCaminho.passosPorNivel}';

  /// «Iniciante, 3 de 5», ou «Por começar».
  String get textoNivel =>
      comecado ? '${caminho.nivel.texto}, $textoLicao' : 'Por começar';
}
