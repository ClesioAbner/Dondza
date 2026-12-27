import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import 'data/repositorio_salas.dart';
import 'domain/sala.dart';
import 'widgets/folha_codigo.dart';

/// CriarSala: a disciplina, quantas perguntas e o tempo de cada uma.
/// «Criar sala» abre a sala de espera; «Entrar com código» abre a folha do
/// Codigo_Sala.
class EcraCriarSala extends ConsumerStatefulWidget {
  const EcraCriarSala({super.key});

  @override
  ConsumerState<EcraCriarSala> createState() => _EstadoCriarSala();
}

class _EstadoCriarSala extends ConsumerState<EcraCriarSala> {
  var _config = const ConfigSala();
  var _aCriar = false;

  Future<void> _criar() async {
    setState(() => _aCriar = true);
    try {
      final sala = await ref.read(repositorioSalasProvider).criar(_config);
      if (mounted) await context.push<void>(Rotas.sala(sala.codigo));
    } on Object {
      if (mounted) avisarFalha(context, 'Sem ligação. Tenta outra vez.');
    } finally {
      if (mounted) setState(() => _aCriar = false);
    }
  }

  Future<void> _entrarComCodigo() async {
    final sala = await abrirFolhaCodigo(context);
    if (sala != null && mounted) {
      await context.push<void>(Rotas.sala(sala.codigo));
    }
  }

  @override
  Widget build(BuildContext context) {
    return EcraPasso(
      titulo: 'Criar sala',
      onVoltar: () => context.popOrGo(Rotas.jogar),
      filhos: [
        const Center(child: Imagem('ic_sala.png', largura: 112, altura: 112))
            .surgir(context),
        const SizedBox(height: 18),
        LinhaEscolhas(
          titulo: 'Disciplina',
          opcoes: ConfigSala.disciplinas,
          escolhida: _config.disciplina,
          onEscolher: (d) =>
              setState(() => _config = _config.copyWith(disciplina: d)),
        ),
        const SizedBox(height: 18),
        LinhaEscolhas(
          titulo: 'Perguntas',
          opcoes: [
            for (final n in ConfigSala.opcoesPerguntas) (valor: n, texto: '$n'),
          ],
          escolhida: _config.perguntas,
          onEscolher: (n) =>
              setState(() => _config = _config.copyWith(perguntas: n)),
        ),
        const SizedBox(height: 18),
        LinhaEscolhas(
          titulo: 'Tempo por pergunta',
          opcoes: [
            for (final s in ConfigSala.opcoesSegundos)
              (valor: s, texto: '$s s'),
          ],
          escolhida: _config.segundos,
          onEscolher: (s) =>
              setState(() => _config = _config.copyWith(segundos: s)),
        ),
        const Spacer(),
      ],
      rodape: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Botao('Criar sala', relevo: true, onTap: _aCriar ? null : _criar),
          const SizedBox(height: 8),
          Botao.texto('Entrar com código', onTap: _entrarComCodigo),
        ],
      ),
    );
  }
}
