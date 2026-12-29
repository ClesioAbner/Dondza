import 'package:flutter/foundation.dart';

/// Uma parte de um texto legal: o título e os parágrafos.
@immutable
class SeccaoLegal {
  const SeccaoLegal(this.titulo, this.paragrafos);

  final String titulo;
  final List<String> paragrafos;
}

/// Os Termos e a Política de privacidade, abertos na folha de entrar, nas
/// Definições e no consentimento do Estudar.
///
/// O texto diz só o que a app faz. Quando houver página web, é este mesmo
/// texto que lá vai (a Play Store pede o endereço da política).
enum DocumentoLegal {
  termos('Termos', _termos),
  privacidade('Política de privacidade', _privacidade);

  const DocumentoLegal(this.titulo, this.seccoes);

  final String titulo;
  final List<SeccaoLegal> seccoes;

  /// A data desta versão, mostrada por baixo do título.
  static const actualizado = 'Actualizado a 29 de Dezembro de 2026';
}

const _termos = [
  SeccaoLegal('O Dondza', [
    'O Dondza é uma app para estudar e jogar perguntas da escola. Ao criar '
        'conta aceitas estes termos.',
  ]),
  SeccaoLegal('A tua conta', [
    'Precisas de uma conta para jogar. Cada pessoa tem a sua: não a '
        'partilhes nem uses a de outra pessoa.',
    'Se tens menos de 18 anos, lê isto com o teu encarregado de educação.',
  ]),
  SeccaoLegal('Jogar com respeito', [
    'No Dondza não há conversas livres: nas batalhas só há reacções '
        'prontas.',
    'Não uses nomes ou fotografias ofensivos, contas falsas nem programas '
        'que respondem por ti. Quem o fizer pode perder a conta.',
  ]),
  SeccaoLegal('As perguntas', [
    'Fazemos as perguntas com cuidado, mas podem ter erros. Algumas ainda '
        'estão a ser revistas por professores.',
    'As perguntas feitas a partir dos teus documentos são geradas por '
        'inteligência artificial e podem errar. Usa «Reportar» quando '
        'encontrares uma errada.',
  ]),
  SeccaoLegal('Os teus documentos', [
    'Envia só documentos que podes usar, como os teus apontamentos ou '
        'fichas da escola. Continuam a ser teus.',
  ]),
  SeccaoLegal('Pontos e liga', [
    'Os pontos, as medalhas e a liga não valem dinheiro. Podemos corrigir '
        'pontos ganhos por erro ou batota.',
  ]),
  SeccaoLegal('Mudanças', [
    'A app vai mudar e melhorar. Se estes termos mudarem, avisamos na app.',
    'Podes apagar a conta quando quiseres, em Definições.',
  ]),
];

const _privacidade = [
  SeccaoLegal('O que guardamos', [
    'O teu nome e o email com que entras (ou o da conta Google ou '
        'Facebook).',
    'A classe, a escola, a cidade e a fotografia, só se as escreveres ou '
        'escolheres no Perfil.',
    'As tuas respostas, os pontos, as medalhas, as batalhas e as salas.',
    'Os documentos que envias para estudar e as perguntas feitas com eles.',
    'Os problemas e as sugestões que nos mandas.',
  ]),
  SeccaoLegal('Para quê', [
    'Para entrares, guardar o teu progresso, fazer a liga e as batalhas, e '
        'gerar perguntas dos teus documentos.',
    'Não vendemos os teus dados e não os usamos para publicidade.',
  ]),
  SeccaoLegal('Os teus documentos', [
    'Só enviamos um documento depois de aceitares. Vai para o nosso '
        'servidor, que o passa a um serviço de inteligência artificial só '
        'para criar as perguntas.',
    'Não envies documentos com dados pessoais. Podes apagá-los quando '
        'quiseres.',
  ]),
  SeccaoLegal('O que os outros vêem', [
    'Os outros alunos vêem o teu nome, a fotografia e os pontos na liga e '
        'nas batalhas. Em Privacidade e dados escolhes quem te pode desafiar '
        'e se apareces na liga.',
  ]),
  SeccaoLegal('Licenças do telemóvel', [
    'Não pedimos acesso aos contactos nem aos ficheiros. Os documentos e as '
        'fotografias escolhem-se no seletor do Android.',
    'As notificações servem só para os lembretes de estudo, e só se '
        'deixares.',
  ]),
  SeccaoLegal('Os teus direitos', [
    'Podes ver e mudar os teus dados no Perfil.',
    'Podes apagar a conta em Definições → Apagar conta. Apagamos também os '
        'teus dados.',
    'Para perguntas sobre os teus dados, usa Definições → Reportar um '
        'problema.',
  ]),
];
