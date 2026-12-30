/// Os textos e os botões de cada resultado (secção 14). Sem widgets: os
/// testes lêem-nos para os 7 casos.
library;

import 'caminho.dart';

/// O que os botões do resultado fazem.
enum AccaoFim {
  /// «Ir para o passo 4»: o caminho, com o Dondo a andar.
  passoSeguinte,

  /// «Voltar ao Início».
  inicio,

  /// «Rever as 2 que falhei».
  rever,

  /// «Tentar outra vez»: a Marra do mesmo passo.
  tentarOutraVez,

  /// «Ver o quadro primeiro»: o Percebe do passo.
  verQuadro,

  /// «Começar o Médio»: o quadro do 1.º passo do nível seguinte.
  comecarNivel,

  /// «Escolher outra disciplina».
  outraDisciplina,

  /// «Repetir Matemática»: o caminho da disciplina.
  repetirDisciplina,
}

/// Os textos de um resultado.
class TextosFim {
  const TextosFim({
    required this.subtitulo,
    required this.titulo,
    required this.principal,
    required this.segunda,
    this.corpo,
    this.fraseNivel,
    this.cabecalho,
    this.texto,
  });

  /// «Matemática, passo 3» (ou «Matemática» num nível).
  final String subtitulo;

  /// «Passaste!».
  final String titulo;

  /// Debaixo do título: «8 certas em 10».
  final String? corpo;

  /// No fundo do cabeçalho laranja: «9 certas em 10 no último passo do
  /// Iniciante.».
  final String? fraseNivel;

  /// Debaixo do cabeçalho: «O passo 4 já está aberto».
  final String? cabecalho;

  /// «Podes ir já, ou rever primeiro o que falhaste.».
  final String? texto;

  final ({String texto, AccaoFim accao}) principal;
  final ({String texto, AccaoFim accao}) segunda;
}

/// Os textos do [fim], com [paraPassar] certas para passar.
TextosFim textosDoFim(FimLicao fim, {required int paraPassar}) {
  final nome = fim.nomeDisciplina;
  final resultado = fim.resultado;
  final n = resultado.numero;
  final certas = resultado.certas;
  final total = resultado.total;
  final falhadas = resultado.falhadas;
  final doPasso = '$nome, passo $n';
  final contagem = '$certas certas em $total';
  final rever = (
    texto: falhadas == 1
        ? 'Rever a que falhei'
        : 'Rever as $falhadas que falhei',
    accao: AccaoFim.rever,
  );
  const inicio = (texto: 'Voltar ao Início', accao: AccaoFim.inicio);
  const outra = (
    texto: 'Escolher outra disciplina',
    accao: AccaoFim.outraDisciplina,
  );
  final seguinte = (
    texto: 'Ir para o passo ${n + 1}',
    accao: AccaoFim.passoSeguinte,
  );
  final noUltimo = '$contagem no último passo do ${fim.nivel.texto}.';

  return switch (fim.tipo) {
    TipoFim.tudoCerto => TextosFim(
      subtitulo: doPasso,
      titulo: 'Todas certas!',
      corpo: '$total em $total.\nManingue nice!',
      cabecalho: 'O passo ${n + 1} já está aberto',
      texto: 'Não falhaste nenhuma.',
      principal: seguinte,
      segunda: inicio,
    ),
    TipoFim.passaste => TextosFim(
      subtitulo: doPasso,
      titulo: 'Passaste!',
      corpo: contagem,
      cabecalho: 'O passo ${n + 1} já está aberto',
      texto: 'Podes ir já, ou rever primeiro o que falhaste.',
      principal: seguinte,
      segunda: rever,
    ),
    TipoFim.aindaNao => TextosFim(
      subtitulo: doPasso,
      titulo: 'Ainda não.',
      corpo: '$contagem.\n${_faltaram(paraPassar - certas)}',
      cabecalho: 'Ficas no passo $n',
      texto: _voltam(fim.repeticao),
      principal: (texto: 'Tentar outra vez', accao: AccaoFim.tentarOutraVez),
      segunda: (texto: 'Ver o quadro primeiro', accao: AccaoFim.verQuadro),
    ),
    TipoFim.passasteNivel => TextosFim(
      subtitulo: nome,
      titulo: 'Passaste para o ${fim.nivel.seguinte?.texto}!',
      fraseNivel: noUltimo,
      principal: (
        texto: 'Começar o ${fim.nivel.seguinte?.texto}',
        accao: AccaoFim.comecarNivel,
      ),
      segunda: inicio,
    ),
    TipoFim.acabasteDisciplina => TextosFim(
      subtitulo: nome,
      titulo: 'Acabaste tudo!',
      fraseNivel:
          '${RegrasCaminho.passosPorNivel * 3} passos, do Iniciante '
          'ao Difícil.',
      principal: outra,
      segunda: (texto: 'Repetir $nome', accao: AccaoFim.repetirDisciplina),
    ),
    TipoFim.acabasteNivelSemMais => TextosFim(
      subtitulo: nome,
      titulo: 'Acabaste o ${fim.nivel.texto}!',
      fraseNivel: noUltimo,
      principal: outra,
      segunda: inicio,
    ),
    TipoFim.passasteSemMais => TextosFim(
      subtitulo: doPasso,
      titulo: 'Passaste!',
      corpo: certas >= total ? '$total em $total.\nManingue nice!' : contagem,
      cabecalho: 'O passo ${n + 1} chega em breve',
      texto:
          'Já fizeste tudo o que há em $nome. Escolhe outra disciplina '
          'para continuares a marrar.',
      principal: outra,
      segunda: falhadas == 0 ? inicio : rever,
    ),
  };
}

/// «Faltaram-te 2.» / «Faltou-te 1.».
String _faltaram(int quantas) =>
    quantas == 1 ? 'Faltou-te 1.' : 'Faltaram-te $quantas.';

/// «Voltam as 5 que falhaste e mais 5 novas.», com os números verdadeiros.
String _voltam(ContaRepeticao conta) {
  final f = conta.falhadas;
  final falhadas = f == 1
      ? 'Volta a que falhaste'
      : 'Voltam as $f que falhaste';
  final resto = [
    if (conta.novas > 0)
      conta.novas == 1 ? 'mais 1 nova' : 'mais ${conta.novas} novas',
    if (conta.certas > 0)
      conta.certas == 1
          ? 'a que acertaste'
          : 'as ${conta.certas} que acertaste',
  ];
  if (f == 0) return 'Vêm perguntas novas do mesmo passo.';
  return switch (resto) {
    [] => '$falhadas.',
    [final um] => '$falhadas e $um.',
    [final um, final outro] => '$falhadas, $um e $outro.',
    _ => '$falhadas.',
  };
}
