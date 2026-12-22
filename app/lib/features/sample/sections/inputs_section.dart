import 'package:flutter/widgets.dart';

import '../../../core/widgets/widgets.dart';
import 'sample_section.dart';

/// Escolha segmentada e filtros (com estado local, só para a amostra).
class InputsSection extends StatefulWidget {
  const InputsSection({super.key});

  @override
  State<InputsSection> createState() => _InputsSectionState();
}

class _InputsSectionState extends State<InputsSection> {
  String _segment = 'hoje';
  final _filters = <String>{'Cultura geral'};

  @override
  Widget build(BuildContext context) {
    return SampleSection(
      title: 'ESCOLHAS',
      children: [
        SegmentedChoice(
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
              DzFilterChip(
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
