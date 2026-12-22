import 'package:flutter/widgets.dart';

import '../../../app/aparencia.dart';

/// Bloco da amostra: rótulo em maiúsculas + componentes com 12 dp entre si.
class SecaoAmostra extends StatelessWidget {
  const SecaoAmostra({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: Espacos.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Espacos.m,
        children: [
          Text(title, style: Tipografia.label.copyWith(color: Cores.primary)),
          ...children,
        ],
      ),
    );
  }
}
