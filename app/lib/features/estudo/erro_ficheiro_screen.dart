import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../design/design.dart';
import 'domain/documento.dart';
import 'domain/estudo.dart';
import 'widgets/apontamentos.dart';
import 'widgets/folhas_estudo.dart';

/// «Não consegui ler este ficheiro.» (`12-ficheiro-ilegivel`): o ficheiro,
/// o Dondo e a frase do [problema] (fotografias, palavra-passe, mais de
/// 10 MB, vazio, sem internet). «Enviar outro» volta a escolher.
class EcraErroFicheiro extends ConsumerWidget {
  const EcraErroFicheiro({
    super.key,
    required this.problema,
    this.nome,
    this.paginas,
  });

  final ProblemaFicheiro problema;

  /// O ficheiro escolhido («Fotos do caderno.pdf»), se se sabe.
  final String? nome;
  final int? paginas;

  static TextStyle _titulo(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 35,
    fontWeight: FontWeight.w800,
    height: 1.08,
    letterSpacing: -1.4,
    color: context.cores.texto,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void voltar() => context.go(Rotas.estudar);
    final nome = this.nome;
    return EcraPasso(
      titulo: 'Nova sessão',
      onVoltar: voltar,
      filhos: [
        if (nome != null) ...[
          const SizedBox(height: 8),
          _Ficheiro(
            nome: nome,
            detalhe: [
              if (paginas case final n?) textoPaginas(n),
              problema.detalhe,
            ].join(', '),
          ),
        ],
        const Spacer(),
        const Center(
          child: ExcludeSemantics(
            child: DondoReaccao(EstadoDondo.explica, tamanho: 190),
          ),
        ),
        const SizedBox(height: 24),
        Semantics(
          header: true,
          child: Text(
            'Não consegui ler este ficheiro.',
            style: _titulo(context),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          problema.texto,
          style: context.letra.corpo.copyWith(
            fontSize: 17,
            height: 1.45,
            color: context.cores.textoSecundario,
          ),
        ),
        const Spacer(flex: 2),
      ],
      rodape: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Botao(
            'Enviar outro',
            onTap: () =>
                enviarDocumento(context, ref, abrir: AbrirSessao.substituir),
          ),
          const SizedBox(height: 8),
          Botao.texto('Voltar', onTap: voltar),
        ],
      ),
    );
  }
}

/// O ficheiro que não se leu: a miniatura, o nome e porquê.
class _Ficheiro extends StatelessWidget {
  const _Ficheiro({required this.nome, required this.detalhe});

  final String nome;
  final String detalhe;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Apontamentos(largura: 36),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tituloDoFicheiro(nome),
                style: context.letra.botao.copyWith(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: context.cores.texto,
                ),
              ),
              Text(
                detalhe,
                style: context.letra.apoio.copyWith(
                  fontSize: 14,
                  color: context.cores.textoSecundario,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
