import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../app/rotas.dart';
import '../../core/imagens.dart';
import '../../core/widgets/componentes.dart';
import 'widgets/fundo_foto.dart';

/// A06 · Entrada: foto de fundo, a promessa e «Começar».
/// É a capa de quem ainda não entrou. «Começar» abre o A05, onde se entra
/// ou cria conta (Google, Facebook ou o número com código SMS).
class EcraEntrada extends StatelessWidget {
  const EcraEntrada({super.key});

  @override
  Widget build(BuildContext context) {
    final bottom = math.max(
      Espacos.xl,
      MediaQuery.viewPaddingOf(context).bottom + Espacos.s,
    );

    return AnnotatedRegion(
      // Ícones da barra de estado em branco, por cima da foto.
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Cores.photoBackground,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const FundoFoto(
              image: Imagens.splashPhoto,
              // `object-position: 50% 22%`
              alignment: Alignment(0, -0.56),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(24, 16, 24, bottom),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _Marca(),
                    const Spacer(),
                    const _Promessa(),
                    const SizedBox(height: Espacos.xxl),
                    // Um só caminho: entrar ou criar conta é o mesmo (A05).
                    Botao(
                      label: 'Começar',
                      variant: TipoBotao.white,
                      onPressed: () => context.push(Rotas.entrar),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Logótipo de 26 dp com o nome «Dondza» 19/500 em branco.
class _Marca extends StatelessWidget {
  const _Marca();

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 10,
      children: [
        const LogoDondza(size: 26, barColor: Cores.accent),
        Text(
          'Dondza',
          style: Tipografia.title.copyWith(
            fontSize: 19,
            fontWeight: FontWeight.w500,
            letterSpacing: 0,
            color: Cores.onPrimary,
          ),
        ),
      ],
    );
  }
}

/// Título 32/600 e a nota «Cria a tua conta grátis e começa já.».
class _Promessa extends StatelessWidget {
  const _Promessa();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Aprende a jogar,\num pouco por dia.',
            style: Tipografia.display.copyWith(
              fontSize: 32,
              height: 1.1,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.64,
              color: Cores.onPrimary,
            ),
          ),
        ),
        Text(
          'Cria a tua conta grátis e começa já.',
          style: Tipografia.body.copyWith(
            fontSize: 15,
            height: 1.5,
            color: Cores.onPrimary.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }
}
