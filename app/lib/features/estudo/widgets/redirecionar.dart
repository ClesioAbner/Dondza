import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Um ecrã aberto sem os dados de que precisa (a app foi fechada pelo
/// Android e voltou a abrir nele): vai logo para [destino]. Só se o ecrã
/// estiver à vista: um ecrã por baixo de outro (Opcoes debaixo de Gerar,
/// quando o envio acaba) não manda na navegação.
class Redirecionar extends StatefulWidget {
  const Redirecionar(this.destino, {super.key});

  final String destino;

  @override
  State<Redirecionar> createState() => _EstadoRedirecionar();
}

class _EstadoRedirecionar extends State<Redirecionar> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && (ModalRoute.isCurrentOf(context) ?? true)) {
        context.go(widget.destino);
      }
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
