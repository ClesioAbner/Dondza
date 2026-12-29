import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import 'controlador_mundo.dart';
import 'domain/lugar.dart';
import 'domain/volta.dart';
import 'widgets/foto_com_veu.dart';
import 'widgets/pilula_passaporte.dart';

/// Volta ao mundo (`9-volta-ao-mundo/1-entrada`): o cartão grande da etapa
/// em curso, com «A seguir» e «Continuar», e os quatro continentes por
/// baixo. Nada fica bloqueado: qualquer cartão abre a sua lista.
class EcraVoltaAoMundo extends ConsumerWidget {
  const EcraVoltaAoMundo({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final volta = ref.watch(voltaProvider);
    return Scaffold(
      backgroundColor: Cor.fundo,
      body: SafeArea(
        child: switch (volta) {
          AsyncValue(:final value?) when value.lugares.isEmpty => const Column(
            children: [
              _Topo(carimbos: null),
              Expanded(child: _SemLugares()),
            ],
          ),
          AsyncValue(:final value?) => _Conteudo(value),
          AsyncError() => Column(
            children: [
              const _Topo(carimbos: null),
              Expanded(
                child: ErroCarregar(
                  onTentar: () => ref.invalidate(voltaProvider),
                ),
              ),
            ],
          ),
          _ => const ACarregar(),
        },
      ),
    );
  }
}

/// A seta, o título e o passaporte.
class _Topo extends StatelessWidget {
  const _Topo({required this.carimbos});

  /// `null` enquanto não se sabe (sem o passaporte).
  final int? carimbos;

  @override
  Widget build(BuildContext context) {
    final carimbos = this.carimbos;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Margem.abas - Topo.recuo,
        8,
        Margem.abas,
        8,
      ),
      child: Row(
        children: [
          BotaoIcone(
            icone: Icones.voltar,
            rotulo: 'Voltar',
            onTap: () => context.voltarOuIr(Rotas.disciplinas),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                'Volta ao mundo',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Letra.tituloAba.copyWith(fontSize: 28),
              ),
            ),
          ),
          if (carimbos != null)
            PilulaPassaporte(
              carimbos: carimbos,
              onTap: () => context.push(Rotas.passaporte),
            ),
        ],
      ),
    );
  }
}

class _Conteudo extends StatelessWidget {
  const _Conteudo(this.volta);

  final VoltaAoMundo volta;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Topo(carimbos: volta.carimbos.length),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(Margem.abas, 8, Margem.abas, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _CartaoEtapa(volta).entrar(context),
                const SizedBox(height: 28),
                Semantics(
                  header: true,
                  child: Text(
                    'Resto do mundo',
                    style: Letra.tituloAba.copyWith(fontSize: 22),
                  ),
                ),
                const SizedBox(height: 14),
                _Continentes(volta),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// O cartão grande: a etapa em curso (Moçambique, até estarem feitos os
/// 18), com a fotografia do lugar a seguir. Tocar na fotografia abre a
/// lista; «Continuar» abre o lugar.
class _CartaoEtapa extends StatelessWidget {
  const _CartaoEtapa(this.volta);

  final VoltaAoMundo volta;

  static const _altura = 348.0;

  static final _nome = Letra.tituloAba.copyWith(
    fontSize: 38,
    height: 1.05,
    letterSpacing: -1.2,
    color: CorExtra.branco,
  );
  static final _branco = Letra.opcao.copyWith(
    fontWeight: FontWeight.w500,
    color: CorExtra.branco,
  );

  @override
  Widget build(BuildContext context) {
    final etapa = volta.etapaAtual;
    final seguinte = volta.aSeguir;
    final total = volta.daEtapa(etapa).length;
    final feitos = volta.feitosEm(etapa);
    void abrirLista() => context.push(Rotas.listaMundo(etapa.name));

    return FotoComVeu(
      foto: seguinte?.foto ?? etapa.capa,
      altura: _altura,
      veuEmCima: true,
      padding: const EdgeInsets.fromLTRB(20, 20, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Tocavel(
              onTap: abrirLista,
              rotulo: '${etapa.nome}, $feitos de $total lugares. Ver a lista',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(etapa.nome, style: _nome, maxLines: 1),
                  const SizedBox(height: 4),
                  Text('$feitos de $total lugares', style: _branco),
                  const Spacer(),
                  Text(
                    seguinte == null
                        ? 'Deste a volta ao mundo!'
                        : 'A seguir: ${seguinte.nome}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: _branco.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
          if (seguinte == null)
            Botao(
              'Ver o passaporte',
              relevo: true,
              onTap: () => context.push(Rotas.passaporte),
            )
          else
            Botao(
              'Continuar',
              relevo: true,
              onTap: () => context.push(Rotas.lugar(seguinte.id)),
            ),
        ],
      ),
    );
  }
}

/// Os quatro continentes, dois a dois.
class _Continentes extends StatelessWidget {
  const _Continentes(this.volta);

  final VoltaAoMundo volta;

  static const _espaco = 12.0;

  @override
  Widget build(BuildContext context) {
    Widget cartao(Etapa etapa) => Expanded(child: _Continente(volta, etapa));
    final [a, b, c, d] = Etapa.mundo;
    return Column(
      children: [
        Row(
          children: [
            cartao(a),
            const SizedBox(width: _espaco),
            cartao(b),
          ],
        ),
        const SizedBox(height: _espaco),
        Row(
          children: [
            cartao(c),
            const SizedBox(width: _espaco),
            cartao(d),
          ],
        ),
      ],
    );
  }
}

class _Continente extends StatelessWidget {
  const _Continente(this.volta, this.etapa);

  final VoltaAoMundo volta;
  final Etapa etapa;

  static const _altura = 140.0;

  @override
  Widget build(BuildContext context) {
    final total = volta.daEtapa(etapa).length;
    final feitos = volta.feitosEm(etapa);
    return Tocavel(
      onTap: () => context.push(Rotas.listaMundo(etapa.name)),
      rotulo: '${etapa.nome}, $feitos de $total lugares',
      child: FotoComVeu(
        foto: etapa.capa,
        altura: _altura,
        padding: const EdgeInsets.fromLTRB(14, 0, 10, 12),
        child: Align(
          alignment: Alignment.bottomLeft,
          child: Text(
            etapa.nome,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Letra.tituloAba.copyWith(color: CorExtra.branco),
          ),
        ),
      ),
    );
  }
}

/// Em produção só aparecem os lugares revistos por um professor: até lá,
/// não há nenhum.
class _SemLugares extends StatelessWidget {
  const _SemLugares();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: Margem.ecra),
      child: Center(
        child: BlocoMascote(
          imagem: 'dondo3d/dondo3d_le.png',
          tamanho: 170,
          titulo: 'Os lugares vêm a caminho',
          texto: 'Um professor está a rever os textos. Volta em breve.',
        ),
      ),
    );
  }
}
