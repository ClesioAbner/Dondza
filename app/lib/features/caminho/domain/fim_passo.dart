/// O que o resultado de uma Marra mostra (secção 14, `13-quiz-e-passos`).
/// Uma função pura: os testes passam por todos os casos sem ecrãs.
library;

import '../../../core/nivel_trilha.dart';
import 'passo.dart';

/// As 7 maneiras de acabar uma Marra.
enum TipoFim {
  /// 10 em 10, e o passo seguinte abriu (`5-passaste-tudo-certo`).
  tudoCerto,

  /// 7 a 9 certas, e o passo seguinte abriu (`5-passaste`).
  passaste,

  /// 0 a 6 certas: fica no passo (`6-ainda-nao`).
  aindaNao,

  /// Passou o 5.º passo e o nível seguinte está escrito
  /// (`7-passaste-de-nivel`).
  passasteNivel,

  /// Passou o 5.º passo do Difícil (`8-acabaste-a-disciplina`).
  acabasteDisciplina,

  /// Passou o 5.º passo, mas o nível seguinte ainda não está escrito
  /// (`9-acabaste-o-nivel-mas-nao-ha-mais`).
  acabasteNivelSemMais,

  /// Passou, mas o passo seguinte ainda não está escrito
  /// (`9-passaste-mas-nao-ha-mais`).
  passasteSemMais;

  /// O cabeçalho é laranja: um nível inteiro passado.
  bool get deNivel =>
      this == passasteNivel ||
      this == acabasteDisciplina ||
      this == acabasteNivelSemMais;

  /// Passou o passo (todos menos [aindaNao]).
  bool get passou => this != aindaNao;
}

/// Decide o [TipoFim] de uma Marra com [certas] em [total] no passo
/// [numero] (1–5) de [nivel].
TipoFim tipoDoFim({
  required int certas,
  required int total,
  required NivelTrilha nivel,
  required int numero,
  required RegrasPassos regras,
  required ConteudoDisciplina conteudo,
}) {
  if (!regras.passou(certas)) return TipoFim.aindaNao;
  if (numero >= regras.passosPorNivel) {
    final seguinte = nivel.seguinte;
    if (seguinte == null) return TipoFim.acabasteDisciplina;
    return conteudo.escrito(seguinte, regras)
        ? TipoFim.passasteNivel
        : TipoFim.acabasteNivelSemMais;
  }
  final proximo = conteudo.passo(nivel, numero + 1);
  if (proximo == null || !proximo.pronto(regras)) {
    return TipoFim.passasteSemMais;
  }
  return certas >= total ? TipoFim.tudoCerto : TipoFim.passaste;
}

/// De onde vêm as perguntas da próxima tentativa, para o «Ainda não»
/// («Voltam as 5 que falhaste e mais 5 novas»).
typedef ContaRepeticao = ({int falhadas, int novas, int certas});

/// Conta a próxima tentativa do passo, sem sortear: as mesmas regras de
/// [repetirMarra].
ContaRepeticao contarRepeticao(
  List<PerguntaPasso> perguntas,
  int quantas,
  TentativaPasso tentativa,
) {
  final vistas = tentativa.vistas.toSet();
  var falhadas = 0;
  var novas = 0;
  var certas = 0;
  for (final p in perguntas) {
    if (tentativa.falhadas.contains(p.id)) {
      falhadas++;
    } else if (vistas.contains(p.id)) {
      certas++;
    } else {
      novas++;
    }
  }
  final f = falhadas.clamp(0, quantas);
  final n = novas.clamp(0, quantas - f);
  final c = certas.clamp(0, quantas - f - n);
  return (falhadas: f, novas: n, certas: c);
}
