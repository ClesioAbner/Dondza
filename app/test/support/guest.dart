/// Progresso de convidado e relógio fixos, para testes repetíveis.
library;

import 'package:dondza/core/account/account_repository.dart';
import 'package:dondza/core/account/profile.dart';
import 'package:dondza/core/clock.dart';
import 'package:dondza/core/progress/guest_progress.dart';
import 'package:dondza/core/progress/progress_repository.dart';
import 'package:flutter_riverpod/misc.dart';

/// Domingo, 20 de dezembro de 2026, às 10h (a semana começa a 14).
final testNow = DateTime(2026, 12, 20, 10);

/// Substitui o progresso guardado por [progress] (em memória) e o relógio
/// por [now]. Com [profile], a pessoa já tem perfil (senão é convidada).
List<Override> guest({
  GuestProgress progress = const GuestProgress(),
  DateTime? now,
  Profile? profile,
}) {
  final time = now ?? testNow;
  return [
    progressRepositoryProvider.overrideWithValue(
      InMemoryProgressRepository(progress),
    ),
    clockProvider.overrideWithValue(() => time),
    accountRepositoryProvider.overrideWithValue(
      FakeAccountRepository.inMemory(profile),
    ),
  ];
}
