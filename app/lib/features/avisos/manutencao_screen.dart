import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/relogio.dart';
import '../../design/design.dart';
import '../caminho/passo_em_curso.dart';
import '../inicio/domain/resumo_inicio.dart';
import '../lembretes/servico_lembretes.dart';
import '../progresso/controlador_registo.dart';
import '../progresso/domain/registo_estudo.dart';
import 'controlador_avisos.dart';
import 'data/repositorio_estado.dart';

/// «Estamos a arrumar a casa» (`2-manutencao`): o servidor está em
/// manutenção. Com \`voltaEm\` no futuro, o quadro diz a hora; sem ela,
/// «Voltamos já». Pergunta de minuto a minuto e ao voltar à app, e fecha-se
/// sozinha quando o servidor volta.
class EcraManutencao extends ConsumerStatefulWidget {
  const EcraManutencao({super.key});

  static const titulo = 'Estamos a arrumar a casa';

  /// De quanto em quanto tempo pergunta se o servidor voltou.
  static const intervalo = Duration(seconds: 60);

  @override
  ConsumerState<EcraManutencao> createState() => _EstadoManutencao();
}

class _EstadoManutencao extends ConsumerState<EcraManutencao> {
  late final Timer _relogio = Timer.periodic(
    EcraManutencao.intervalo,
    (_) => _verificar(),
  );
  late final _ciclo = AppLifecycleListener(onResume: _verificar);
  var _avisado = false;

  @override
  void initState() {
    super.initState();
    _relogio;
    _ciclo;
  }

  @override
  void dispose() {
    _relogio.cancel();
    _ciclo.dispose();
    super.dispose();
  }

  void _verificar() =>
      unawaited(ref.read(manutencaoProvider.notifier).verificar());

  void _fechar() {
    if (!mounted) return;
    context.canPop() ? context.pop() : context.go(Rotas.inicio);
  }

  void _marrar() {
    final disciplina =
        ultimaDisciplina(ref.read(registoProvider)) ?? ResumoInicio.primeira;
    context.go(ref.passoEmCurso(disciplina));
  }

  Future<void> _avisarQuandoVoltar() async {
    setState(() => _avisado = true);
    await ref.read(topicoVoltamosProvider).subscrever();
    await ref.read(repositorioAvisosProvider).marcarEspera(true);
    if (mounted) avisarFalha(context, 'Avisamos-te quando voltarmos.');
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(manutencaoProvider, (_, emManutencao) {
      if (!emManutencao) _fechar();
    });
    final regresso = ref
        .watch(estadoServicoProvider)
        .regresso(ref.watch(relogioProvider)());
    final avisosLigados =
        ref.watch(permissaoNotificacoesProvider).value ?? false;
    return PopScope(
      canPop: false,
      child: PaginaAviso(
        filhos: [
          const SizedBox(height: 40),
          const TituloAviso(EcraManutencao.titulo),
          const SizedBox(height: 24),
          QuadroEscola(
            giz: true,
            descricao: regresso == null
                ? 'Voltamos já. O teu progresso está guardado.'
                : 'Voltamos ${regresso.quando} às ${regresso.hora}. '
                      'O teu progresso está guardado.',
            desenho: _Quadro(
              cima: regresso == null
                  ? 'Pedimos desculpa'
                  : 'Voltamos ${regresso.quando} às',
              grande: regresso?.hora ?? 'Voltamos já',
            ),
          ),
          const SizedBox(height: 24),
          const _DondoEspera(),
        ],
        principal: Botao('Marrar sem internet', onTap: _marrar),
        segundo: avisosLigados && !_avisado
            ? Botao.texto('Avisa-me quando voltar', onTap: _avisarQuandoVoltar)
            : null,
      ),
    );
  }
}

/// O que está escrito no quadro, a giz.
class _Quadro extends StatelessWidget {
  const _Quadro({required this.cima, required this.grande});

  final String cima;
  final String grande;

  @override
  Widget build(BuildContext context) {
    final estilo = context.letra.titulo.copyWith(
      fontWeight: FontWeight.w800,
      height: 1.1,
    );
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              cima,
              style: estilo.copyWith(fontSize: 22, color: CorExtra.gizVerde),
            ),
            Text(
              grande,
              style: estilo.copyWith(
                fontSize: 80,
                fontWeight: FontWeight.w900,
                letterSpacing: -2,
                color: Cor.giz,
              ),
            ),
            const SizedBox(height: 10),
            const _TracoGiz(),
            const SizedBox(height: 12),
            Text(
              'O teu progresso está guardado',
              style: estilo.copyWith(fontSize: 22, color: CorExtra.gizLaranja),
            ),
          ],
        ),
      ),
    );
  }
}

/// A linha tracejada a giz por baixo da hora.
class _TracoGiz extends StatelessWidget {
  const _TracoGiz();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 16; i++)
          Container(
            width: 10,
            height: 3,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: CorExtra.gizVerde,
              borderRadius: BorderRadius.circular(Raio.pilula),
            ),
          ),
      ],
    );
  }
}

/// O Dondo a ler, com o balão «Enquanto esperas…».
class _DondoEspera extends StatelessWidget {
  const _DondoEspera();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ExcludeSemantics(
          child: Imagem(PoseDondo.le.imagem, largura: 130, altura: 150),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: BalaoFala(
            'Enquanto esperas, marra os passos que já tens no telemóvel.',
          ),
        ),
      ],
    );
  }
}
