import '../../../core/nivel_trilha.dart';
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

  /// Já respondeu a perguntas desta disciplina, ou já avançou no Caminho.
  bool get comecado =>
      usos > 0 || caminho.passo > 0 || caminho.nivel != NivelTrilha.iniciante;

  /// A lição em curso no nível, de 1 a 5 (o exame e o fim contam como 5).
  int get licao => (caminho.passo + 1).clamp(1, RegrasCaminho.licoesPorNivel);

  /// As lições do nível já feitas (os traços cheios do cartão).
  int get feitas => caminho.passo.clamp(0, RegrasCaminho.licoesPorNivel);

  /// «3 de 5».
  String get textoLicao => '$licao de ${RegrasCaminho.licoesPorNivel}';

  /// «Iniciante, 3 de 5», ou «Por começar».
  String get textoNivel =>
      comecado ? '${caminho.nivel.label}, $textoLicao' : 'Por começar';
}
