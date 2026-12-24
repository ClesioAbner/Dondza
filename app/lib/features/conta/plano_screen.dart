import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/account/controlador_conta.dart';
import '../../core/nivel_trilha.dart';
import '../../design/design.dart';
import 'acoes_conta.dart';
import 'rascunho_conta.dart';

/// Plano: «O teu plano de partida», com as perguntas por dia e 4 cartões
/// (sequência, nível, lembrete, batalhas). «Ir para o início» abre a Home.
class EcraPlano extends ConsumerWidget {
  const EcraPlano({super.key});

  /// Cada pergunta leva cerca de 30 s.
  static int minutos(int perguntas) => (perguntas / 2).round();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perfil = ref.watch(contaProvider).profile;
    final perguntas = perfil?.dailyQuestions ?? RascunhoConta.perguntasPorDia;
    final hora = perfil?.reminderHour ?? RascunhoConta.horaLembrete;
    final cartoes = [
      (icone: Icones.chama, nome: 'Sequência', valor: 'Todos os dias'),
      (
        icone: Icones.estrela,
        nome: 'Nível',
        valor: NivelTrilha.iniciante.label,
      ),
      (
        icone: Icones.relogio,
        nome: 'Lembrete',
        valor: '${hora.toString().padLeft(2, '0')}:00',
      ),
      (icone: Icones.pessoas, nome: 'Batalhas', valor: 'Quando quiseres'),
    ];

    return EcraPasso(
      onVoltar: () => context.popOrGo(Rotas.dados),
      filhos: [
        const SizedBox(height: 4),
        const TituloEcra('O teu plano de partida'),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              '$perguntas',
              style: Letra.destaque.copyWith(
                fontSize: 72,
                letterSpacing: -2.88,
                color: Cor.verde,
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                'perguntas por dia',
                style: Letra.corpo.copyWith(
                  fontSize: 17,
                  height: Letra.alturaNormal,
                ),
              ),
            ),
          ],
        ).surgir(context, atraso: const Duration(milliseconds: 200)),
        Text(
          'Cerca de ${minutos(perguntas)} minutos.',
          style: Letra.corpo.copyWith(fontSize: 14, height: Letra.alturaNormal),
        ),
        const SizedBox(height: 24),
        for (var linha = 0; linha < 2; linha++) ...[
          if (linha > 0) const SizedBox(height: 10),
          // Grelha do HTML: os dois cartões de uma linha têm a mesma altura.
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var coluna = 0; coluna < 2; coluna++) ...[
                  if (coluna > 0) const SizedBox(width: 10),
                  Expanded(
                    child:
                        _CartaoPlano(
                          icone: cartoes[linha * 2 + coluna].icone,
                          nome: cartoes[linha * 2 + coluna].nome,
                          valor: cartoes[linha * 2 + coluna].valor,
                        ).entrar(
                          context,
                          atraso: Duration(
                            milliseconds: 200 + 50 * (linha * 2 + coluna),
                          ),
                        ),
                  ),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        const Spacer(),
      ],
      rodape: Botao(
        'Ir para o início',
        relevo: true,
        onTap: () => ref.terminarRegisto(context),
      ),
    );
  }
}

/// Cartão do plano: ícone num quadrado de 42, o nome e o valor a 20/800.
class _CartaoPlano extends StatelessWidget {
  const _CartaoPlano({
    required this.icone,
    required this.nome,
    required this.valor,
  });

  final String icone;
  final String nome;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: '$nome: $valor',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: CorExtra.branco,
          borderRadius: BorderRadius.circular(Raio.cartao),
          boxShadow: Sombra.suave,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Cor.superficie,
                borderRadius: BorderRadius.circular(Raio.botaoCartao),
              ),
              child: Icone(icone, cor: Cor.verde, tamanho: 22),
            ),
            const SizedBox(height: 10),
            Text(nome, style: Letra.apoio),
            const SizedBox(height: 2),
            Text(
              valor,
              style: Letra.destaque.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
