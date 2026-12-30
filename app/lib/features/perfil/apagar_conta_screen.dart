import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/apoio.dart';
import '../../design/design.dart';
import '../conta/apagar_conta.dart';
import '../conta/entrar_outra_vez.dart';
import '../estudo/data/repositorio_estudo.dart';
import '../jogar/data/repositorio_amigos.dart';
import '../progresso/passos_feitos.dart';
import 'data/repositorio_numeros.dart';

/// Apagar a conta (`7-apagar-conta`): o que se perde, numa tabela simples
/// com os números da pessoa (o que for zero não aparece). Pede para entrar
/// outra vez; depois volta à Capa com «A tua conta foi apagada.». Sem
/// rede, não apaga nem finge que apagou.
class EcraApagarConta extends ConsumerStatefulWidget {
  const EcraApagarConta({super.key});

  static const apagada = 'A tua conta foi apagada.';
  static const semRede = 'Sem internet. A conta não foi apagada.';

  @override
  ConsumerState<EcraApagarConta> createState() => _EstadoApagarConta();
}

class _EstadoApagarConta extends ConsumerState<EcraApagarConta> {
  var _aApagar = false;

  Future<void> _apagar() async {
    setState(() => _aApagar = true);
    // Ao terminar a sessão este ecrã sai: guarda já o que falta usar.
    final mensagens = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    try {
      if (!await entrarOutraVez(context, ref)) {
        if (mounted) setState(() => _aApagar = false);
        return;
      }
      await ref.apagarConta();
    } on Object {
      if (mounted) setState(() => _aApagar = false);
      avisarEm(mensagens, EcraApagarConta.semRede);
      return;
    }
    router.go(Rotas.capa);
    avisarEm(mensagens, EcraApagarConta.apagada);
  }

  void _voltar() => context.voltarOuIr(Rotas.privacidade);

  /// Os números da pessoa, sem os que são zero (ou ainda por ler).
  List<LinhaFina> _numeros() {
    int quantos<T>(AsyncValue<List<T>> lista) => lista.value?.length ?? 0;
    final numeros = [
      ('Passos feitos', ref.watch(passosFeitosProvider)),
      (
        'Batalhas ganhas',
        ref.watch(numerosPerfilProvider).value?.batalhasGanhas ?? 0,
      ),
      ('Documentos', quantos(ref.watch(documentosProvider))),
      ('Amigos', quantos(ref.watch(amigosProvider))),
    ];
    return [
      for (final (nome, valor) in numeros)
        if (valor > 0) LinhaFina(nome, valor: '$valor'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final numeros = _numeros();
    return PopScope(
      canPop: !_aApagar,
      child: Scaffold(
        backgroundColor: context.cores.fundo,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Margem.ecra),
                child: Topo(onVoltar: _aApagar ? () {} : _voltar),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    Margem.ecra,
                    36,
                    Margem.ecra,
                    16,
                  ),
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        'Apagar a conta',
                        style: context.letra.tituloAba.copyWith(
                          fontSize: 40,
                          height: 1.1,
                          letterSpacing: -1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Isto não tem volta. Em até '
                      '${PedidosDados.diasParaApagar} dias apagamos o teu '
                      'nome, o teu e-mail, o avatar e tudo o que fizeste:',
                      style: context.letra.corpo.copyWith(
                        fontSize: 17.5,
                        height: 1.5,
                      ),
                    ),
                    if (numeros.isNotEmpty) ...[
                      const SizedBox(height: 32),
                      ListaFina(linhas: numeros),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Margem.ecra,
                  8,
                  Margem.ecra,
                  12,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Botao.perigo(
                      'Apagar a minha conta',
                      onTap: _aApagar ? null : _apagar,
                    ),
                    const SizedBox(height: 8),
                    Botao.texto(
                      'Ficar com a conta',
                      onTap: _aApagar ? null : _voltar,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
