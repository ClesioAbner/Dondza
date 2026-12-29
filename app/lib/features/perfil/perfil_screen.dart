import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/account/controlador_conta.dart';
import '../../core/account/objectivo.dart';
import '../../core/account/perfil.dart';
import '../../design/design.dart';
import 'data/repositorio_numeros.dart';
import 'domain/numeros_perfil.dart';
import 'widgets/foto_perfil.dart';
import 'widgets/grelha_medalhas.dart';
import 'widgets/pedir_classe.dart';

/// Perfil: a raiz da aba Perfil. O topo verde com «Editar», a fotografia,
/// o nome e a escola; o cartão dos números a meio do verde; o pedido da
/// classe, se ainda não a escolheu; as medalhas; e
/// as ligações para a Liga, o Relatório do dia e as Definições. Enquanto os
/// números chegam, os blocos cinzentos.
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

  /// O cartão dos números sobe 40 para dentro do topo verde.
  static const _sobreposicao = 40.0;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Topo(perfil, fundo: 20 + _sobreposicao),
            Transform.translate(
              offset: const Offset(0, -_sobreposicao),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Margem.abas),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Numeros(numeros).entrar(context, atraso: _atraso(0.1)),
                    if (perfil.grade == null) ...[
                      const SizedBox(height: 14),
                      const PedirClasse().entrar(
                        context,
                        atraso: _atraso(0.13),
                      ),
                    ],
                    const SizedBox(height: 18),
                    CabecalhoSeccao(
                      'Medalhas',
                      acao: 'Ver todas',
                      rotuloAcao: 'Ver todas as medalhas',
                      tamanho: 20,
                      onAcao: () => context.push(Rotas.medalhas),
                    ),
                    const SizedBox(height: 4),
                    _Medalhas(numeros).entrar(context, atraso: _atraso(0.16)),
                    const SizedBox(height: 18),
                    GrupoLigacoes([
                      Ligacao(
                        icone: Icones.trofeu,
                        titulo: 'Liga',
                        detalhe: 'Vê quem está à tua frente',
                        onTap: () => context.push(Rotas.liga),
                      ),
                      Ligacao(
                        icone: Icones.relatorio,
                        titulo: 'Relatório do dia',
                        detalhe: 'Resumo e dicas',
                        onTap: () => context.push(Rotas.relatorio),
                      ),
                      Ligacao(
                        icone: Icones.ajustes,
                        titulo: 'Definições',
                        detalhe: 'Lembretes e conta',
                        onTap: () => context.push(Rotas.definicoes),
                      ),
                    ]).entrar(context, atraso: _atraso(0.2)),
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

/// O topo verde de cantos redondos em baixo: «Perfil» e «Editar», a
/// fotografia, o nome, a classe, a cidade e a escola.
class _Topo extends StatelessWidget {
  const _Topo(this.perfil, {required this.fundo});

  final Perfil perfil;

  /// O espaço por baixo da fotografia, onde entra o cartão dos números.
  final double fundo;

  static const _foto = 92.0;

  @override
  Widget build(BuildContext context) {
    final branco = Letra.tituloAba.copyWith(color: CorExtra.branco);
    return Container(
      padding: EdgeInsets.only(bottom: fundo),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [CorExtra.verdeTopo, Cor.verde],
        ),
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
              padding: const EdgeInsets.only(left: Margem.abas, right: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        'Perfil',
                        style: branco.copyWith(
                          fontSize: 30,
                          letterSpacing: -1.2,
                        ),
                      ),
                    ),
                  ),
                  Tocavel(
                    onTap: () => context.push(Rotas.editarPerfil),
                    rotulo: 'Editar perfil',
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: Altura.toque,
                        minHeight: Altura.toque,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Center(
                          widthFactor: 1,
                          child: Text(
                            'Editar',
                            style: Letra.botao.copyWith(
                              fontSize: 17,
                              color: CorExtra.branco,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  FotoPerfil(
                    perfil: perfil,
                    tamanho: _foto,
                    anel: 3,
                    corAnel: CorExtra.branco,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          perfil.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: branco.copyWith(
                            fontSize: 26,
                            letterSpacing: -0.9,
                          ),
                        ),
                        // Sem classe, cidade nem escola, a linha desaparece.
                        if (_detalhe(perfil) case final detalhe
                            when detalhe.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            detalhe,
                            style: Letra.corpo.copyWith(
                              fontSize: 16,
                              height: 1.35,
                              color: CorExtra.verdeClaro,
                            ),
                          ),
                        ],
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

  /// «10.ª classe, Maputo» e, por baixo, «E. S. Josina Machel».
  static String _detalhe(Perfil perfil) {
    final classe = perfil.grade;
    final primeira = [
      if (classe != null) Classes.comPonto(classe),
      ?(perfil.city ?? perfil.province),
    ];
    final escola = perfil.school;
    return [
      if (primeira.isNotEmpty) primeira.join(', '),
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
  Widget build(BuildContext context) => CartaoNumeros([
    ('${numeros.diasSeguidos}', numeros.rotuloDias),
    ('${numeros.xp}', 'XP'),
    (numeros.textoLugar, 'na liga'),
  ]);
}

/// As 4 últimas medalhas ganhas, num cartão branco. Sem nenhuma, as 4
/// primeiras a cinzento, «por ganhar» (o estado não fica só na cor).
class _Medalhas extends StatelessWidget {
  const _Medalhas(this.numeros);

  final NumerosPerfil numeros;

  static const _mostradas = 4;
  static const _imagem = 60.0;

  @override
  Widget build(BuildContext context) {
    final ganhas = numeros.ganhas;
    final nenhuma = ganhas.isEmpty;
    final mostradas = (nenhuma ? numeros.medalhas : ganhas).take(_mostradas);
    return Cartao(
      sombra: Sombra.suave,
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, medalha) in mostradas.indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: Semantics(
                label: nenhuma ? '${medalha.nome}, por ganhar' : null,
                excludeSemantics: nenhuma,
                child: Column(
                  children: [
                    if (nenhuma)
                      ColorFiltered(
                        colorFilter: semCorMedalha,
                        child: Imagem(
                          medalha.imagem,
                          largura: _imagem,
                          altura: _imagem,
                        ),
                      )
                    else
                      Imagem(medalha.imagem, largura: _imagem, altura: _imagem),
                    const SizedBox(height: 8),
                    Text(
                      medalha.nome,
                      textAlign: TextAlign.center,
                      style: Letra.botao.copyWith(
                        fontSize: 15,
                        color: nenhuma ? Cor.textoSecundario : Cor.texto,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// SkPerfil: os blocos do Perfil enquanto os números chegam.
class _Esqueleto extends StatelessWidget {
  const _Esqueleto();

  /// Altura e raio de cada bloco, de cima para baixo.
  static const _blocos = [
    (154.0, Raio.cartaoFoto),
    (78.0, Raio.cartaoFoto),
    (24.0, Raio.campo),
    (116.0, Raio.cartao),
    (188.0, Raio.cartaoFoto),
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
