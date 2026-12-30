import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import 'data/repositorio_salas.dart';
import 'domain/sala.dart';

/// Entrar numa sala (`6-jogar/7-entrar-numa-sala`): as 6 casas do código,
/// com o teclado de números. Ao 6.º algarismo entra sozinho; se não houver
/// sala ou estiver cheia, as casas ficam vermelhas e o aviso diz porquê.
class EcraEntrarSala extends ConsumerStatefulWidget {
  const EcraEntrarSala({super.key});

  @override
  ConsumerState<EcraEntrarSala> createState() => _EstadoEntrarSala();
}

class _EstadoEntrarSala extends ConsumerState<EcraEntrarSala> {
  final _codigo = TextEditingController();
  String? _erro;
  var _aEntrar = false;

  static const semSala = 'Não há nenhuma sala com este código.';
  static const cheia = 'Esta sala já está cheia.';

  @override
  void initState() {
    super.initState();
    // Escrever outra vez apaga o aviso.
    _codigo.addListener(() {
      if (_erro != null && _codigo.text.length < Sala.algarismos) {
        setState(() => _erro = null);
      }
    });
  }

  @override
  void dispose() {
    _codigo.dispose();
    super.dispose();
  }

  Future<void> _entrar(String codigo) async {
    if (_aEntrar) return;
    setState(() {
      _aEntrar = true;
      _erro = null;
    });
    String? erro;
    try {
      final sala = await ref.read(repositorioSalasProvider).entrar(codigo);
      // Voltar da sala leva a Jogar, não aqui.
      if (mounted) context.pushReplacement(Rotas.sala(sala.codigo));
      return;
    } on SalaNaoEncontrada {
      erro = semSala;
    } on SalaCheia {
      erro = cheia;
    } on Object {
      erro = AvisoErro.semInternet;
    }
    if (!mounted) return;
    setState(() {
      _aEntrar = false;
      _erro = erro;
    });
    // Para escrever outro código por cima.
    _codigo.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _codigo.text.length,
    );
  }

  @override
  Widget build(BuildContext context) {
    final erro = _erro;
    return Scaffold(
      backgroundColor: context.cores.fundo,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Margem.abas),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Topo(
                titulo: 'Entrar numa sala',
                grande: true,
                onVoltar: () => context.voltarOuIr(Rotas.jogar),
              ),
              const SizedBox(height: 10),
              Text(
                'Escreve o código que o teu colega partilhou.',
                style: context.letra.corpo.copyWith(
                  fontSize: 17,
                  color: context.cores.textoSecundario,
                ),
              ),
              const SizedBox(height: 18),
              CampoCodigo(
                controller: _codigo,
                casas: Sala.algarismos,
                errado: erro != null,
                rotulo: 'Código da sala, ${Sala.algarismos} algarismos',
                onCompleto: _entrar,
              ),
              if (erro != null) AvisoErro(erro),
              if (_aEntrar) ...[
                const SizedBox(height: 24),
                const Center(child: ACarregar()),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
