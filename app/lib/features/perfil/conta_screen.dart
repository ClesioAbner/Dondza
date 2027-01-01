import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/conta/controlador_conta.dart';
import '../../core/conta/forma_entrada.dart';
import '../../core/conta/perfil.dart';
import '../../core/conta/repositorio_conta.dart';
import '../../core/conta/servico_autenticacao.dart';
import '../../core/relogio.dart';
import '../../design/design.dart';
import '../conta/widgets/simbolos_redes.dart';
import '../jogar/data/repositorio_amigos.dart';
import 'acoes_sair.dart';
import 'widgets/foto_perfil.dart';

/// A tua conta (`4-a-tua-conta`): quem é, com que formas entra e os seus
/// dados. «Ligar» junta outra forma de entrar à conta; uma forma ligada
/// desliga-se tocando nela, menos a última, que não se pode desligar.
class EcraConta extends ConsumerWidget {
  const EcraConta({super.key});

  static const _foto = 132.0;

  static const mudarPassword = 'Mudar a password';

  /// O aviso depois de mandar o link da password nova.
  static String linkMandado(String email) =>
      'Mandámos um link para $email. Abre-o para escolher a password nova.';

  /// Manda o link do Firebase para escolher a password nova: a password
  /// nunca se escreve nesta página.
  Future<void> _mudarPassword(
    BuildContext context,
    WidgetRef ref,
    Perfil perfil,
  ) async {
    final email = perfil.email;
    if (email == null) return;
    final mensagens = ScaffoldMessenger.of(context);
    try {
      await ref.read(servicoAutenticacaoProvider).mandarLinkPassword(email);
    } on ErroConta catch (erro) {
      avisarEm(mensagens, erro.texto);
      return;
    } on Object {
      avisarEm(mensagens, const ErroConta(FalhaConta.semInternet).texto);
      return;
    }
    avisarEm(mensagens, linkMandado(email));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perfil = ref.watch(contaProvider).perfil;
    if (perfil == null) return const SizedBox.shrink();
    final bloqueadas = ref.watch(bloqueadasProvider).value?.length;
    final criada = perfil.criadaEm;

    return EcraPasso(
      titulo: 'A tua conta',
      onVoltar: () => context.voltarOuIr(Rotas.definicoes),
      filhos: [
        Center(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              FotoPerfil(perfil: perfil, tamanho: _foto),
              if (perfil.entrada case final entrada?
                  when entrada != FormaEntrada.email)
                Positioned(right: -6, bottom: 4, child: _Selo(forma: entrada)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          perfil.nome,
          textAlign: TextAlign.center,
          style: context.letra.titulo,
        ),
        if (criada != null)
          Text(
            'No Dondza desde ${nomesMeses[criada.month - 1]}',
            textAlign: TextAlign.center,
            style: context.letra.corpo,
          ),
        const SizedBox(height: 24),
        _Formas(perfil: perfil),
        const SizedBox(height: 10),
        Text(
          'Com os dois ligados, não perdes a conta se ficares sem um deles.',
          style: context.letra.corpo,
        ),
        const SizedBox(height: 24),
        GrupoLinhas(
          titulo: 'Os teus dados',
          linhas: [
            if (perfil.formas.contains(FormaEntrada.email))
              LinhaGrupo(
                icone: Icones.chave,
                titulo: EcraConta.mudarPassword,
                onTap: () => _mudarPassword(context, ref, perfil),
              ),
            LinhaGrupo(
              icone: Icones.descarregar,
              titulo: 'Pedir uma cópia',
              onTap: () => context.push(Rotas.osTeusDados),
            ),
            LinhaGrupo(
              icone: Icones.cadeado,
              titulo: 'Pessoas bloqueadas',
              valor: bloqueadas == null || bloqueadas == 0
                  ? null
                  : '$bloqueadas',
              onTap: () => context.push(Rotas.bloqueadas),
            ),
            LinhaGrupo(
              icone: Icones.sair,
              titulo: 'Terminar sessão',
              onTap: () => terminarSessao(context, ref),
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

/// O símbolo da forma desta sessão, num círculo branco ao canto da foto.
class _Selo extends StatelessWidget {
  const _Selo({required this.forma});

  final FormaEntrada forma;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      padding: const EdgeInsets.all(10),
      decoration: const BoxDecoration(
        color: CorExtra.branco,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: CorExtra.sombraImagem, blurRadius: 8)],
      ),
      child: _Simbolo(forma: forma),
    );
  }
}

class _Simbolo extends StatelessWidget {
  const _Simbolo({required this.forma});

  final FormaEntrada forma;

  @override
  Widget build(BuildContext context) => switch (forma) {
    FormaEntrada.google => const SimboloGoogle(),
    FormaEntrada.facebook => const SimboloFacebook(),
    FormaEntrada.email => Icone(Icones.email, cor: context.cores.verde),
  };
}

/// «Como entras»: Google e Facebook (e o e-mail, se foi assim que entrou),
/// com «Ligado» ou «Ligar».
class _Formas extends ConsumerWidget {
  const _Formas({required this.perfil});

  final Perfil perfil;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formas = perfil.formas;
    final mostradas = [
      FormaEntrada.google,
      FormaEntrada.facebook,
      if (formas.contains(FormaEntrada.email)) FormaEntrada.email,
    ];
    return GrupoLinhas(
      titulo: 'Como entras',
      linhas: [
        for (final forma in mostradas)
          _LinhaForma(
            forma: forma,
            email: forma == FormaEntrada.facebook ? null : perfil.email,
            ligada: formas.contains(forma),
            ultima: formas.length == 1 && formas.contains(forma),
            onTap: formas.contains(forma)
                ? () => _desligar(context, ref, forma)
                : () => _ligar(context, ref, forma),
          ),
      ],
    );
  }

  Future<void> _ligar(
    BuildContext context,
    WidgetRef ref,
    FormaEntrada forma,
  ) async {
    final rede = RedeSocial.values.where((r) => r.forma == forma).firstOrNull;
    if (rede == null) return;
    try {
      await ref.read(repositorioContaProvider).ligar(rede);
    } on Object {
      if (context.mounted) {
        avisarFalha(context, 'Não foi possível ligar o ${forma.nome}.');
      }
      return;
    }
    ref
        .read(contaProvider.notifier)
        .actualizar((p) => p.copyWith(ligadas: {...p.ligadas, forma}));
  }

  Future<void> _desligar(
    BuildContext context,
    WidgetRef ref,
    FormaEntrada forma,
  ) async {
    final sim = await confirmarNaFolha(
      context,
      titulo: 'Desligar o ${forma.nome}?',
      texto: 'Deixas de entrar com o ${forma.nome}. Podes ligá-lo outra vez.',
      ficar: 'Ficar ligado',
      sair: 'Desligar',
    );
    if (!sim) return;
    ref.read(contaProvider.notifier).actualizar((p) => p.semForma(forma));
  }
}

/// Uma forma de entrar: o símbolo, o nome (e o e-mail, se está ligada) e
/// «Ligado» ou «Ligar». A última ligada não se toca.
class _LinhaForma extends StatelessWidget {
  const _LinhaForma({
    required this.forma,
    required this.email,
    required this.ligada,
    required this.ultima,
    required this.onTap,
  });

  final FormaEntrada forma;
  final String? email;
  final bool ligada;
  final bool ultima;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;
    final email = ligada ? this.email : null;
    final verde = context.letra.seccao.copyWith(color: cores.verde);
    return Tocavel(
      onTap: ultima ? null : onTap,
      rotulo: ligada
          ? '${forma.nome}, ligado${ultima ? '. É a última forma de entrar: não se pode desligar' : ''}'
          : 'Ligar ${forma.nome}',
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            SizedBox.square(dimension: 24, child: _Simbolo(forma: forma)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(forma.nome, style: context.letra.tituloCartao),
                  if (email != null) Text(email, style: context.letra.corpo),
                ],
              ),
            ),
            if (ligada) ...[
              Icone(Icones.certo, cor: cores.verde, tamanho: 18),
              const SizedBox(width: 4),
              Text('Ligado', style: verde),
            ] else
              Text('Ligar', style: verde),
          ],
        ),
      ),
    );
  }
}
