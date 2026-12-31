import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/conta/controlador_conta.dart';
import '../../design/design.dart';
import 'controlador_mundo.dart';
import 'domain/volta.dart';
import 'widgets/pagina_passaporte.dart';

/// O passaporte (`9-passaporte`): os 8 carimbos das zonas, Moçambique à
/// esquerda e o Mundo à direita. Tocar num abre a zona; «Continuar a
/// viagem» abre o lugar a seguir.
class EcraPassaporte extends ConsumerWidget {
  const EcraPassaporte({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final volta = ref.watch(voltaProvider);
    return Scaffold(
      backgroundColor: context.cores.fundo,
      body: SafeArea(
        child: switch (volta) {
          AsyncValue(:final value?) => _Conteudo(value),
          AsyncError() => Column(
            children: [
              const _Topo(contagem: null),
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
  }
}

/// O passaporte a carregar: a página com a fotografia, o nome e os oito
/// carimbos, e o botão, em cinzento; o topo fica.
class _Esqueleto extends StatelessWidget {
  const _Esqueleto();

  /// Os carimbos que se vêem: quatro linhas de dois.
  static const _linhas = 4;
  static const _carimbo = 108.0;

  @override
  Widget build(BuildContext context) {
    return ZonaEsqueleto(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Topo(contagem: null),
          Expanded(
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: context.cores.cartao,
                  borderRadius: BorderRadius.circular(Raio.cartaoGrande),
                  border: Border.all(color: context.cores.contornoBloco),
                ),
                child: Column(
                  children: [
                    const Row(
                      children: [
                        Esqueleto(largura: 64, altura: 64, raio: 14),
                        SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Esqueleto.linha(largura: 150, altura: 18),
                              SizedBox(height: 10),
                              Esqueleto.linha(largura: 100, altura: 12),
                            ],
                          ),
                        ),
                      ],
                    ),
                    for (var i = 0; i < _linhas; i++) ...[
                      const SizedBox(height: 22),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Esqueleto.circulo(_carimbo),
                          Esqueleto.circulo(_carimbo),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(Margem.ecra, 8, Margem.ecra, 16),
            child: Esqueleto.botao(),
          ),
        ],
      ),
    );
  }
}

/// A seta, «Passaporte» e «1 de 8 carimbos».
class _Topo extends StatelessWidget {
  const _Topo({required this.contagem});

  final String? contagem;

  @override
  Widget build(BuildContext context) {
    final contagem = this.contagem;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Margem.ecra - Topo.recuo,
        8,
        Margem.ecra,
        8,
      ),
      child: Row(
        children: [
          BotaoIcone(
            icone: Icones.voltar,
            rotulo: 'Voltar',
            onTap: () => context.voltarOuIr(Rotas.mundo),
          ),
          const SizedBox(width: 6),
          Flexible(
            flex: 3,
            child: Semantics(
              header: true,
              child: Text(
                'Passaporte',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.letra.tituloAba.copyWith(fontSize: 28),
              ),
            ),
          ),
          const SizedBox(width: 12),
          if (contagem != null)
            // Numa linha: encolhe se não couber (letra grande).
            Expanded(
              flex: 2,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  contagem,
                  maxLines: 1,
                  style: context.letra.tituloCartao.copyWith(
                    fontWeight: FontWeight.w800,
                    color: context.cores.textoSecundario,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Conteudo extends ConsumerWidget {
  const _Conteudo(this.volta);

  final VoltaAoMundo volta;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perfil = ref.watch(contaProvider).perfil;
    final seguinte = volta.aSeguir;
    final ganhos = volta.zonas.where(volta.carimbada).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Topo(contagem: '$ganhos de ${volta.zonas.length} carimbos'),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
            child: perfil == null
                ? const SizedBox.shrink()
                : PaginaPassaporte(
                    perfil: perfil,
                    volta: volta,
                    onZona: (zona) => context.push(Rotas.listaMundo(zona.id)),
                  ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Margem.ecra, 8, Margem.ecra, 16),
          child: Botao(
            'Continuar a viagem',
            onTap: () => seguinte == null
                ? context.voltarOuIr(Rotas.mundo)
                : context.push(Rotas.lugar(seguinte.id)),
          ),
        ),
      ],
    );
  }
}
