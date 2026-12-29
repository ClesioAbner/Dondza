import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../domain/sala.dart';

/// «Mudar o jogo» (Sala, só quem manda nela): a disciplina, quantas
/// perguntas e o tempo de cada uma. Devolve o jogo novo, ou `null` se a
/// folha se fechou sem guardar.
Future<ConfigSala?> abrirFolhaJogo(
  BuildContext context, {
  required ConfigSala atual,
}) {
  return abrirFolha<ConfigSala>(
    context,
    titulo: 'Mudar o jogo',
    conteudo: (_) => _EscolhaJogo(atual: atual),
  );
}

class _EscolhaJogo extends StatefulWidget {
  const _EscolhaJogo({required this.atual});

  final ConfigSala atual;

  @override
  State<_EscolhaJogo> createState() => _EstadoEscolhaJogo();
}

class _EstadoEscolhaJogo extends State<_EscolhaJogo> {
  late var _config = widget.atual;

  void _mudar(ConfigSala config) => setState(() => _config = config);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        LinhaEscolhas(
          titulo: 'Disciplina',
          opcoes: ConfigSala.disciplinas,
          escolhida: _config.disciplina,
          onEscolher: (d) => _mudar(_config.copyWith(disciplina: d)),
        ),
        const SizedBox(height: 18),
        LinhaEscolhas(
          titulo: 'Perguntas',
          opcoes: [
            for (final n in ConfigSala.opcoesPerguntas) (valor: n, texto: '$n'),
          ],
          escolhida: _config.perguntas,
          onEscolher: (n) => _mudar(_config.copyWith(perguntas: n)),
        ),
        const SizedBox(height: 18),
        LinhaEscolhas(
          titulo: 'Tempo por pergunta',
          opcoes: [
            for (final s in ConfigSala.opcoesSegundos)
              (valor: s, texto: '$s s'),
          ],
          escolhida: _config.segundos,
          onEscolher: (s) => _mudar(_config.copyWith(segundos: s)),
        ),
        const SizedBox(height: 24),
        Botao(
          'Guardar',
          relevo: true,
          onTap: () => Navigator.of(context).pop(_config),
        ),
        const SizedBox(height: 4),
      ],
    );
  }
}
