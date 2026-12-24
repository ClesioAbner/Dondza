import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../design/design.dart';

/// Uma foto de fundo e o seu enquadramento (`object-position`).
typedef FotoFundo = ({String caminho, Alignment enquadramento});

/// Fotos de fundo que se vão trocando, umas por cima das outras (Capa).
/// Com o movimento reduzido fica só a primeira.
class FotosAlternadas extends StatefulWidget {
  const FotosAlternadas({super.key, required this.fotos, this.descricao});

  final List<FotoFundo> fotos;

  /// O `alt` da primeira foto.
  final String? descricao;

  @override
  State<FotosAlternadas> createState() => _EstadoFotosAlternadas();
}

class _EstadoFotosAlternadas extends State<FotosAlternadas> {
  Timer? _timer;
  int _atual = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer?.cancel();
    if (!context.semMovimento && widget.fotos.length > 1) {
      _timer = Timer.periodic(Movimento.fotoCapa, (_) {
        setState(() => _atual = (_atual + 1) % widget.fotos.length);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: widget.descricao,
      child: Stack(
        fit: StackFit.expand,
        children: [
          for (final (i, foto) in widget.fotos.indexed)
            AnimatedOpacity(
              opacity: i == _atual ? 1 : 0,
              duration: Movimento.passagemFoto,
              child: Image.asset(
                foto.caminho,
                fit: BoxFit.cover,
                alignment: foto.enquadramento,
                excludeFromSemantics: true,
              ),
            ),
        ],
      ),
    );
  }
}
