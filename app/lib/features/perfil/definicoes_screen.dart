import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/conta/controlador_conta.dart';
import '../../core/definicoes/repositorio_definicoes.dart';
import '../../core/partilha.dart';
import '../../design/design.dart';
import 'acoes_sair.dart';
import 'data/repositorio_mensagens.dart';
import 'widgets/folha_mensagem.dart';

import 'widgets/grupo_tema.dart';

/// Definições (`1-definicoes`), em grupos de um só cartão: «Tema»
/// (claro, escuro ou automático, aplicado logo e guardado), «Marrar» (a
/// meta diária e «Lembretes e avisos», cada um na sua página), «Conta» (a
/// tua conta, privacidade) e, a pedido do utilizador, «Ajuda» e «Sobre».
/// Em baixo, terminar sessão (com confirmação) e apagar a conta.
class EcraDefinicoes extends ConsumerStatefulWidget {
  const EcraDefinicoes({super.key});

  @override
  ConsumerState<EcraDefinicoes> createState() => _EstadoDefinicoes();
}

class _EstadoDefinicoes extends ConsumerState<EcraDefinicoes> {
  /// O espaço entre os grupos.
  static const _entreGrupos = 18.0;

  /// O `--d` de cada grupo que entra a subir.
  static const _atraso = Duration(milliseconds: 60);

  @override
  Widget build(BuildContext context) {
    final perfil = ref.watch(contaProvider).perfil;
    if (perfil == null) return const SizedBox.shrink();
    final tema = ref.watch(definicoesProvider.select((d) => d.tema));

    return EcraPasso(
      titulo: 'Definições',
      onVoltar: () => context.voltarOuIr(Rotas.perfil),
      filhos: [
        const SizedBox(height: 8),
        GrupoTema(
          tema: tema,
          onEscolher: (escolha) => ref
              .read(definicoesProvider.notifier)
              .actualizar((d) => d.copyWith(tema: escolha)),
        ).entrar(context),
        const SizedBox(height: _entreGrupos),
        GrupoLinhas(
          titulo: 'Marrar',
          linhas: [
            LinhaGrupo(
              icone: Icones.alvo,
              titulo: 'Meta diária',
              valor: '${perfil.metaDiaria} perguntas',
              onTap: () => context.push(Rotas.metaDiaria),
            ),
            LinhaGrupo(
              icone: Icones.sino,
              titulo: 'Lembretes e avisos',
              subtitulo: perfil.lembretes.resumo,
              onTap: () => context.push(Rotas.lembretes),
            ),
          ],
        ).entrar(context, atraso: _atraso),
        const SizedBox(height: _entreGrupos),
        GrupoLinhas(
          titulo: 'Conta',
          linhas: [
            LinhaGrupo(
              icone: Icones.perfil,
              titulo: 'A tua conta',
              valor: perfil.entrada?.nome,
              onTap: () => context.push(Rotas.conta),
            ),
            LinhaGrupo(
              icone: Icones.cadeado,
              titulo: 'Privacidade e termos',
              onTap: () => context.push(Rotas.privacidade),
            ),
          ],
        ).entrar(context, atraso: _atraso * 2),
        const SizedBox(height: _entreGrupos),
        GrupoLinhas(
          titulo: 'Ajuda',
          linhas: [
            LinhaGrupo(
              icone: Icones.bandeira,
              titulo: 'Reportar um problema',
              onTap: () => _escrever(TipoMensagem.problema),
            ),
            LinhaGrupo(
              icone: Icones.lampada,
              titulo: 'Dar uma sugestão',
              onTap: () => _escrever(TipoMensagem.sugestao),
            ),
          ],
        ).entrar(context, atraso: _atraso * 3),
        const SizedBox(height: _entreGrupos),
        GrupoLinhas(
          titulo: 'Sobre',
          linhas: [
            LinhaGrupo(
              icone: Icones.enviar,
              titulo: 'Partilhar a app',
              onTap: () => _abrir(
                () => ref.read(partilhaProvider).partilhar(Partilha.convite),
                falha: 'Não foi possível partilhar.',
              ),
            ),
            LinhaGrupo(
              icone: Icones.estrela,
              titulo: 'Avaliar a app',
              onTap: () => _abrir(
                ref.read(partilhaProvider).abrirLoja,
                falha: 'Não foi possível abrir a Play Store.',
              ),
            ),
          ],
        ).entrar(context, atraso: _atraso * 4),
        const SizedBox(height: 8),
        const Spacer(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Botao.texto(
                'Terminar sessão',
                onTap: () => terminarSessao(context, ref),
              ),
            ),
            Flexible(
              child: Botao.textoPerigo(
                'Apagar conta',
                onTap: () => context.push(Rotas.apagarConta),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// «Reportar um problema» e «Dar uma sugestão»: a folha para escrever e,
  /// depois de enviar, o obrigado.
  Future<void> _escrever(TipoMensagem tipo) async {
    final enviou = await abrirFolhaMensagem(context, tipo);
    if (enviou != true || !mounted) return;
    avisarFalha(context, 'Obrigado! Recebemos a tua mensagem.');
  }

  /// Abre outra app (a partilha, a Play Store); se falhar, diz [falha].
  Future<void> _abrir(
    Future<void> Function() accao, {
    required String falha,
  }) async {
    try {
      await accao();
    } on Object {
      if (mounted) avisarFalha(context, falha);
    }
  }
}
