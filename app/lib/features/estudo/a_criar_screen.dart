import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import 'controlador_criacao.dart';
import 'data/repositorio_estudo.dart';
import 'domain/estudo.dart';
import 'widgets/folhas_estudo.dart';
import 'widgets/pagina_a_ler.dart';
import 'widgets/redirecionar.dart';

/// A criar: a primeira página do documento a ser lida e «A ler os teus
/// apontamentos». Os números («3 de 12 páginas lidas») só aparecem se o
/// servidor os der: aqui não se inventam.
///
/// A seta sai sem cancelar: a sessão aparece em Estudar quando estiver
/// pronta. «Cancelar» cancela. Com as perguntas prontas e o ecrã à vista,
/// abre a primeira.
class EcraACriar extends ConsumerWidget {
  const EcraACriar({super.key});

  void _cancelar(BuildContext context, WidgetRef ref) {
    context.voltarOuIr(Rotas.estudar);
    ref.read(controladorCriacaoProvider.notifier).cancelar();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final criacao = ref.watch(controladorCriacaoProvider);
    final cancelar = Botao.texto(
      'Cancelar',
      onTap: () => _cancelar(context, ref),
    );
    return switch (criacao) {
      null => const Redirecionar(Rotas.estudar),
      Pronta(:final documento) => Redirecionar(Rotas.estudoDoc(documento.id)),
      ACriar(:final lido, :final progresso) => EcraPasso(
        titulo: 'A criar',
        onVoltar: () => context.voltarOuIr(Rotas.estudar),
        filhos: [
          const SizedBox(height: 24),
          Center(child: PaginaALer(texto: lido.paginas.firstOrNull ?? '')),
          const SizedBox(height: 36),
          Semantics(
            liveRegion: true,
            header: true,
            child: Text(
              'A ler os teus apontamentos',
              style: Letra.tituloAba.copyWith(
                fontSize: 34,
                fontWeight: FontWeight.w900,
                letterSpacing: -1.4,
                height: 1.1,
              ),
            ),
          ),
          if (progresso != null)
            _Progresso(progresso)
          else ...[
            const SizedBox(height: 12),
            Text(
              'Podes sair: a sessão aparece em Estudar quando estiver '
              'pronta.',
              style: Letra.corpo.copyWith(fontSize: 16),
            ),
          ],
          const Spacer(),
          const SizedBox(height: 16),
        ],
        rodape: cancelar,
      ),
      Falhou(erro: SemPerguntas()) => EcraPasso(
        titulo: 'A criar',
        onVoltar: () => context.voltarOuIr(Rotas.estudar),
        filhos: const [
          Spacer(),
          BlocoMascote(
            imagem: 'masc_ups.png',
            tamanho: 180,
            titulo: 'Sem perguntas neste ficheiro',
            texto:
                'Não encontrámos matéria para perguntas. Experimenta outros '
                'apontamentos.',
          ),
          Spacer(),
        ],
        rodape: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Botao(
              'Escolher outro ficheiro',
              relevo: true,
              onTap: () =>
                  enviarDocumento(context, ref, abrir: AbrirSessao.substituir),
            ),
            const SizedBox(height: 8),
            cancelar,
          ],
        ),
      ),
      Falhou() => EcraPasso(
        titulo: 'A criar',
        onVoltar: () => context.voltarOuIr(Rotas.estudar),
        filhos: [
          const Spacer(),
          ErroCarregar(
            onTentar: () =>
                ref.read(controladorCriacaoProvider.notifier).tentarOutraVez(),
          ),
          const Spacer(),
        ],
        rodape: cancelar,
      ),
    };
  }
}

/// «3 de 12 páginas lidas», «4 de 10 perguntas prontas».
class _Progresso extends StatelessWidget {
  const _Progresso(this.progresso);

  final ProgressoCriacao progresso;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Divider(height: 1, color: Cor.linha),
          const SizedBox(height: 22),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _Numero(
                  '${progresso.paginasLidas} de ${progresso.paginas}',
                  'páginas lidas',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _Numero(
                  '${progresso.prontas} de ${progresso.perguntas}',
                  'perguntas prontas',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Numero extends StatelessWidget {
  const _Numero(this.numero, this.legenda);

  final String numero;
  final String legenda;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$numero $legenda',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            numero,
            style: Letra.tituloAba.copyWith(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              letterSpacing: -1.2,
            ),
          ),
          const SizedBox(height: 2),
          Text(legenda, style: Letra.corpo.copyWith(fontSize: 16)),
        ],
      ),
    );
  }
}
