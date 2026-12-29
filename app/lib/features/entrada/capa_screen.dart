import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/account/repositorio_conta.dart';
import '../../design/design.dart';
import '../conta/acoes_conta.dart';
import '../conta/widgets/folha_conta.dart';

/// Capa: três alunos de uniforme numa rua de acácias, o nome, a frase e os
/// dois caminhos: «Começar» e «Já tenho conta». Os dois abrem a folha de
/// entrar, com Google, Facebook ou o email.
class EcraCapa extends ConsumerWidget {
  const EcraCapa({super.key});

  /// A sombra por baixo do texto: a fotografia fica limpa em cima e escurece
  /// a partir do meio, até ao verde-noite onde estão a frase e os botões.
  /// Quanto a fotografia sobe, em fracção da altura do ecrã.
  static const _subida = 0.19;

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
    final escolha = await abrirFolhaConta(context, jaTemConta: jaTemConta);
    if (escolha == null || !context.mounted) return;
    switch (escolha) {
      case EscolhaConta.google:
        await ref.entrarComRede(context, RedeSocial.google);
      case EscolhaConta.facebook:
        await ref.entrarComRede(context, RedeSocial.facebook);
      case EscolhaConta.email:
        await context.push(Rotas.email);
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
            Semantics(
              image: true,
              label: 'Três alunos de uniforme numa rua de acácias',
              // Sobe um quinto, como na referência: os alunos ficam a meio
              // e por baixo deles só a sombra, onde está o texto.
              child: const FractionalTranslation(
                translation: Offset(0, -_subida),
                child: Imagem(
                  'capa_acacias.jpg',
                  ajuste: BoxFit.cover,
                  reduzir: true,
                ),
              ),
            ),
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
                    const Row(
                      children: [
                        IconeDondza(),
                        SizedBox(width: 12),
                        PalavraDondza(),
                      ],
                    ).entrar(context),
                    const Spacer(),
                    Semantics(
                      header: true,
                      child: Text(
                        'Aprende a jogar,\num pouco por dia.',
                        style: Letra.pergunta.copyWith(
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
                      style: Letra.corpo.copyWith(color: CorExtra.brancoSuave),
                    ).entrar(context, atraso: _atrasoFrase),
                    const SizedBox(height: 24),
                    Botao.branco(
                      'Começar',
                      onTap: () => _entrar(context, ref),
                    ).entrar(context, atraso: _atrasoComecar),
                    const SizedBox(height: 10),
                    Botao.contornoClaro(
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
