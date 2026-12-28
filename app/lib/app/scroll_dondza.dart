import 'package:material_ui/material_ui.dart';

/// O scroll de toda a app: pára no fim, sem esticar.
///
/// No Android 12 ou mais recente o Flutter estica o conteúdo quando se
/// puxa para lá do fim (o «stretch» do Material 3). Nos ecrãs da Dondza,
/// com fotografias e mapas, isso parece um defeito; aqui o fim é firme.
class ScrollDondza extends MaterialScrollBehavior {
  const ScrollDondza();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const ClampingScrollPhysics();
}
