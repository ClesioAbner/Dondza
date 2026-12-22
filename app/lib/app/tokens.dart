/// Tokens de design da Dondza, transcritos de `dondza-design/tokens.json`.
///
/// Regra do projeto: os ecrãs e componentes usam **só** estes valores.
/// 1 px do design = 1 dp.
library;

import 'package:flutter/animation.dart';

/// Cores (`tokens.json → color`).
abstract final class Cores {
  static const primary = Color(0xFF336A4C);
  static const primaryDark = Color(0xFF245C3F);
  static const onPrimary = Color(0xFFFFFFFF);
  static const secondaryContainer = Color(0xFFD0E8D6);
  static const onSecondaryContainer = Color(0xFF1B3A28);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceContainerLow = Color(0xFFF0F5EE);
  static const surfaceContainer = Color(0xFFE9F0E8);
  static const surfaceContainerHigh = Color(0xFFE2EAE2);
  static const onSurface = Color(0xFF2C352E);
  static const onSurfaceVariant = Color(0xFF58615A);
  static const outline = Color(0xFF747D75);
  static const outlineVariant = Color(0xFFC3CCC4);

  /// Laranja: só em detalhes (XP, sequência, nível Difícil, «A SEGUIR»).
  static const accent = Color(0xFFEA580C);
  static const accentContainer = Color(0xFFFFF7ED);
  static const accentContainerHigh = Color(0xFFFED7AA);
  static const onAccentContainer = Color(0xFF9A3412);

  static const error = Color(0xFFBA1A1A);
  static const errorContainer = Color(0xFFFFEDEA);
  static const success = Color(0xFF336A4C);
  static const successContainer = Color(0xFFE7F5EC);
  static const darkOverlay = Color(0xFF0B1A12);

  // --- Valores que aparecem nos HTML dos ecrãs mas faltam no tokens.json ---
  // Copiados tal e qual dos ecrãs; ver o relatório da Fase 1.

  /// Base 3D dos elementos laranja (T03, X02).
  static const accentDark = Color(0xFFC2410C);

  /// Anel e fundos laranja claros (T03, X02).
  static const accentPale = Color(0xFFFFEDD5);

  /// Cartão «Sequência protegida» (X01).
  static const freezeContainer = Color(0xFFEAF2FB);
  static const freezeOutline = Color(0xFFC9DDF2);
  static const freeze = Color(0xFF2F6FB5);

  /// Fundo escuro por trás da foto da entrada (A06).
  static const photoBackground = Color(0xFF1B231E);

  /// Véu por trás das folhas e diálogos modais: preto a 32 %.
  static const scrim = Color(0x52000000);

  /// Linhas entre itens das listas (E21–E29, R01…).
  static const divider = Color(0xFFDBE5DC);

  /// Texto sobre `errorContainer` (H43).
  static const onErrorContainer = Color(0xFF410002);

  /// Texto secundário sobre o verde do cartão «Batalha» (J01).
  static const onPrimaryMuted = Color(0xFFE3EFE6);

  /// Branco transparente sobre o fundo verde do K03: linhas (30 %), anel do
  /// «VS» (15 %) e etiquetas (12 %).
  static const onPrimaryLine = Color(0x4DFFFFFF);
  static const onPrimaryRing = Color(0x26FFFFFF);
  static const onPrimaryChip = Color(0x1FFFFFFF);

  /// Confetes amarelos da vitória (K05).
  static const confettiAmber = Color(0xFFF59E0B);
}

/// Espaçamento (`tokens.json → spacing`).
abstract final class Espacos {
  static const double base = 4;
  static const double screenPadding = 24;
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Raios (`tokens.json → radius`).
abstract final class Raios {
  static const double s = 8;
  static const double m = 14;
  static const double l = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double sheet = 24;
  static const double pill = 999;
}

/// Tamanhos (`tokens.json → size`).
abstract final class Tamanhos {
  static const double touchMin = 44;
  static const double button = 56;
  static const double answerOption = 58;
  static const double navBar = 80;
  static const Size navIndicator = Size(64, 32);
  static const double mascotInQuestion = 104;
  static const double mascotHero = 150;
  static const double mascotCelebration = 230;
}

/// Movimento (`tokens.json → motion`).
abstract final class Movimento {
  // Durações base.
  static const tap = Duration(milliseconds: 150);
  static const transition = Duration(milliseconds: 300);
  static const celebration = Duration(milliseconds: 600);

  // Curvas.
  static const out = Cubic(0.2, 0.8, 0.2, 1);
  static const spring = Cubic(0.2, 0.9, 0.3, 1.3);
  static const shake = Cubic(0.36, 0.07, 0.19, 0.97);

  // Momentos (`motion.moments`).
  static const feedbackSheet = Duration(milliseconds: 320);
  static const correctIcon = Duration(milliseconds: 400);
  static const correctIconDelay = Duration(milliseconds: 200);
  static const correctOption = Duration(milliseconds: 600);
  static const wrongOption = Duration(milliseconds: 420);
  static const mascotJump = Duration(milliseconds: 700);
  static const mascotJumpDelay = Duration(milliseconds: 100);
  static const mascotTilt = Duration(milliseconds: 700);
  static const mascotTiltDelay = Duration(milliseconds: 150);
  static const heartLost = Duration(milliseconds: 700);
  static const heartLostDelay = Duration(milliseconds: 250);
  static const xpCount = Duration(milliseconds: 1100);
  static const xpCountDelay = Duration(milliseconds: 300);
  static const streakIgnite = Duration(milliseconds: 600);
  static const streakIgniteDelay = Duration(milliseconds: 1200);
  static const currentNodePulse = Duration(milliseconds: 1800);
  static const mascotIdle = Duration(milliseconds: 1600);

  /// Fade curto usado quando o sistema pede movimento reduzido.
  static const reduced = Duration(milliseconds: 150);
}
