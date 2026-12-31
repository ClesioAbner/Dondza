import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import 'controlador_mundo.dart';
import 'data/repositorio_mundo.dart';
import 'domain/lugar.dart';
import 'domain/volta.dart';
import 'widgets/capa_volta.dart';
import 'widgets/foto_com_veu.dart';
import 'widgets/pilula_volta.dart';

/// Volta ao mundo (`9-volta-ao-mundo/1-entrada`): o cartão grande de
/// Moçambique, com «A seguir» e «Continuar», e os quatro continentes por
/// baixo. Nada fica bloqueado: qualquer cartão abre a sua lista.
///
/// Por cima, uma vez por sessão, a capa (`0-capa`).
class EcraVoltaAoMundo extends ConsumerWidget {
  const EcraVoltaAoMundo({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final volta = ref.watch(voltaProvider);
    final ecra = Scaffold(
      backgroundColor: context.cores.fundo,
      body: SafeArea(
        child: switch (volta) {
          AsyncValue(:final value?) when value.lugares.isEmpty => const Column(
            children: [
              _Topo(mapa: false),
              Expanded(child: _SemLugares()),
            ],
          ),
          AsyncValue(:final value?) => _Conteudo(value),
          AsyncError() => Column(
            children: [
              const _Topo(mapa: false),
              Expanded(
                child: ErroCarregar(
                  onTentar: () => ref.invalidate(voltaProvider),
                ),
              ),
            ],
          ),
          _ => const _Esqueleto(),
        },
      ),
    );
    if (ref.watch(capaVistaProvider)) return ecra;
    final repositorio = ref.read(repositorioMundoProvider);
    return Stack(
      children: [
        ecra,
        Positioned.fill(
          // Material: dá à capa o estilo de texto (sem ele, o texto sai
          // sublinhado a amarelo).
          child: Material(
            color: context.cores.fundo,
            child: CapaVolta(
              primeiraVez: !repositorio.embarcou,
              sozinhaApos: ref.read(tempoCapaProvider)(!repositorio.embarcou),
              onSeguir: () {
                if (!repositorio.embarcou) {
                  repositorio.marcarEmbarque().ignore();
                }
                ref.read(capaVistaProvider.notifier).vista();
              },
              onFechar: () => context.voltarOuIr(Rotas.disciplinas),
            ),
          ),
        ),
      ],
    );
  }
}

/// A seta, o título e o «Mapa».
class _Topo extends StatelessWidget {
  const _Topo({required this.mapa});

  /// Sem lugares (ou com erro), não há mapa.
  final bool mapa;

  @override
  Widget build(BuildContext context) {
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
                style: context.letra.tituloAba.copyWith(fontSize: 28),
              ),
            ),
          ),
          if (mapa)
            PilulaVolta('Mapa', onTap: () => context.push(Rotas.mapaMundo)),
        ],
      ),
    );
  }
}

class _Conteudo extends StatelessWidget {
  const _Conteudo(this.volta);

  final VoltaAoMundo volta;

  static const _margens = EdgeInsets.fromLTRB(Margem.abas, 8, Margem.abas, 24);
  static const _antesDoResto = 28.0;
  static const _depoisDoResto = 14.0;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Topo(mapa: true),
        Expanded(
          child: SingleChildScrollView(
            padding: _margens,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _CartaoEtapa(volta).entrar(context),
                const SizedBox(height: _antesDoResto),
                const _TituloResto(),
                const SizedBox(height: _depoisDoResto),
                _Continentes(volta),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// O cartão grande de Moçambique, com a fotografia do lugar a seguir lá.
/// Tocar na fotografia abre a lista; «Continuar» abre o lugar.
class _CartaoEtapa extends StatelessWidget {
  const _CartaoEtapa(this.volta);

  final VoltaAoMundo volta;

  static const _altura = 348.0;

  static TextStyle _nome(BuildContext context) =>
      context.letra.tituloAba.copyWith(
        fontSize: 38,
        height: 1.05,
        letterSpacing: -1.2,
        color: CorExtra.branco,
      );
  static TextStyle _branco(BuildContext context) => context.letra.opcao
      .copyWith(fontWeight: FontWeight.w500, color: CorExtra.branco);

  @override
  Widget build(BuildContext context) {
    const etapa = Etapa.mocambique;
    final lugares = volta.daEtapa(etapa);
    final seguinte = lugares.where((l) => !volta.feito(l)).firstOrNull;
    final feitos = volta.feitosEm(etapa);
    void abrirLista() => context.push(Rotas.listaMundo(etapa.name));

    return FotoComVeu(
      // A fotografia do primeiro lugar (a Ponte), como na referência.
      foto: lugares.firstOrNull?.foto ?? etapa.capa,
      altura: _altura,
      veuEmCima: true,
      padding: const EdgeInsets.fromLTRB(20, 20, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Tocavel(
              onTap: abrirLista,
              rotulo:
                  '${etapa.nome}, $feitos de ${lugares.length} lugares. '
                  'Ver a lista',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(etapa.nome, style: _nome(context), maxLines: 1),
                  const SizedBox(height: 4),
                  Text(
                    '$feitos de ${lugares.length} lugares',
                    style: _branco(context),
                  ),
                  const Spacer(),
                  Text(
                    seguinte == null
                        ? 'Já conheces Moçambique.'
                        : 'A seguir: ${seguinte.nome}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: _branco(context)
                        .copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
          if (seguinte == null)
            Botao(
              'Ver o passaporte',
              onTap: () => context.push(Rotas.passaporte),
            )
          else
            Botao(
              'Continuar',
              onTap: () => context.push(Rotas.lugar(seguinte.id)),
            ),
        ],
      ),
    );
  }
}

/// A volta a carregar: o topo e «Resto do mundo» ficam; o cartão de
/// Moçambique e os quatro continentes vão em cinzento.
class _Esqueleto extends StatelessWidget {
  const _Esqueleto();

  @override
  Widget build(BuildContext context) {
    Widget linha() => const Row(
      children: [
        Expanded(
          child: Esqueleto(
            altura: _Continente._altura,
            raio: Raio.cartaoGrande,
          ),
        ),
        SizedBox(width: _Continentes._espaco),
        Expanded(
          child: Esqueleto(
            altura: _Continente._altura,
            raio: Raio.cartaoGrande,
          ),
        ),
      ],
    );
    return ZonaEsqueleto(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Topo(mapa: true),
          Expanded(
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              padding: _Conteudo._margens,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Esqueleto(
                    altura: _CartaoEtapa._altura,
                    raio: Raio.cartaoGrande,
                  ),
                  const SizedBox(height: _Conteudo._antesDoResto),
                  const _TituloResto(),
                  const SizedBox(height: _Conteudo._depoisDoResto),
                  linha(),
                  const SizedBox(height: _Continentes._espaco),
                  linha(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// «Resto do mundo» e o Passaporte.
class _TituloResto extends StatelessWidget {
  const _TituloResto();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              'Resto do mundo',
              style: context.letra.tituloAba.copyWith(fontSize: 22),
            ),
          ),
        ),
        PilulaVolta(
          'Passaporte',
          passaporte: true,
          onTap: () => context.push(Rotas.passaporte),
        ),
      ],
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
            style: context.letra.tituloAba.copyWith(color: CorExtra.branco),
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
