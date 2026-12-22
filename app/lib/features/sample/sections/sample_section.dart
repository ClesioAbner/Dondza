import 'package:flutter/widgets.dart';

import '../../../app/theme.dart';

/// Bloco da amostra: rótulo em maiúsculas + componentes com 12 dp entre si.
class SampleSection extends StatelessWidget {
  const SampleSection({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: DzSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DzSpacing.m,
        children: [
          Text(title, style: DzText.label.copyWith(color: DzColors.primary)),
          ...children,
        ],
      ),
    );
  }
}
