import 'package:flutter/foundation.dart';

import '../../design/avatares.dart';
import 'forma_entrada.dart';
import 'lembretes.dart';
import 'versao_termos.dart';

/// O perfil de quem criou conta ou entrou (Google, Facebook, e-mail).
///
/// As chaves do JSON ficam como as primeiras versões as guardaram
/// (`name`, `grade`, …), para não se perderem os perfis já guardados.
@immutable
class Perfil {
  const Perfil({
    required this.nome,
    this.classe,
    this.provincia,
    this.foto,
    this.email,
    this.lembretes = const Lembretes(),
    this.escola,
    this.cidade,
    this.metaDiaria = 10,
    this.fotografia,
    this.entrada,
    this.avatar,
    this.termosVersao,
    this.termosAceitesEm,
    this.ligadas = const {},
    this.criadaEm,
    this.copiaPedida = false,
    this.emailPorConfirmar = false,
  });

  factory Perfil.fromJson(Map<String, Object?> json) => Perfil(
    nome: json['name']! as String,
    classe: json['grade'] as String?,
    provincia: json['province'] as String?,
    foto: json['photo'] as String?,
    email: json['email'] as String?,
    lembretes: Lembretes.fromJson(json),
    escola: json['school'] as String?,
    cidade: json['city'] as String?,
    metaDiaria: json['dailyQuestions'] as int? ?? 10,
    fotografia: json['photoPath'] as String?,
    entrada: FormaEntrada.deNome(json['entrada'] as String?),
    avatar: switch (json['avatar']) {
      final String id => EscolhaAvatar(
        avatar: id,
        pele: json['pele'] as int? ?? EscolhaAvatar.peleOmissao,
        fundo: json['fundo'] as int?,
      ),
      _ => null,
    },
    termosVersao: json['termsVersion'] as int?,
    termosAceitesEm: switch (json['termsAcceptedAt']) {
      final String data => DateTime.tryParse(data),
      _ => null,
    },
    ligadas: {
      for (final nome in json['linked'] as List<Object?>? ?? const [])
        ?FormaEntrada.deNome(nome as String?),
    },
    criadaEm: switch (json['createdAt']) {
      final String data => DateTime.tryParse(data),
      _ => null,
    },
    copiaPedida: json['copyRequested'] as bool? ?? false,
    emailPorConfirmar: json['emailUnverified'] as bool? ?? false,
  );

  /// Nome completo (ex.: «Ana Macuácua»).
  final String nome;

  /// Ex.: «10.ª classe» (opcional).
  final String? classe;

  /// Ex.: «Maputo Cidade» (opcional).
  final String? provincia;

  /// Foto de exemplo em `assets/img/<foto>.jpg`; `null` mostra as iniciais.
  final String? foto;

  /// O email com que entrou (Google, Facebook ou e-mail e password).
  final String? email;

  /// Os lembretes: a hora, os dias e os outros avisos (`2-lembretes`).
  final Lembretes lembretes;

  /// Escola (opcional) e cidade, escritas no EditarPerfil.
  final String? escola;
  final String? cidade;

  /// Meta diária em perguntas (10 numa conta nova).
  final int metaDiaria;

  /// A fotografia escolhida no EditarPerfil: o caminho da cópia guardada na
  /// pasta da app. Tem prioridade sobre [foto].
  final String? fotografia;

  /// Como entrou nesta sessão (Google, Facebook ou email); `null` nos
  /// perfis guardados antes de se saber.
  final FormaEntrada? entrada;

  /// O avatar escolhido; `null` mostra a primeira letra do nome. Na conta
  /// guardam-se `avatar` e `pele`; `fundo` só nas contas antigas, até mudarem de avatar.
  final EscolhaAvatar? avatar;

  /// A versão dos Termos que aceitou ao criar a conta ou ao entrar, e quando
  /// ([VersaoTermos]). `null` nos perfis guardados antes de se contar.
  final int? termosVersao;
  final DateTime? termosAceitesEm;

  /// As outras formas de entrar ligadas à conta («A tua conta»), além de
  /// [entrada]. A última que fica não se pode desligar.
  final Set<FormaEntrada> ligadas;

  /// Quando criou a conta («No Dondza desde Dezembro»); `null` nas contas
  /// de antes de se guardar.
  final DateTime? criadaEm;

  /// Já pediu a cópia dos dados («Os teus dados»).
  final bool copiaPedida;

  /// Criou a conta com e-mail e password e ainda não carregou no link do
  /// e-mail: o Início mostra «Confirma o teu e-mail». Não impede nada.
  final bool emailPorConfirmar;

  /// Todas as formas com que pode entrar: a desta sessão e as ligadas.
  Set<FormaEntrada> get formas => {?entrada, ...ligadas};

  /// Os Termos mudaram desde que os aceitou: o Início avisa uma vez.
  bool get termosMudaram => switch (termosVersao) {
    final versao? => versao < VersaoTermos.actual,
    null => false,
  };

  /// Já tem cara: um avatar, uma fotografia sua ou a foto de exemplo.
  /// Sem nenhuma, mostra a letra (e Jogar pede um avatar uma vez).
  bool get temCara => avatar != null || fotografia != null || foto != null;

