import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../design/design.dart';
import '../conta/acoes_conta.dart';
import '../conta/widgets/folha_conta.dart';
import 'widgets/foto_capa.dart';

/// Capa: três alunos de uniforme numa rua de acácias, a frase e os dois
/// caminhos: «Começar» (o único botão cheio) e «Já tenho conta» (só texto).
/// Sem logo. Os dois abrem a folha de entrar, com Google, Facebook ou o
/// email.
class EcraCapa extends ConsumerWidget {
  const EcraCapa({super.key});

  /// A fotografia (a entrada carrega-a antes de a Capa abrir).
  static String get fotografia => Imagem.caminho(FotoCapa.ficheiro);

  /// A sombra por baixo do texto: a fotografia fica limpa em cima e escurece
  /// a partir do meio, até ao verde-noite onde estão a frase e os botões.
  static const _sombra = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0x330B1A12),
      Color(0x000B1A12),
      Color(0x000B1A12),
      Color(0xCC0B1A12),
      Color(0xFA0B1A12),
    ],
    stops: [0, 0.16, 0.5, 0.66, 0.8],
  );

  static const _atrasoTitulo = Duration(milliseconds: 150);
  static const _atrasoFrase = Duration(milliseconds: 250);
  static const _atrasoComecar = Duration(milliseconds: 350);
  static const _atrasoConta = Duration(milliseconds: 420);

  /// Abre a folha e segue o caminho escolhido.
  Future<void> _entrar(
    BuildContext context,
    WidgetRef ref, {
    bool jaTemConta = false,
  }) async {
    final saida = await abrirFolhaConta(
      context,
      jaTemConta: jaTemConta,
      perguntarRede: ref.perguntarRede,
    );
    if (!context.mounted) return;
    switch (saida) {
      case null:
        return;
      case PeloEmail():
        await context.push(Rotas.email);
      case PelaRede(:final rede, :final perfil):
        ref.seguirRede(context, rede, perfil);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: CorExtra.noite,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const FotoCapa(),
            const DecoratedBox(decoration: BoxDecoration(gradient: _sombra)),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  Margem.ecra,
                  12,
                  Margem.ecra,
                  8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // A Capa não tem logo: a fotografia e o título bastam.
                    const Spacer(),
                    Semantics(
                      header: true,
                      child: Text(
                        'Aprende a jogar,\num pouco por dia.',
                        style: context.letra.pergunta.copyWith(
                          fontSize: 34,
                          height: 1.12,
                          letterSpacing: -0.85,
                          color: CorExtra.branco,
                        ),
                      ),
                    ).entrar(context, atraso: _atrasoTitulo),
                    const SizedBox(height: 12),
                    Text(
                      'Marra sozinho ou desafia a tua turma.',
                      style: context.letra.corpo.copyWith(
                        color: CorExtra.brancoSuave,
                      ),
                    ).entrar(context, atraso: _atrasoFrase),
                    const SizedBox(height: 24),
                    Botao.branco(
                      'Começar',
                      onTap: () => _entrar(context, ref),
                    ).entrar(context, atraso: _atrasoComecar),
                    const SizedBox(height: 6),
                    Botao.textoClaro(
                      'Já tenho conta',
                      onTap: () => _entrar(context, ref, jaTemConta: true),
                    ).entrar(context, atraso: _atrasoConta),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
