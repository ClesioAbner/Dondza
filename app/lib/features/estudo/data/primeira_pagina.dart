import 'dart:async';
import 'dart:io' show Directory;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx_engine/pdfrx_engine.dart';

/// Desenha a primeira página de um PDF numa imagem pequena; `null` se não
/// se consegue.
typedef DesenharPagina = Future<ui.Image?> Function(Uint8List pdf);

/// A largura da imagem, em píxeis: chega para uma fotografia desfocada.
const _largura = 360;

/// A primeira página com o PDFium, em BGRA, passada a [ui.Image].
Future<ui.Image?> desenharPrimeiraPagina(Uint8List pdf) async {
  await pdfrxInitialize(tmpPath: Directory.systemTemp.path);
  final documento = await PdfDocument.openData(pdf);
  try {
    if (documento.pages.isEmpty) return null;
    final pagina = documento.pages.first;
    final altura = (_largura * pagina.height / pagina.width).round();
    final imagem = await pagina.render(
      width: _largura,
      height: altura,
      fullWidth: _largura.toDouble(),
      fullHeight: altura.toDouble(),
      backgroundColor: 0xFFFFFFFF,
    );
    if (imagem == null) return null;
    try {
      final pronta = Completer<ui.Image>();
      ui.decodeImageFromPixels(
        imagem.pixels,
        imagem.width,
        imagem.height,
        ui.PixelFormat.bgra8888,
        pronta.complete,
      );
      return await pronta.future;
    } finally {
      imagem.dispose();
    }
  } finally {
    await documento.dispose();
  }
}

final desenharPaginaProvider = Provider<DesenharPagina>(
  (_) => desenharPrimeiraPagina,
);

/// O PDF que não se conseguiu ler (só fotografias), guardado até se
/// enviar outro: o ErroFicheiro mostra a primeira página, desfocada.
class ControladorPdfIlegivel extends Notifier<Uint8List?> {
  @override
  Uint8List? build() => null;

  void guardar(Uint8List? pdf) => state = pdf;
}

final pdfIlegivelProvider =
    NotifierProvider<ControladorPdfIlegivel, Uint8List?>(
      ControladorPdfIlegivel.new,
    );

/// A primeira página do PDF ilegível; `null` sem PDF ou se falha.
final paginaIlegivelProvider = FutureProvider.autoDispose<ui.Image?>((
  ref,
) async {
  final pdf = ref.watch(pdfIlegivelProvider);
  if (pdf == null) return null;
  try {
    final imagem = await ref.watch(desenharPaginaProvider)(pdf);
    if (imagem != null) ref.onDispose(imagem.dispose);
    return imagem;
  } on Object {
    return null;
  }
});
