import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/apoio.dart';
import '../../core/conta/classes.dart';
import '../../core/conta/controlador_conta.dart';
import '../../core/conta/perfil.dart';
import '../../core/partilha.dart';
import '../../core/relogio.dart';
import '../../design/design.dart';
import '../progresso/controlador_registo.dart';
import '../progresso/domain/boletim.dart';
import '../progresso/passos_feitos.dart';
import 'data/repositorio_numeros.dart';
import 'domain/numeros_perfil.dart';
import 'widgets/foto_perfil.dart';
import 'widgets/notas_do_mes.dart';

/// Perfil (`1-perfil`): a raiz da aba Perfil. O topo verde com «Editar»,
/// o avatar (tocar nele muda-o), o nome, a classe, a cidade e a escola; o
/// cartão dos números a sobrepor o verde (dias seguidos, passos feitos e
/// batalhas ganhas); as notas do mês; e o Relatório do dia, as Definições
/// e a Ajuda. Enquanto os números chegam, os blocos cinzentos.
class EcraPerfil extends ConsumerWidget {
  const EcraPerfil({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perfil = ref.watch(contaProvider).perfil;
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

class _Conteudo extends ConsumerWidget {
  const _Conteudo({required this.perfil, required this.numeros});

  final Perfil perfil;
  final NumerosPerfil numeros;

  /// O cartão dos números sobe 38 para dentro do topo verde.
  static const _sobreposicao = 38.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final passos = ref.watch(passosFeitosProvider);
    final boletim = Boletim.de(
      ref.watch(registoProvider),
      hoje: ref.watch(relogioProvider)(),
    );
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
                    CartaoNumeros([
                      ('${numeros.diasSeguidos}', numeros.rotuloDias),
                      (
                        '$passos',
                        passos == 1 ? 'passo feito' : 'passos feitos',
                      ),
                      ('${numeros.batalhasGanhas}', numeros.rotuloBatalhas),
                    ]).entrar(context, atraso: _atraso(0.1)),
                    // Com menos de duas disciplinas com nota, desaparece.
                    if (boletim != null && boletim.notas.length >= 2) ...[
                      const SizedBox(height: 18),
                      Semantics(
                        header: true,
                        child: Text(
                          'Notas do mês',
                          style: context.letra.titulo.copyWith(fontSize: 20),
                        ),
                      ),
                      const SizedBox(height: 10),
                      NotasDoMes(boletim)
                          .entrar(context, atraso: _atraso(0.16)),
                    ],
                    const SizedBox(height: 18),
                    GrupoLigacoes([
                      Ligacao(
                        icone: Icones.relatorio,
                        titulo: 'Relatório do dia',
                        detalhe: 'Resumo e dicas',
                        onTap: () => context.push(Rotas.relatorio),
                      ),
                      Ligacao(
                        icone: Icones.ajustes,
                        titulo: 'Definições',
                        detalhe: 'Tema, lembretes e conta',
                        onTap: () => context.push(Rotas.definicoes),
                      ),
                      Ligacao(
                        icone: Icones.ajuda,
                        titulo: 'Ajuda',
                        detalhe: 'Fala connosco',
                        onTap: () => ref
                            .read(partilhaProvider)
                            .escreverEmail(
                              para: Apoio.email,
                              assunto: Apoio.assuntoAjuda,
                            ),
                      ),
                    ]).entrar(context, atraso: _atraso(0.2)),
                  ],
                ),
              ),
            ),
            // O cartão sobe [_sobreposicao]: já deixa esse espaço em baixo.
            SizedBox(height: MenuDondza.espacoFim(context) - _sobreposicao),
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

  static const _foto = 88.0;

  @override
  Widget build(BuildContext context) {
    final branco = context.letra.tituloAba.copyWith(color: CorExtra.branco);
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
                            style: context.letra.botao.copyWith(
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
                  // Tocar no próprio avatar abre o ecrã de o escolher.
                  Tocavel(
                    onTap: () => context.push(Rotas.avatar),
                    rotulo: 'Mudar o avatar',
                    child: FotoPerfil(
                      perfil: perfil,
                      tamanho: _foto,
                      anel: 3,
                      corAnel: CorExtra.branco,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          perfil.nome,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: branco.copyWith(
                            fontSize: 25,
                            letterSpacing: -0.9,
                          ),
                        ),
                        // Sem classe, cidade nem escola, a linha desaparece.
                        if (_detalhe(perfil) case final detalhe
                            when detalhe.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            detalhe,
                            style: context.letra.corpo.copyWith(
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
    final classe = perfil.classe;
    final primeira = [
      if (classe != null) Classes.comPonto(classe),
      ?(perfil.cidade ?? perfil.provincia),
    ];
    final escola = perfil.escola;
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
