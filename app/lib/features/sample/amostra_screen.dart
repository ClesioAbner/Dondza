import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import 'sections/buttons_section.dart';
import 'sections/feedback_section.dart';
import 'sections/inputs_section.dart';
import 'sections/lesson_section.dart';
import 'sections/trail_jump_section.dart';
import 'sections/trail_section.dart';

/// `/amostra`: todos os componentes da secção 7 do HANDOFF, para comparar
/// com as pranchas `reference/DsComp1` e `DsComp2` e com os ecrãs.
class AmostraScreen extends StatelessWidget {
  const AmostraScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Amostra de componentes', style: DzText.title),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 48),
        children: const [
          ButtonsSection(),
          LessonSection(),
          FeedbackSection(),
          TrailSection(),
          InputsSection(),
          TrailJumpSection(),
        ],
      ),
    );
  }
}
