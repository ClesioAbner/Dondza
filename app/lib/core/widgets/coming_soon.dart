import 'package:material_ui/material_ui.dart';

/// Aviso para funcionalidades que ainda não existem nesta fase
/// (ex.: criar perfil, entrar, pedir uma vida a um amigo).
void showComingSoon(BuildContext context) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(const SnackBar(content: Text('Disponível em breve')));
}
