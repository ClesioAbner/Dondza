import 'package:flutter/widgets.dart';

import '../../../core/widgets/componentes.dart';
import 'secao_amostra.dart';

/// Escolha segmentada e filtros (com estado local, só para a amostra).
class SecaoCampos extends StatefulWidget {
  const SecaoCampos({super.key});

  @override
  State<SecaoCampos> createState() => _EstadoSecaoCampos();
}

class _EstadoSecaoCampos extends State<SecaoCampos> {
  String _segment = 'hoje';
  final _filters = <String>{'Cultura geral'};

  @override
  Widget build(BuildContext context) {
    return SecaoAmostra(
      title: 'ESCOLHAS',
      children: [
        EscolhaSegmentada(
          options: const {
            'hoje': 'Hoje',
            'turma': 'Turma',
            'duelo': '1 contra 1',
          },
          selected: _segment,
          onChanged: (v) => setState(() => _segment = v),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final name in ['Cultura geral', 'Matemática', 'Português'])
              Filtro(
                label: name,
                selected: _filters.contains(name),
                onSelected: (on) => setState(
                  () => on ? _filters.add(name) : _filters.remove(name),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
