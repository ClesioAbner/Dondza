import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/apoio.dart';
import '../../core/conta/controlador_conta.dart';
import '../../design/design.dart';
import '../conta/apagar_conta.dart';
import '../conta/entrar_outra_vez.dart';
import '../estudo/data/repositorio_estudo.dart';
import '../jogar/data/repositorio_amigos.dart';
import '../progresso/passos_feitos.dart';
import 'data/repositorio_numeros.dart';
import 'widgets/foto_perfil.dart';
import 'widgets/grelha_numeros.dart';

/// Apagar a conta (`7-apagar-conta`): o avatar, o que se perde em
/// cartões com os números da pessoa (o que for zero não aparece) e «Antes
/// de apagares» (guardar uma cópia, desligar os lembretes). Pede para
/// entrar outra vez e confirmar; depois volta à Capa com «A tua conta foi
/// apagada.». Sem rede, não apaga nem finge que apagou.
class EcraApagarConta extends ConsumerStatefulWidget {
  const EcraApagarConta({super.key});

  static const apagada = 'A tua conta foi apagada.';
  static const semRede = 'Sem internet. A conta não foi apagada.';
  static const confirmar = 'Apagar mesmo a conta?';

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
      if (!await entrarOutraVez(context, ref) ||
          !mounted ||
          !await confirmarNaFolha(
            context,
            titulo: EcraApagarConta.confirmar,
            texto: 'Perdes os passos, as batalhas e os amigos.',
            ficar: 'Ficar com a conta',
            sair: 'Apagar',
            sairApaga: true,
          )) {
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
  List<(int, String)> _numeros() {
    int quantos<T>(AsyncValue<List<T>> lista) => lista.value?.length ?? 0;
    final numeros = [
      (ref.watch(passosFeitosProvider), 'passos feitos', 'passo feito'),
      (
        ref.watch(numerosPerfilProvider).value?.batalhasGanhas ?? 0,
        'batalhas ganhas',
        'batalha ganha',
      ),
      (quantos(ref.watch(documentosProvider)), 'documentos', 'documento'),
      (quantos(ref.watch(amigosProvider)), 'amigos', 'amigo'),
    ];
    return [
      for (final (valor, varios, um) in numeros)
        if (valor > 0) (valor, valor == 1 ? um : varios),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final numeros = _numeros();
    final perfil = ref.watch(contaProvider).perfil;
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
                    16,
                    Margem.ecra,
                    16,
                  ),
                  children: [
                    Row(
                      children: [
                        if (perfil != null) ...[
                          FotoPerfil(perfil: perfil, tamanho: 64),
                          const SizedBox(width: 16),
                        ],
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              'Apagar a conta',
                              style: context.letra.tituloAba.copyWith(
                                fontSize: 34,
                                height: 1.1,
                                letterSpacing: -1,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      numeros.isEmpty
                          ? 'Isto não tem volta.'
                          : 'Isto não tem volta. Perdes tudo o que fizeste:',
                      style: context.letra.corpo.copyWith(fontSize: 17),
                    ),
                    if (numeros.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      GrelhaNumeros(numeros),
                    ],
                    const SizedBox(height: 28),
                    GrupoLinhas(
                      titulo: 'Antes de apagares',
                      linhas: [
                        LinhaGrupo(
                          icone: Icones.descarregar,
                          titulo: 'Guardar uma cópia',
                          subtitulo: 'Recebes tudo por e-mail',
                          onTap: () => context.push(Rotas.osTeusDados),
                        ),
                        LinhaGrupo(
                          icone: Icones.sino,
                          titulo: 'Só queres sossego?',
                          subtitulo: 'Desliga os lembretes',
                          onTap: () => context.push(Rotas.lembretes),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        'Os teus dados saem dos nossos servidores em até '
                        '${PedidosDados.diasParaApagar} dias.',
                        style: context.letra.corpo.copyWith(fontSize: 16),
                      ),
                    ),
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
