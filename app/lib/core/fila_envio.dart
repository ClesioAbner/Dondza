import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Quantos resultados ainda não chegaram ao servidor (respostas feitas sem
/// rede, que seguem sozinhas quando a rede voltar). «Terminar sessão» avisa
/// e «Sem internet» mostra o cartão laranja só quando há algum.
///
/// Até haver servidor, nada fica por enviar.
final resultadosPorEnviarProvider = Provider<int>((_) => 0);
