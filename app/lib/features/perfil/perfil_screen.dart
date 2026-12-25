import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/account/controlador_conta.dart';
import '../../core/account/perfil.dart';
import '../../design/design.dart';
import 'data/repositorio_numeros.dart';
import 'domain/numeros_perfil.dart';
import 'widgets/foto_perfil.dart';

/// Perfil: a raiz da aba Perfil. O topo verde com a fotografia, os números
/// (dias seguidos, XP, liga), as medalhas e as ligações para a Liga e o
/// Relatório do dia. Enquanto os números chegam, o SkPerfil.
///
/// As medalhas e a liga ainda abrem os ecrãs antigos (o fluxo novo não os
/// redesenhou).
class EcraPerfil extends ConsumerWidget {
  const EcraPerfil({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perfil = ref.watch(contaProvider).profile;
    // Sem sessão, o router já está a levar para a Capa.
    if (perfil == null) return const SizedBox.shrink();
    return switch (ref.watch(numerosPerfilProvider)) {
      AsyncData(:final value) => _Conteudo(perfil: perfil, numeros: value),
      AsyncError() => SafeArea(
        child: ErroCarregar(
          onTentar: () => ref.invalidate(numerosPerfilProvider),
        ),
      ),
      _ => const _Esqueleto(),
    };
  }
}

class _Conteudo extends StatelessWidget {
  const _Conteudo({required this.perfil, required this.numeros});

  final Perfil perfil;
  final NumerosPerfil numeros;

  /// O cartão dos números sobe 28 para dentro do topo verde.
  static const _sobreposicao = 28.0;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Topo(perfil),
            Transform.translate(
              offset: const Offset(0, -_sobreposicao),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Margem.abas),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Numeros(numeros).entrar(context, atraso: _atraso(0.1)),
                    const SizedBox(height: 12),
                    Botao.linha(
                      'Editar perfil',
                      onTap: () => context.push(Rotas.editarPerfil),
                    ),
                    const SizedBox(height: 12),
                    _Medalhas(numeros.medalhas)
                        .entrar(context, atraso: _atraso(0.16)),
                    const SizedBox(height: 10),
                    CartaoLinha(
                      titulo: 'Liga',
                      detalhe: numeros.textoLiga,
                      espacoDetalhe: 2,
                      seta: true,
                      tamanhoSeta: 18,
                      alturaMinima: 56,
                      onTap: () => context.push(Rotas.liga),
                    ).entrar(context, atraso: _atraso(0.2)),
                    const SizedBox(height: 10),
                    CartaoLinha(
                      titulo: 'Relatório do dia',
                      detalhe: 'Resumo e dicas',
                      espacoDetalhe: 2,
                      seta: true,
                      tamanhoSeta: 18,
                      alturaMinima: 56,
                      onTap: () => context.push(Rotas.relatorio),
                    ).entrar(context, atraso: _atraso(0.24)),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// O `--d` dos HTML, em segundos.
  static Duration _atraso(double segundos) =>
      Duration(milliseconds: (segundos * 1000).round());
}

/// O topo verde de cantos redondos em baixo: «Perfil», as Definições, a
/// fotografia, o nome, a classe, a cidade e a escola.
class _Topo extends StatelessWidget {
  const _Topo(this.perfil);

  final Perfil perfil;

  /// O espaço por baixo, onde entra o cartão dos números.
  static const _fundo = 40.0;

