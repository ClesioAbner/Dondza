import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/conta/controlador_conta.dart';
import '../../design/design.dart';
import 'controlador_mundo.dart';
import 'domain/lugar.dart';
import 'domain/passaporte.dart';
import 'domain/volta.dart';
import 'widgets/pagina_passaporte.dart';

/// O passaporte (`9-passaporte-mocambique` e `-mundo`): os carimbos das 11
/// províncias e os dos países. «Continuar» abre o lugar a seguir; no Mundo,
/// «Ganhar outro carimbo» abre o Duelo de bandeiras.
class EcraPassaporte extends ConsumerStatefulWidget {
  const EcraPassaporte({super.key});

  @override
  ConsumerState<EcraPassaporte> createState() => _EstadoPassaporte();
}

class _EstadoPassaporte extends ConsumerState<EcraPassaporte> {
  var _mundo = false;

  @override
  Widget build(BuildContext context) {
    final passaporte = ref.watch(passaporteProvider);
    final volta = ref.watch(voltaProvider).value;
    return Scaffold(
      backgroundColor: Cor.fundo,
      body: SafeArea(
        child: switch (passaporte) {
          AsyncValue(:final value?) when volta != null => _conteudo(
            value,
            volta,
          ),
          AsyncError() => Column(
            children: [
              _topo(null),
              Expanded(
                child: ErroCarregar(
                  onTentar: () => ref.invalidate(passaporteProvider),
                ),
              ),
            ],
          ),
          _ => const ACarregar(),
        },
      ),
    );
  }

  Widget _topo(Passaporte? passaporte) {
    final contagem = passaporte == null
        ? null
        : _mundo
        ? '${passaporte.paisesGanhos.length} de ${passaporte.totalPaises} '
              'países'
        : '${passaporte.provinciasGanhas} de ${Carimbos.provincias.length} '
              'províncias';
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
                style: Letra.tituloAba.copyWith(fontSize: 28),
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
                  style: Letra.tituloCartao.copyWith(
                    fontWeight: FontWeight.w800,
                    color: Cor.textoSecundario,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _conteudo(Passaporte passaporte, VoltaAoMundo volta) {
    final perfil = ref.watch(contaProvider).perfil;
    final seguinte = volta.aSeguir;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _topo(passaporte),
        Padding(
          padding: const EdgeInsets.fromLTRB(Margem.ecra, 4, Margem.ecra, 12),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Raio.botao),
              boxShadow: Sombra.suave,
            ),
            child: Segmentos(
              opcoes: const [Segmento('Moçambique'), Segmento('Mundo')],
              escolhida: _mundo ? 1 : 0,
              tamanhoLetra: 16,
              onEscolher: (i) => setState(() => _mundo = i == 1),
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: perfil == null
                ? const SizedBox.shrink()
                : PaginaPassaporte(
                    key: ValueKey(_mundo),
                    perfil: perfil,
                    mocambique: !_mundo,
                    carimbos: _mundo
                        ? passaporte.paisesGanhos
                        : passaporte.provincias,
                  ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Margem.ecra, 8, Margem.ecra, 16),
          child: _mundo
              ? Botao(
                  'Ganhar outro carimbo',
                  relevo: true,
                  onTap: () => context.push(Rotas.bandeiras),
                )
              : seguinte == null
              ? Botao(
                  'Voltar à Volta ao mundo',
                  relevo: true,
                  onTap: () => context.voltarOuIr(Rotas.mundo),
                )
              : Botao(
                  'Continuar',
                  relevo: true,
                  onTap: () => context.push(Rotas.lugar(seguinte.id)),
                ),
        ),
      ],
    );
  }
}
