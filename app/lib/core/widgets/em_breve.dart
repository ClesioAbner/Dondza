import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';

/// Aviso para funcionalidades que ainda não existem nesta fase
/// (ex.: criar perfil, entrar, pedir uma vida a um amigo).
///
/// Usa o `Overlay` de raiz (e não um `SnackBar`) para ficar visível também
/// por cima das folhas modais, como o H42.
void showComingSoon(BuildContext context) =>
    mostrarAviso(context, 'Disponível em breve');

/// Mensagem curta no fundo do ecrã (ex.: «Código copiado»).
void mostrarAviso(BuildContext context, String message) {
  _AvisoEmBreve.show(context, message);
}

/// Mensagem curta no fundo do ecrã, que desaparece sozinha.
abstract final class _AvisoEmBreve {
  static const _visibleFor = Duration(seconds: 2);
  static OverlayEntry? _current;
  static Timer? _timer;

  static void show(BuildContext context, String message) {
    _hide();
    final entry = OverlayEntry(builder: (_) => _Aviso(message: message));
    Overlay.of(context, rootOverlay: true).insert(entry);
    _current = entry;
    _timer = Timer(_visibleFor, _hide);
    SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      Directionality.of(context),
    ).ignore();
  }

  static void _hide() {
    _timer?.cancel();
    _current?.remove();
    _current = null;
  }
}

class _Aviso extends StatelessWidget {
  const _Aviso({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 24,
      right: 24,
      bottom: MediaQuery.viewPaddingOf(context).bottom + 24,
      child: IgnorePointer(
        child: Material(
          color: Cores.onSurface,
          borderRadius: BorderRadius.circular(Raios.m),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Text(
              message,
              style: Tipografia.body.copyWith(color: Cores.onPrimary),
            ),
          ),
        ),
      ),
    );
  }
}
