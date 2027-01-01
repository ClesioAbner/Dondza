import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/conta/controlador_conta.dart';
import '../../core/conta/lembretes.dart';
import '../../design/design.dart';
import '../progresso/ritmo_estudo.dart';
import 'servico_lembretes.dart';
import 'widgets/cartao_hora.dart';
import 'widgets/dias_semana.dart';
import 'widgets/folha_hora.dart';
import 'widgets/grafico_horas.dart';

/// Lembretes (`2-lembretes`): a hora, os dias, «Quando mais marras» e os
/// outros avisos. Tudo se guarda logo no perfil, e os avisos do telemóvel
/// refazem-se sozinhos ([avisosLembretesProvider]).
///
/// Com os avisos do Dondza bloqueados no telemóvel
/// (`2-lembretes-avisos-desligados`), um cartão laranja por cima e o resto
/// apagado; «Ligar os avisos» abre as definições do telemóvel, e ao voltar
/// confirma-se outra vez.
class EcraLembretes extends ConsumerStatefulWidget {
  const EcraLembretes({super.key});

  @override
  ConsumerState<EcraLembretes> createState() => _EstadoLembretes();
}

class _EstadoLembretes extends ConsumerState<EcraLembretes> {
  late final AppLifecycleListener _vida;

  @override
  void initState() {
    super.initState();
    _vida = AppLifecycleListener(
      onResume: () => ref.invalidate(permissaoNotificacoesProvider),
    );
  }

  @override
  void dispose() {
    _vida.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lembretes = ref.watch(
      contaProvider.select((c) => c.perfil?.lembretes),
    );
    if (lembretes == null) return const SizedBox.shrink();
    final permitido = ref.watch(permissaoNotificacoesProvider).value ?? true;
    final horas = ref.watch(horasDeEstudoProvider);

    final conteudo = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CartaoHora(
          lembretes: lembretes,
          onLigar: (ligar) => _ligar(lembretes, ligar),
          onMudarHora: () => _mudarHora(lembretes, horas),
        ),
        const SizedBox(height: 24),
        Text('Em que dias', style: context.letra.tituloCartao),
        const SizedBox(height: 8),
        DiasSemana(
          dias: lembretes.dias,
          onTocar: (dia) => _mudar(lembretes.comDia(dia)),
        ),
        const SizedBox(height: 20),
        GraficoHoras(horas: horas),
        const SizedBox(height: 20),
        GrupoLinhas(
          titulo: 'Avisa-me também',
          linhas: [
            _linha(
              Icones.desafio,
              'Quando me desafiam',
              lembretes.desafios,
              (v) => _mudar(lembretes.copyWith(desafios: v), pede: v),
            ),
            _linha(
              Icones.pessoas,
              'Quando a turma vai jogar',
              lembretes.turma,
              (v) => _mudar(lembretes.copyWith(turma: v), pede: v),
            ),
            _linha(
              Icones.alvo,
              'Quando acaba um desafio',
              lembretes.fimDesafio,
              (v) => _mudar(lembretes.copyWith(fimDesafio: v), pede: v),
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );

    return EcraPasso(
      titulo: 'Lembretes',
      onVoltar: () => context.voltarOuIr(Rotas.definicoes),
      filhos: [
        const SizedBox(height: 8),
        if (!permitido) ...[
          AvisoDesligados(
            onLigar: () =>
                semFalhar(ref.read(servicoLembretesProvider).abrirDefinicoes),
          ),
          const SizedBox(height: 24),
          // Sem os avisos, o resto vê-se mas não se mexe.
          IgnorePointer(child: Opacity(opacity: 0.5, child: conteudo)),
        ] else
          conteudo,
      ],
    );
  }

  LinhaGrupo _linha(
    String icone,
    String titulo,
    bool ligado,
    ValueChanged<bool> onMudar,
  ) => LinhaGrupo(
    icone: icone,
    titulo: titulo,
    fim: Interruptor(ligado: ligado, rotulo: titulo, onChanged: onMudar),
  );

  /// Guarda [novos] no perfil; ligar alguma coisa ([pede]) pede antes a
  /// licença, se faltar.
  Future<void> _mudar(Lembretes novos, {bool pede = false}) async {
    if (pede && !await _comLicenca()) return;
    ref
        .read(contaProvider.notifier)
        .actualizar((p) => p.copyWith(lembretes: novos));
  }

  /// O interruptor do cartão. Ligar sem nenhum dia volta aos de partida.
  Future<void> _ligar(Lembretes lembretes, bool ligar) => _mudar(
    lembretes.copyWith(
      ligado: ligar,
      dias: ligar && lembretes.dias.isEmpty ? Lembretes.segundaASabado : null,
    ),
    pede: ligar,
  );

  Future<void> _mudarHora(Lembretes lembretes, HorasDeEstudo horas) async {
    final escolha = await abrirFolhaHora(
      context,
      atual: (hora: lembretes.hora, minuto: lembretes.minuto),
      maisUsada: horas.temDados ? horas.maisUsada : null,
    );
    if (escolha == null || !mounted) return;
    await _mudar(
      lembretes.copyWith(hora: escolha.hora, minuto: escolha.minuto),
    );
  }

  /// Já tem licença, ou pede-a agora. Recusada, o cartão laranja aparece.
  Future<bool> _comLicenca() async {
    final servico = ref.read(servicoLembretesProvider);
    if (await semFalhar(servico.temPermissao) ?? true) return true;
    final deixou = await semFalhar(servico.pedirPermissao) ?? false;
    ref.invalidate(permissaoNotificacoesProvider);
    return deixou;
  }
}

/// «Os avisos estão desligados no telemóvel», com «Ligar os avisos».
class AvisoDesligados extends StatelessWidget {
  const AvisoDesligados({super.key, required this.onLigar});

  final VoidCallback onLigar;

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cores.laranjaFundo,
        borderRadius: BorderRadius.circular(Raio.cartao * 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2, right: 12),
                  child: Icone(Icones.sino, cor: cores.laranjaTexto),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Os avisos estão desligados no telemóvel',
                        style: context.letra.tituloCartao,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Sem eles, o Dondo não te consegue lembrar.',
                        style: context.letra.corpo,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Botao('Ligar os avisos', onTap: onLigar),
          ],
        ),
      ),
    );
  }
}
