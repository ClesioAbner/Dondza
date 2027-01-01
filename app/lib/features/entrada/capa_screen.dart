import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/conta/repositorio_conta.dart';
import '../../design/design.dart';
import 'widgets/foto_capa.dart';

/// Capa: três alunos de uniforme numa rua de acácias, o nome em cima à
/// esquerda, «Marrar é maningue nice.» e os dois caminhos: «Criar conta»
/// (branco cheio) e «Já tenho conta» (só o contorno). Igual no tema claro e
/// no escuro.
///
/// «Já tenho conta» abre «Edjo, …!» se alguém já terminou a sessão neste
/// telemóvel; senão, Entrar.
class EcraCapa extends ConsumerWidget {
  const EcraCapa({super.key});

  /// A fotografia (a entrada carrega-a antes de a Capa abrir).
  static String get fotografia => Imagem.caminho(FotoCapa.ficheiro);

  /// O verde-noite: em cima a 60% até aos 20% da altura, para o nome se ler;
  /// em baixo começa aos 42% e fica cheio aos 67%.
  static const _sombra = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0x990B1A12),
      Color(0x000B1A12),
      Color(0x000B1A12),
      Color(0xFF0B1A12),
    ],
    stops: [0, 0.2, 0.42, 0.67],
  );

  static const _atrasoNome = Duration(milliseconds: 80);
  static const _atrasoTitulo = Duration(milliseconds: 150);
  static const _atrasoFrase = Duration(milliseconds: 250);
  static const _atrasoCriar = Duration(milliseconds: 350);
  static const _atrasoConta = Duration(milliseconds: 420);

  void _jaTenhoConta(BuildContext context, WidgetRef ref) {
    final ultima = ref.read(repositorioContaProvider).ultima();
    context.push(ultima == null ? Rotas.entrar : Rotas.deNovo);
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
              child: CustomScrollView(
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        Margem.ecra,
                        16,
                        Margem.ecra,
                        8,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: LogoDondza(
                              altura: 26,
                              comIcone: false,
                              cor: CorLogo.branco,
                            ),
                          ).entrar(context, atraso: _atrasoNome),
                          const Spacer(),
                          const SizedBox(height: 24),
                          Semantics(
                            header: true,
                            child: Text(
                              'Marrar é\nmaningue nice.',
                              style: context.letra.pergunta.copyWith(
                                fontSize: 45,
                                height: 47 / 45,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -45 * 0.05,
                                color: CorExtra.branco,
                              ),
                            ),
                          ).entrar(context, atraso: _atrasoTitulo),
                          const SizedBox(height: 12),
                          Text(
                            'Um pouco por dia, com a tua turma.',
                            style: context.letra.corpo.copyWith(
                              fontSize: 18,
                              color: CorExtra.brancoSuave,
                            ),
                          ).entrar(context, atraso: _atrasoFrase),
                          const SizedBox(height: 28),
                          _BotaoCapa(
                            'Criar conta',
                            cheio: true,
                            onTap: () => context.push(Rotas.criarConta),
                          ).entrar(context, atraso: _atrasoCriar),
                          const SizedBox(height: 12),
                          _BotaoCapa(
                            'Já tenho conta',
                            onTap: () => _jaTenhoConta(context, ref),
                          ).entrar(context, atraso: _atrasoConta),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Os dois botões da Capa: «Criar conta» branco cheio, com o texto verde;
/// «Já tenho conta» só com o contorno branco a 50%.
class _BotaoCapa extends StatelessWidget {
  const _BotaoCapa(this.texto, {required this.onTap, this.cheio = false});

  final String texto;
  final VoidCallback onTap;
  final bool cheio;

  static const _contorno = Color(0x80FFFFFF);
  static const _premido = Color(0x1AFFFFFF);

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      child: Builder(
        builder: (context) {
          final premido = Tocavel.premido(context);
          return Container(
            height: Altura.botao,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: cheio
                  ? (premido ? CorExtra.brancoSuave : CorExtra.branco)
                  : (premido ? _premido : null),
              borderRadius: BorderRadius.circular(Raio.botao),
              border: cheio ? null : Border.all(color: _contorno, width: 1.5),
            ),
            child: Text(
              texto,
              style: context.letra.botao.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: cheio ? CoresConta.faixa : CorExtra.branco,
              ),
            ),
          );
        },
      ),
    );
  }
}