  /// Primeiro nome (ex.: «Ana»).
  String get primeiroNome => nome.trim().split(RegExp(r'\s+')).first;

  /// O que identifica a pessoa e escolhe a cor da letra do avatar. Até haver
  /// servidor (que dará um id próprio), é o email com que entrou.
  String get identificador => email ?? nome;

  Perfil copyWith({
    String? nome,
    String? classe,
    String? provincia,
    String? foto,
    String? email,
    Lembretes? lembretes,
    String? escola,
    String? cidade,
    int? metaDiaria,
    String? fotografia,
    FormaEntrada? entrada,
    EscolhaAvatar? avatar,
    int? termosVersao,
    DateTime? termosAceitesEm,
    Set<FormaEntrada>? ligadas,
    DateTime? criadaEm,
    bool? copiaPedida,
    bool? emailPorConfirmar,
  }) {
    return Perfil(
      nome: nome ?? this.nome,
      classe: classe ?? this.classe,
      provincia: provincia ?? this.provincia,
      foto: foto ?? this.foto,
      email: email ?? this.email,
      lembretes: lembretes ?? this.lembretes,
      escola: escola ?? this.escola,
      cidade: cidade ?? this.cidade,
      metaDiaria: metaDiaria ?? this.metaDiaria,
      fotografia: fotografia ?? this.fotografia,
      entrada: entrada ?? this.entrada,
      avatar: avatar ?? this.avatar,
      termosVersao: termosVersao ?? this.termosVersao,
      termosAceitesEm: termosAceitesEm ?? this.termosAceitesEm,
      ligadas: ligadas ?? this.ligadas,
      criadaEm: criadaEm ?? this.criadaEm,
      copiaPedida: copiaPedida ?? this.copiaPedida,
      emailPorConfirmar: emailPorConfirmar ?? this.emailPorConfirmar,
    );
  }

  /// Desligou [forma] da conta («A tua conta»). Se era a desta sessão,
  /// passa a valer outra das ligadas.
  Perfil semForma(FormaEntrada forma) {
    final restantes = formas.difference({forma});
    final entrada = this.entrada == forma
        ? restantes.firstOrNull
        : this.entrada;
    return Perfil.fromJson({
      ...toJson(),
      'entrada': entrada?.name,
      'linked': [
        for (final f in restantes)
          if (f != entrada) f.name,
      ],
    });
  }

  /// Aceitou os Termos de agora (criou a conta, entrou ou viu o aviso).
  Perfil aceitouTermos(DateTime quando) =>
      copyWith(termosVersao: VersaoTermos.actual, termosAceitesEm: quando);

  /// Escolheu um avatar: a fotografia sai (no servidor também).
  Perfil comAvatar(EscolhaAvatar escolha) => _com(escolha, null);

  /// Escolheu uma fotografia: o avatar fica guardado por baixo.
  Perfil comFotografia(String caminho) => _com(avatar, caminho);

  Perfil _com(EscolhaAvatar? avatar, String? fotografia) => Perfil(
    nome: nome,
    classe: classe,
    provincia: provincia,
    foto: fotografia == null ? null : foto,
    email: email,
    lembretes: lembretes,
    escola: escola,
    cidade: cidade,
    metaDiaria: metaDiaria,
    fotografia: fotografia,
    entrada: entrada,
    avatar: avatar,
    termosVersao: termosVersao,
    termosAceitesEm: termosAceitesEm,
    ligadas: ligadas,
    criadaEm: criadaEm,
    copiaPedida: copiaPedida,
    emailPorConfirmar: emailPorConfirmar,
  );

  /// O que se escreve no EditarPerfil substitui o que havia, também o que
  /// ficou vazio (a escola apagada fica mesmo sem escola, o que
  /// [copyWith] não consegue).
  Perfil editado({
    required String nome,
    required String? escola,
    required String? cidade,
    required String? provincia,
    required String? classe,
    required String? fotografia,
  }) => Perfil(
    nome: nome,
    classe: classe,
    provincia: provincia,
    foto: foto,
    email: email,
    lembretes: lembretes,
    escola: escola,
    cidade: cidade,
    metaDiaria: metaDiaria,
    fotografia: fotografia,
    entrada: entrada,
    avatar: avatar,
    termosVersao: termosVersao,
    termosAceitesEm: termosAceitesEm,
    ligadas: ligadas,
    criadaEm: criadaEm,
    copiaPedida: copiaPedida,
    emailPorConfirmar: emailPorConfirmar,
  );

  Map<String, Object?> toJson() => {
    'name': nome,
    'grade': classe,
    'province': provincia,
    'photo': foto,
    'email': email,
    ...lembretes.toJson(),
    'school': escola,
    'city': cidade,
    'dailyQuestions': metaDiaria,
    'photoPath': fotografia,
    'entrada': entrada?.name,
    'avatar': avatar?.avatar,
    'pele': avatar?.pele,
    'fundo': avatar?.fundo,
    'termsVersion': termosVersao,
    'termsAcceptedAt': termosAceitesEm?.toIso8601String(),
    'linked': [for (final forma in ligadas) forma.name],
    'createdAt': criadaEm?.toIso8601String(),
    'copyRequested': copiaPedida,
    'emailUnverified': emailPorConfirmar,
  };
}
