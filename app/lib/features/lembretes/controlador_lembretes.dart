import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/conta/controlador_conta.dart';
import '../../core/relogio.dart';
import '../caminho/passo_em_curso.dart';
import '../disciplinas/data/repositorio_quiz.dart';
import '../inicio/domain/resumo_inicio.dart';
import '../progresso/controlador_registo.dart';
import '../progresso/domain/registo_estudo.dart';
import '../progresso/ritmo_estudo.dart';
import 'domain/agenda_lembretes.dart';
import 'servico_lembretes.dart';

/// Os avisos que devem estar marcados agora ([AgendaLembretes]). Sem
/// sessão, nenhum: terminar sessão apaga os avisos marcados.
final avisosLembretesProvider = Provider<List<AvisoMarcado>>((ref) {
  final perfil = ref.watch(contaProvider).perfil;
  if (perfil == null) return const [];
  final agora = ref.watch(relogioProvider)();
  final hoje = diaDe(agora);
  final deHoje = ref
      .watch(registoProvider)
      .where((d) => diaDe(d.dia) == hoje)
      .firstOrNull;
  final idDisciplina = deHoje?.disciplinas.keys.lastOrNull;
  final disciplina = idDisciplina == null
      ? null
      : ref
            .watch(disciplinasProvider)
            .value
            ?.where((d) => d.id == idDisciplina)
            .firstOrNull
            ?.nome;
  return AgendaLembretes.proximos(perfil.lembretes, (
    nome: perfil.primeiroNome,
    meta: perfil.metaDiaria,
    feitasHoje: deHoje?.respostas ?? 0,
    disciplina: disciplina,
    segundosPorPergunta: ref.watch(segundosPorPerguntaProvider),
  ), agora: agora);
});

/// Mantém os avisos do telemóvel em dia: refaz a conta a cada resposta
/// (acabar um quiz), quando muda o perfil e ao abrir ou fechar a app. Ao
/// abrir por «Marrar agora», leva ao passo actual.
class SincroniaLembretes {
  SincroniaLembretes(this._ref, {required this.abrir});

  final WidgetRef _ref;

  /// Abre uma rota (o passo actual).
  final void Function(String rota) abrir;

  AppLifecycleListener? _vida;
  ProviderSubscription<List<AvisoMarcado>>? _escuta;
  List<AvisoMarcado>? _marcados;

  void iniciar() {
    _escuta = _ref.listenManual(
      avisosLembretesProvider,
      (_, avisos) => _marcar(avisos),
      fireImmediately: true,
    );
    _vida = AppLifecycleListener(
      onResume: () {
        _ref.invalidate(avisosLembretesProvider);
        _verAbertura();
      },
      onPause: () => _ref.invalidate(avisosLembretesProvider),
    );
    _verAbertura();
  }

  void dispose() {
    _vida?.dispose();
    _escuta?.close();
  }

  Future<void> _marcar(List<AvisoMarcado> avisos) async {
    if (listEquals(avisos, _marcados)) return;
    _marcados = avisos;
    await semFalhar(() => _ref.read(servicoLembretesProvider).marcar(avisos));
  }

  Future<void> _verAbertura() async {
    final porAviso =
        await semFalhar(_ref.read(servicoLembretesProvider).abriuPorAviso) ??
        false;
    if (!porAviso || _ref.read(contaProvider).perfil == null) return;
    final disciplina =
        ultimaDisciplina(_ref.read(registoProvider)) ?? ResumoInicio.primeira;
    abrir(_ref.passoEmCurso(disciplina));
  }
}
