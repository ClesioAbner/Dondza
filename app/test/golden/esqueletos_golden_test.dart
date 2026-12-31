/// Os ecrãs a carregar: cada um mostra o seu esqueleto, com a forma do que
/// vai aparecer (o que não depende dos dados aparece logo). Os dados nunca
/// chegam: cada caso deixa parado o que o ecrã espera.
library;

import 'dart:async';

import 'package:dondza/app/rotas.dart';
import 'package:dondza/core/nivel_trilha.dart';
import 'package:dondza/features/aprender/data/repositorio_aulas.dart';
import 'package:dondza/features/bandeiras/controlador_bandeiras.dart';
import 'package:dondza/features/disciplinas/controlador_ronda.dart';
import 'package:dondza/features/disciplinas/data/repositorio_quiz.dart';
import 'package:dondza/features/disciplinas/domain/fonte_ronda.dart';
import 'package:dondza/features/disciplinas/domain/ronda.dart';
import 'package:dondza/features/estudo/data/repositorio_estudo.dart';
import 'package:dondza/features/jogar/controlador_sozinho.dart';
import 'package:dondza/features/jogar/data/repositorio_amigos.dart';
import 'package:dondza/features/legal/agradecimentos.dart';
import 'package:dondza/features/legal/documento_legal.dart';
import 'package:dondza/features/legal/texto_legal.dart';
import 'package:dondza/features/liga/data/repositorio_liga.dart';
import 'package:dondza/features/mundo/controlador_mundo.dart';
import 'package:dondza/features/mundo/domain/volta.dart';
import 'package:dondza/features/perfil/avatar_screen.dart';
import 'package:dondza/features/perfil/data/repositorio_numeros.dart';
import 'package:dondza/features/perfil/relatorio_dia.dart';
import 'package:dondza/features/progresso/data/repositorio_mapa.dart';
import 'package:dondza/features/salas/data/repositorio_salas.dart';
import 'package:dondza/features/salas/domain/sala.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/captura.dart';
import '../support/captura_fluxo.dart';
import '../support/dados_mundo.dart';

/// Um futuro que nunca acaba.
Future<T> _parado<T>() => Completer<T>().future;

class _RondaParada extends ControladorRonda {
  _RondaParada(super.fonte);

  @override
  Future<Ronda> build() => _parado();
}

class _BandeirasParadas extends ControladorBandeiras {
  _BandeirasParadas(super.modo);

  @override
  Future<JogoBandeiras> build() => _parado();
}

class _VoltaParada extends ControladorVolta {
  @override
  Future<VoltaAoMundo> build() => _parado();
}

void main() {
  setUpAll(loadAppFonts);

  final voltaParada = [
    ...comVolta(),
    voltaProvider.overrideWith(_VoltaParada.new),
  ];

  final casos = <(String, String, List<Override>)>[
    (
      'SkDisciplinas',
      Rotas.disciplinas,
      [disciplinasProvider.overrideWith((_) => _parado())],
    ),
    (
      'SkDisciplina',
      Rotas.disciplina('his'),
      [disciplinasProvider.overrideWith((_) => _parado())],
    ),
    (
      'SkGeografia',
      Rotas.disciplina('geo'),
      [geografiaProvider.overrideWith((_) => _parado())],
    ),
    (
      'SkPergunta',
      Rotas.jogoDisciplina('his'),
      [
        controladorRondaProvider(const FonteDisciplina('his'))
            .overrideWith(() => _RondaParada(const FonteDisciplina('his'))),
      ],
    ),
    (
      'SkBandeiras',
      Rotas.jogoBandeiras('sozinho'),
      [
        controladorBandeirasProvider(ModoBandeiras.sozinho)
            .overrideWith(() => _BandeirasParadas(ModoBandeiras.sozinho)),
      ],
    ),
    (
      'SkPercebe',
      Rotas.percebe('mat', NivelTrilha.iniciante, 0),
      [aulaDoPassoProvider.overrideWith((_, _) => _parado())],
    ),
    (
      'SkExperimenta',
      Rotas.experimenta('mat', NivelTrilha.iniciante, 0),
      [aulaDoPassoProvider.overrideWith((_, _) => _parado())],
    ),
    (
      'SkEstudar',
      Rotas.estudar,
      [documentosProvider.overrideWith((_) => _parado())],
    ),
    (
      'SkSozinho',
      Rotas.sozinho,
      [opcoesSozinhoProvider.overrideWith((_) => _parado())],
    ),
    ('SkAmigo', Rotas.amigo, [amigosProvider.overrideWith((_) => _parado())]),
    (
      'SkDesafioRecebido',
      Rotas.desafioRecebido('d1'),
      [desafiosRecebidosProvider.overrideWith((_) => _parado())],
    ),
    (
      'SkSala',
      Rotas.sala('482915'),
      [salaProvider.overrideWith((_, _) => StreamController<Sala>().stream)],
    ),
    (
      'SkProgresso',
      Rotas.progresso,
      [mapaMocambiqueProvider.overrideWith((_) => _parado())],
    ),
    ('SkLiga', Rotas.liga, [ligaProvider.overrideWith((_) => _parado())]),
    (
      'SkMedalhas',
      Rotas.medalhas,
      [numerosPerfilProvider.overrideWith((_) => _parado())],
    ),
    (
      'SkRelatorio',
      Rotas.relatorio,
      [relatorioDiaProvider.overrideWith((_) => _parado())],
    ),
    (
      'SkAvatar',
      Rotas.avatar,
      [catalogoAvataresProvider.overrideWith((_) => _parado())],
    ),
    (
      'SkBloqueadas',
      Rotas.bloqueadas,
      [bloqueadasProvider.overrideWith((_) => _parado())],
    ),
    (
      'SkCreditos',
      Rotas.creditos,
      [creditosProvider.overrideWith((_) => _parado())],
    ),
    (
      'SkPolitica',
      Rotas.legal(TextoLegal.privacidade),
      [textosLegaisProvider.overrideWith((_) => _parado())],
    ),
    (
      'SkAgradecimentos',
      Rotas.agradecimentos,
      [agradecimentosProvider.overrideWith((_) => _parado())],
    ),
    ('SkVolta', Rotas.mundo, voltaParada),
    ('SkListaLugares', Rotas.listaMundo('mocambique'), voltaParada),
    ('SkLugar', Rotas.lugar('fortaleza'), voltaParada),
    ('SkMapaMundo', Rotas.mapaMundo, voltaParada),
    ('SkPassaporte', Rotas.passaporte, voltaParada),
  ];

  group('Esqueletos', () {
    for (final (nome, rota, extra) in casos) {
      testWidgets(nome, (tester) async {
        await capturarFluxo(tester, rota, nome, extra: extra);
        // Um só «A carregar» por ecrã.
        expect(find.bySemanticsLabel('A carregar'), findsOneWidget);
      });
    }
  });
}
