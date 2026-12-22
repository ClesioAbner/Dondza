import 'package:material_ui/material_ui.dart';

import '../../../app/aparencia.dart';

/// «Ao continuar aceitas os Termos e a Política de privacidade.» (11 dp).
class NotaTermos extends StatelessWidget {
  const NotaTermos({super.key});

  @override
  Widget build(BuildContext context) {
    const underline = TextStyle(decoration: TextDecoration.underline);
    return Text.rich(
      textAlign: TextAlign.center,
      style: Tipografia.bodySmall.copyWith(
        fontSize: 11,
        height: 1.5,
        color: Cores.onSurfaceVariant,
      ),
      const TextSpan(
        children: [
          TextSpan(text: 'Ao continuar aceitas os '),
          TextSpan(text: 'Termos', style: underline),
          TextSpan(text: ' e a '),
          TextSpan(text: 'Política de privacidade', style: underline),
          TextSpan(text: '.'),
        ],
      ),
    );
  }
}
