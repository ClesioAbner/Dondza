/// Capturas dos ecrãs do fluxo novo, para comparar com
/// o PNG do design com o mesmo ID (393 × 852, com 40 dp de
/// barra de estado e 20 dp de barra de gestos).
library;

import 'package:dondza/core/conta/perfil.dart';
import 'package:dondza/core/conta/repositorio_conta.dart';
import 'package:dondza/core/conta/ultima_conta.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'abrir_app.dart';
import 'captura.dart';
import 'sessao.dart';

/// A barra de gestos dos PNG do fluxo.
const gestosFluxo = 20.0;

/// Abre [rota] e tira a captura [nome]. Antes da captura corre [preparar]
/// (escrever, tocar). [ultima] é quem terminou a sessão neste telemóvel. Os testes do Flutter desenham as sombras sem
/// desfoque; aqui ligam-se as verdadeiras, para a captura se poder comparar
/// com o PNG.
Future<void> capturarFluxo(
  WidgetTester tester,
  String rota,
  String nome, {
  Perfil? perfil = RepositorioContaFalso.exemplo,
  UltimaConta? ultima,
  List<Override> extra = const [],
  Future<void> Function(WidgetTester tester)? preparar,
}) async {
  await comSombras(() async {
    await pumpDondza(
      tester,
      rota,
      overrides: [
        ...sessao(perfil: perfil, ultima: ultima),
        ...extra,
      ],
      bottomInset: gestosFluxo,
    );
    await settleImages(tester);
    if (preparar != null) {
      await preparar(tester);
      await settleImages(tester);
    }
    await expectScreen(nome);
  });
}

/// Corre [accao] com as sombras verdadeiras (desfocadas), como nos PNG.
Future<void> comSombras(Future<void> Function() accao) async {
  debugDisableShadows = false;
  try {
    await accao();
  } finally {
    debugDisableShadows = true;
  }
}
