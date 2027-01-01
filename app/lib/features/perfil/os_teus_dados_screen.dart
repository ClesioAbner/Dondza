import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/apoio.dart';
import '../../core/conta/controlador_conta.dart';
import '../../design/design.dart';
import '../caminho/controlador_caminho.dart';
import '../estudo/data/repositorio_estudo.dart';
import '../jogar/data/repositorio_amigos.dart';
import '../progresso/passos_feitos.dart';
import 'data/repositorio_dados.dart';
import 'data/repositorio_numeros.dart';

/// Os teus dados (`6-os-teus-dados`): o que vai na cópia, com os números
/// da pessoa, e «Pedir a cópia». Sem e-mail na conta, avisa-se na app.
/// Depois de pedir, o botão fica «Já pediste a cópia», cinzento.
class EcraOsTeusDados extends ConsumerStatefulWidget {
  const EcraOsTeusDados({super.key});

  @override
  ConsumerState<EcraOsTeusDados> createState() => _EstadoOsTeusDados();
}

class _EstadoOsTeusDados extends ConsumerState<EcraOsTeusDados> {
  var _aPedir = false;

  @override
  Widget build(BuildContext context) {
    final perfil = ref.watch(contaProvider).perfil;
    if (perfil == null) return const SizedBox.shrink();
    final email = perfil.email;
    final numeros = ref.watch(numerosPerfilProvider).value;
    final amigos = ref.watch(amigosProvider).value?.length ?? 0;
    final turmas = numeros?.turmas ?? 0;
    final disciplinas = ref
        .watch(caminhosProvider)
        .values
        .where((c) => c.total > 0)
        .length;

    return EcraPasso(
      titulo: 'Os teus dados',
      onVoltar: () => context.voltarOuIr(Rotas.conta),
      filhos: [
        const SizedBox(height: 8),
        const Ilustracao('copia-dos-dados', largura: 353, altura: 148),
        const SizedBox(height: 24),
        const TituloEcra('Leva tudo contigo'),
        const SizedBox(height: 8),
        Text.rich(
          email == null
              ? const TextSpan(
                  text: 'Avisamos-te aqui quando o ficheiro estiver pronto.',
                )
              : TextSpan(
                  children: [
                    const TextSpan(text: 'Mandamos um ficheiro para '),
                    TextSpan(
                      text: email,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: context.cores.texto,
                      ),
                    ),
                    const TextSpan(
                      text: ' em até ${PedidosDados.diasParaCopia} dias.',
                    ),
                  ],
                ),
          style: context.letra.corpo.copyWith(fontSize: 17),
        ),
        const SizedBox(height: 20),
        _Conteudo(
          linhas: [
            (
              Icones.alvo,
              'Passos e notas',
              disciplinas == 1
                  ? 'De 1 disciplina'
                  : 'De $disciplinas disciplinas',
              ref.watch(passosFeitosProvider),
            ),
            (
              Icones.desafio,
              'Batalhas',
              '${numeros?.batalhasGanhas ?? 0} ganhas',
              numeros?.batalhas ?? 0,
            ),
            (
              Icones.pessoas,
              'Amigos e turmas',
              '$amigos ${amigos == 1 ? 'amigo' : 'amigos'}, '
                  '$turmas ${turmas == 1 ? 'turma' : 'turmas'}',
              amigos + turmas,
            ),
            (
              Icones.documento,
              'Documentos',
              'E as perguntas deles',
              ref.watch(documentosProvider).value?.length ?? 0,
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Spacer(),
      ],
      rodape: Botao(
        perfil.copiaPedida ? 'Já pediste a cópia' : 'Pedir a cópia',
        onTap: perfil.copiaPedida || _aPedir ? null : _pedir,
      ),
    );
  }

  Future<void> _pedir() async {
    setState(() => _aPedir = true);
    try {
      await ref.read(repositorioDadosProvider).pedirCopia();
    } on Object {
      if (mounted) {
        setState(() => _aPedir = false);
        avisarFalha(context, 'Sem internet. A cópia não foi pedida.');
      }
      return;
    }
    ref
        .read(contaProvider.notifier)
        .actualizar((p) => p.copyWith(copiaPedida: true));
    if (mounted) setState(() => _aPedir = false);
  }
}

/// O que vai na cópia: ícone, nome, o pormenor e o número.
class _Conteudo extends StatelessWidget {
  const _Conteudo({required this.linhas});

  final List<(String, String, String, int)> linhas;

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;
    return GrupoLinhas(
      linhas: [
        for (final (icone, titulo, detalhe, numero) in linhas)
          MergeSemantics(
            child: Container(
              constraints: const BoxConstraints(minHeight: 64),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Icone(icone, cor: cores.verde, tamanho: 24),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(titulo, style: context.letra.tituloCartao),
                        Text(detalhe, style: context.letra.corpo),
                      ],
                    ),
                  ),
                  Text('$numero', style: context.letra.tituloCartao),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
