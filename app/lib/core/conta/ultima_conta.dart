import 'package:flutter/foundation.dart';

import '../../design/avatares.dart';
import 'forma_entrada.dart';
import 'perfil.dart';

/// Quem usou este telemóvel da última vez («Edjo, Ayrton!»): guarda-se ao
/// terminar a sessão, para «Já tenho conta» abrir logo com a mesma forma.
///
/// Só o primeiro nome, a cara e a forma de entrar. Com e-mail, também o
/// endereço, para a pessoa escrever só a password. **Nunca a password.**
/// «Usar outra conta» e apagar a conta apagam isto.
@immutable
class UltimaConta {
  const UltimaConta({
    required this.nome,
    required this.forma,
    this.avatar,
    this.foto,
    this.email,
  });

  /// A última conta de [perfil], ao terminar a sessão.
  factory UltimaConta.de(Perfil perfil) {
    final forma =
        perfil.entrada ??
        (perfil.email == null ? FormaEntrada.google : FormaEntrada.email);
    return UltimaConta(
      nome: perfil.primeiroNome,
      forma: forma,
      avatar: perfil.avatar,
      foto: perfil.foto,
      email: forma == FormaEntrada.email ? perfil.email : null,
    );
  }

  /// `null` se o que está guardado não se percebe (outra versão).
  static UltimaConta? fromJson(Map<String, Object?> json) {
    final nome = json['nome'];
    final forma = FormaEntrada.deNome(json['forma'] as String?);
    if (nome is! String || forma == null) return null;
    return UltimaConta(
      nome: nome,
      forma: forma,
      avatar: switch (json['avatar']) {
        final String id => EscolhaAvatar(
          avatar: id,
          pele: json['pele'] as int? ?? EscolhaAvatar.peleOmissao,
          fundo: json['fundo'] as int?,
        ),
        _ => null,
      },
      foto: json['foto'] as String?,
      email: json['email'] as String?,
    );
  }

  /// O primeiro nome.
  final String nome;
  final FormaEntrada forma;
  final EscolhaAvatar? avatar;

  /// A foto de exemplo (`assets/img/<foto>.jpg`), se era essa a cara.
  final String? foto;

  /// Só quando [forma] é o e-mail.
  final String? email;

  /// «Da última vez usaste o Google.»
  String get frase => switch (forma) {
    FormaEntrada.email => 'Da última vez usaste o e-mail.',
    _ => 'Da última vez usaste o ${forma.nome}.',
  };

  Map<String, Object?> toJson() => {
    'nome': nome,
    'forma': forma.name,
    'avatar': avatar?.avatar,
    'pele': avatar?.pele,
    'fundo': avatar?.fundo,
    'foto': foto,
    'email': email,
  };

  @override
  bool operator ==(Object other) =>
      other is UltimaConta &&
      other.nome == nome &&
      other.forma == forma &&
      other.avatar?.avatar == avatar?.avatar &&
      other.avatar?.pele == avatar?.pele &&
      other.foto == foto &&
      other.email == email;

  @override
  int get hashCode =>
      Object.hash(nome, forma, avatar?.avatar, avatar?.pele, foto, email);
}
