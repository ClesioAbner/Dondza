import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import 'data/repositorio_salas.dart';
import 'domain/sala.dart';
import 'widgets/esqueleto_sala.dart';

/// CriarSala: abre logo uma sala nova com o jogo por omissão («10
/// perguntas misturadas») e passa para ela. O jogo muda-se depois, na Sala
/// («Mudar o jogo»). Enquanto a sala abre, a roda; se falhar, o erro e
/// «Tentar outra vez».
class EcraCriarSala extends ConsumerStatefulWidget {
  const EcraCriarSala({super.key, this.config = const ConfigSala()});

  /// O jogo da sala nova (das Bandeiras, já «10 bandeiras»).
  final ConfigSala config;

  @override
  ConsumerState<EcraCriarSala> createState() => _EstadoCriarSala();
}

class _EstadoCriarSala extends ConsumerState<EcraCriarSala> {
  var _falhou = false;

  @override
  void initState() {
    super.initState();
    _criar();
  }

  Future<void> _criar() async {
    if (_falhou) setState(() => _falhou = false);
    try {
      final sala = await ref
          .read(repositorioSalasProvider)
          .criar(widget.config);
      // Voltar da Sala leva a quem a abriu (Jogar ou Início), não aqui.
      if (mounted) context.pushReplacement(Rotas.sala(sala.codigo));
    } on Object {
      if (mounted) setState(() => _falhou = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    void voltar() => context.voltarOuIr(Rotas.jogar);
    if (_falhou) {
      return EcraPasso(
        titulo: 'Sala da turma',
        onVoltar: voltar,
        filhos: [Expanded(child: ErroCarregar(onTentar: _criar))],
      );
    }
    // A criar: a sala que vem aí, em cinzento.
    return ZonaEsqueleto(
      child: EcraPasso(
        titulo: 'Sala da turma',
        onVoltar: voltar,
        margem: Margem.abas,
        filhos: const [EsqueletoSala(), Spacer()],
        rodape: const Esqueleto.botao(),
      ),
    );
  }
}
