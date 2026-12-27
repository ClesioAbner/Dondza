import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import '../caminho/controlador_caminho.dart';
import 'controlador_duelo.dart';
import 'data/repositorio_duelos.dart';
import 'domain/duelo.dart';

/// Procurar: «A procurar adversário…» enquanto o servidor junta duas
/// pessoas. Encontrou: o Duelo. «Cancelar» volta a Batalhas. Sem rede, o
/// erro com «Tentar outra vez».
class EcraProcurar extends ConsumerStatefulWidget {
  const EcraProcurar({super.key, required this.disciplina, this.contra});

  /// O id da disciplina (`mat`).
  final String disciplina;

  /// Na desforra, o id do adversário.
  final String? contra;

  @override
  ConsumerState<EcraProcurar> createState() => _EstadoProcurar();
}

class _EstadoProcurar extends ConsumerState<EcraProcurar> {
  var _falhou = false;

  /// A procura em curso; ao cancelar, a que chegar já não conta.
  Object? _procura;

  @override
  void initState() {
    super.initState();
    _procurar();
  }

  Future<void> _procurar() async {
    final procura = _procura = Object();
    setState(() => _falhou = false);
    try {
      final adversario = await ref
          .read(repositorioDuelosProvider)
          .procurar(widget.disciplina, contra: widget.contra);
      if (!mounted || procura != _procura) return;
      await ref
          .read(controladorDueloProvider.notifier)
          .comecar(widget.disciplina, adversario);
      if (mounted && procura == _procura) context.go(Rotas.duelo);
    } on Object {
      if (mounted && procura == _procura) setState(() => _falhou = true);
    }
  }

  void _cancelar() {
    _procura = null;
    context.popOrGo(Rotas.batalhas);
  }

  @override
  Widget build(BuildContext context) {
    final nivel = ref.watch(caminhoProvider(widget.disciplina)).nivel;
    return EcraPasso(
      onVoltar: _cancelar,
      filhos: _falhou
          ? [Expanded(child: ErroCarregar(onTentar: _procurar))]
          : [
              const Spacer(),
              const Center(child: _Halo()),
              const SizedBox(height: 32),
              const TituloEcra('A procurar adversário…', centrado: true),
              const SizedBox(height: 10),
              SubtituloEcra(
                '${RegrasDuelo.nomeDe(widget.disciplina)} · ${nivel.label}',
                centrado: true,
              ),
              const Spacer(),
            ],
      rodape: Botao.texto('Cancelar', onTap: _cancelar),
    );
  }
}

/// O círculo branco de 200 com o Dondo a pensar e o halo laranja que se
/// espalha (`halo 1.6s`). Com movimento reduzido fica parado.
class _Halo extends StatefulWidget {
  const _Halo();

  @override
  State<_Halo> createState() => _EstadoHalo();
}

class _EstadoHalo extends State<_Halo> with SingleTickerProviderStateMixin {
  late final _controlador = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  /// O `box-shadow` vai de 0 a 18 e de 50 % a transparente.
  static const _alcance = 18.0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.semMovimento) {
      _controlador.stop();
    } else if (!_controlador.isAnimating) {
      _controlador.repeat();
    }
  }

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'A procurar',
      child: AnimatedBuilder(
        animation: _controlador,
        builder: (context, child) {
          final t = Curves.easeOut.transform(_controlador.value);
          return Container(
            width: 200,
            height: 200,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: CorExtra.branco,
              shape: BoxShape.circle,
              boxShadow: [
                if (_controlador.isAnimating)
                  BoxShadow(
                    color: Cor.laranja.withValues(alpha: 0.5 * (1 - t)),
                    spreadRadius: _alcance * t,
                  ),
              ],
            ),
            child: child,
          );
        },
        child: const Imagem('masc_pensa.png', largura: 150, altura: 150),
      ),
    );
  }
}