  @override
  Widget build(BuildContext context) {
    final branco = Letra.botao.copyWith(color: CorExtra.branco);
    return Container(
      padding: const EdgeInsets.only(bottom: _fundo),
      decoration: const BoxDecoration(
        color: Cor.verde,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(Raio.cartaoGrande),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Margem.abas),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        'Perfil',
                        style: branco.copyWith(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  Tocavel(
                    onTap: () => context.push(Rotas.definicoes),
                    rotulo: 'Definições',
                    child: const SizedBox.square(
                      dimension: Altura.toque,
                      child: Center(
                        child: Icone(
                          Icones.definicoes,
                          cor: CorExtra.branco,
                          tamanho: 24,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
              child: Row(
                children: [
                  FotoPerfil(
                    perfil: perfil,
                    tamanho: 80,
                    anel: 3,
                    corAnel: CorExtra.branco,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(perfil.name, style: branco.copyWith(fontSize: 20)),
                        const SizedBox(height: 2),
                        Text(
                          _detalhe(perfil),
                          style: Letra.apoio.copyWith(
                            color: CorExtra.verdeClaro,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ).entrar(context),
          ],
        ),
      ),
    );
  }

  /// «10ª classe · Maputo» e, por baixo, «E. S. Josina Machel».
  static String _detalhe(Perfil perfil) {
    final primeira = [?perfil.grade, ?(perfil.city ?? perfil.province)];
    final escola = perfil.school;
    return [
      if (primeira.isNotEmpty) primeira.join(' · '),
      if (escola != null) escolaCurta(escola),
    ].join('\n');
  }
}

/// «Escola Secundária Josina Machel» → «E. S. Josina Machel», para caber
/// no topo do Perfil.
String escolaCurta(String escola) => escola
    .replaceFirst(RegExp(r'^Escola Secundária\s+'), 'E. S. ')
    .replaceFirst(RegExp(r'^Escola Primária\s+'), 'E. P. ')
    .replaceFirst(RegExp(r'^Escola Básica\s+'), 'E. B. ');

/// Dias seguidos, XP e o lugar na liga.
class _Numeros extends StatelessWidget {
  const _Numeros(this.numeros);

  final NumerosPerfil numeros;

  @override
  Widget build(BuildContext context) {
    return Cartao(
      sombra: Sombra.suave,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      child: Row(
        children: [
          _Numero('${numeros.diasSeguidos}', numeros.rotuloDias),
          _Numero('${numeros.xp}', 'XP'),
          _Numero(numeros.textoLugar, 'na liga'),
        ],
      ),
    );
  }
}

class _Numero extends StatelessWidget {
  const _Numero(this.valor, this.rotulo);

  final String valor;
  final String rotulo;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: MergeSemantics(
        child: Column(
          children: [
            Text(valor, style: Letra.botao.copyWith(fontSize: 20)),
            Text(
              rotulo,
              textAlign: TextAlign.center,
              // 12, mas com a linha de um texto de 16 (como no HTML).
              style: Letra.legenda,
            ),
          ],
        ),
      ),
    );
  }
}

/// «Medalhas» com «Ver todas» e as 4 últimas ganhas.
class _Medalhas extends StatelessWidget {
  const _Medalhas(this.medalhas);

  final List<MedalhaGanha> medalhas;

  static const _mostradas = 4;
  static const _imagem = 52.0;

  @override
  Widget build(BuildContext context) {
    final titulo = Letra.botao.copyWith(fontSize: 14);
    final conteudo = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Semantics(header: true, child: Text('Medalhas', style: titulo)),
              ExcludeSemantics(
                child: Text(
                  'Ver todas',
                  style: titulo.copyWith(color: Cor.verdeEscuro),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, medalha) in medalhas.take(_mostradas).indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    children: [
                      Imagem(medalha.imagem, largura: _imagem, altura: _imagem),
                      const SizedBox(height: 4),
                      Text(
                        medalha.nome,
                        textAlign: TextAlign.center,
                        style: Letra.pequena.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
    return Cartao(
      sombra: Sombra.suave,
      child: Stack(
        children: [
          conteudo,
          // «Ver todas» é só texto no desenho; o toque ocupa o canto todo
          // (44 de altura), para ser fácil de acertar.
          Positioned(
            top: 0,
            right: 0,
            width: _larguraToque,
            height: 44,
            child: Tocavel(
              onTap: () => context.push(Rotas.medalhas),
              rotulo: 'Ver todas as medalhas',
              child: const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }

  static const _larguraToque = 96.0;
}

/// SkPerfil: os blocos do Perfil enquanto os números chegam.
class _Esqueleto extends StatelessWidget {
  const _Esqueleto();

  /// Altura e raio de cada bloco, de cima para baixo.
  static const _blocos = [
    (132.0, Raio.cartaoFoto),
    (76.0, Raio.cartao),
    (48.0, Raio.campo),
    (130.0, Raio.cartao),
    (56.0, Raio.cartao),
    (56.0, Raio.cartao),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Semantics(
        label: 'A carregar',
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Margem.abas,
            vertical: 8,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, (altura, raio)) in _blocos.indexed) ...[
                if (i > 0) const SizedBox(height: 14),
                Esqueleto(altura: altura, raio: raio),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
