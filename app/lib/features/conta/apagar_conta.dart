import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import '../../core/conta/controlador_conta.dart';
import '../../core/conta/repositorio_conta.dart';
import '../../core/definicoes/repositorio_definicoes.dart';
import '../bandeiras/data/repositorio_progresso_bandeiras.dart';
import '../caminho/controlador_caminho.dart';
import '../estudo/controlador_criacao.dart';
import '../estudo/controlador_envio.dart';
import '../estudo/data/repositorio_estudo.dart';
import '../jogar/controlador_duelo.dart';
import '../jogar/data/repositorio_duelos.dart';
import '../lembretes/servico_lembretes.dart';
import '../mundo/controlador_mundo.dart';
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
  caminhosProvider,
  definicoesProvider,
  repositorioEstudoProvider,
  documentosProvider,
  envioProvider,
  controladorCriacaoProvider,
  numerosPerfilProvider,
  repositorioMensagensProvider,
  controladorDueloProvider,
  repositorioDuelosProvider,
  controladorJogoGrupoProvider,
  repositorioSalasProvider,
  voltaProvider,
  progressoBandeirasProvider,
  dicasProvider,
  capaVistaProvider,
];

extension ApagarConta on WidgetRef {
  /// ApagarConta: apaga primeiro no servidor (sem rede, lança e não se
  /// apaga nada); depois desmarca o lembrete, apaga a fotografia e tudo o
  /// que está guardado no telemóvel (também quem usou o telemóvel da
  /// última vez), e termina a sessão.
  Future<void> apagarConta() async {
    await read(repositorioContaProvider).apagar();
    await semFalhar(() => read(servicoLembretesProvider).marcar(const []));
    if (read(contaProvider).perfil?.fotografia case final foto?) {
      try {
        await File(foto).delete();
      } on FileSystemException catch (erro) {
        debugPrint('Fotografia por apagar: $erro');
      }
    }
    await read(apagarDadosProvider)();
    await read(repositorioContaProvider).lembrar(null);
    _estadosGuardados.forEach(invalidate);
    read(contaProvider.notifier).sair(lembrar: false);
  }
}
