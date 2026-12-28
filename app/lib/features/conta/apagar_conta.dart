import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import '../../core/account/controlador_conta.dart';
import '../../core/progress/controlador_progresso.dart';
import '../../core/settings/repositorio_definicoes.dart';
import '../caminho/controlador_caminho.dart';
import '../estudo/controlador_envio.dart';
import '../estudo/data/repositorio_estudo.dart';
import '../jogar/controlador_atividade.dart';
import '../jogar/controlador_duelo.dart';
import '../jogar/data/repositorio_duelos.dart';
import '../lembretes/servico_lembretes.dart';
import '../perfil/data/repositorio_mensagens.dart';
import '../perfil/data/repositorio_numeros.dart';
import '../progresso/controlador_registo.dart';
import '../salas/controlador_jogo_grupo.dart';
import '../salas/data/repositorio_salas.dart';

/// Apaga tudo o que a app guardou no telemóvel. A `main.dart` liga-o às
/// preferências; nos testes os dados vivem em memória e não há nada a
/// apagar aqui.
final apagarDadosProvider = Provider<Future<void> Function()>(
  (_) => () async {},
);

/// Os estados lidos do telemóvel: depois de apagar, voltam a ler (vazios).
final List<ProviderOrFamily> _estadosGuardados = [
  registoProvider,
  progressoProvider,
  caminhosProvider,
  definicoesProvider,
  repositorioEstudoProvider,
  documentosProvider,
  envioProvider,
  numerosPerfilProvider,
  repositorioMensagensProvider,
  atividadeProvider,
  avisoJogarProvider,
  controladorDueloProvider,
  repositorioDuelosProvider,
  controladorJogoGrupoProvider,
  repositorioSalasProvider,
];

extension ApagarConta on WidgetRef {
  /// ApagarConta: desmarca o lembrete, apaga a fotografia e tudo o que está
  /// guardado no telemóvel, e termina a sessão. Com servidor, a conta
  /// apaga-se primeiro lá (perfil, progresso, pontos e documentos).
  Future<void> apagarConta() async {
    await semFalhar(read(servicoLembretesProvider).cancelar);
    if (read(contaProvider).profile?.photoPath case final foto?) {
      try {
        await File(foto).delete();
      } on FileSystemException catch (erro) {
        debugPrint('Fotografia por apagar: $erro');
      }
    }
    await read(apagarDadosProvider)();
    _estadosGuardados.forEach(invalidate);
    read(contaProvider.notifier).signOut();
  }
}
