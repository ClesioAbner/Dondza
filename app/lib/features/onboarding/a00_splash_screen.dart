import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/widgets/widgets.dart';

/// A00 · Splash: logótipo com os degraus a subir e o indicador de carga.
/// Avança sozinho ou com um toque para a capa (A06 Entrada).
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  /// Tempo no ecrã: o suficiente para os degraus do logótipo subirem.
  static const duration = Duration(milliseconds: 1800);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(SplashScreen.duration, _continue);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _continue() {
    _timer?.cancel();
    if (!mounted) return;
    context.go(AppRoutes.entrada);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Semantics(
        button: true,
        label: 'Continuar',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _continue,
          child: const Stack(
            children: [
              // Como no design: o bloco começa 322 dp abaixo da barra de estado.
              SafeArea(
                child: Padding(
                  padding: EdgeInsets.only(top: 322),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: _LogoAndName(),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 80,
                child: Center(child: DzSpinner()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Logótipo de 88 dp e o nome «Dondza» 30/600.
class _LogoAndName extends StatelessWidget {
  const _LogoAndName();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 14,
      children: [
        const DondzaLogo(size: 88, animated: true),
        Text(
          'Dondza',
          style: DzText.headline.copyWith(
            fontSize: 30,
            height: 1.2,
            letterSpacing: -0.6,
          ),
        ),
      ],
    );
  }
}
