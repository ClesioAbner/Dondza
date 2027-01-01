import 'dart:ui' as ui show Image, ImageFilter;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../design/design.dart';
import 'data/primeira_pagina.dart';
import 'domain/documento.dart';
import 'domain/estudo.dart';
import 'widgets/apontamentos.dart';
import 'widgets/folhas_estudo.dart';

/// «Não consegui ler este ficheiro» (`2-ficheiro-ilegivel`): a primeira
/// página que se enviou, desfocada, o nome e porquê. Se eram fotografias,
/// «Tira outra vez, assim» (com luz, direito, de perto); nos outros
/// problemas (palavra-passe, mais de 10 MB, vazio, sem internet), a frase
/// do [problema]. «Enviar outro» volta a escolher.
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

  static const titulo = 'Não consegui ler este ficheiro';

  static TextStyle _titulo(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 31,
    fontWeight: FontWeight.w800,
    height: 1.1,
    letterSpacing: -1.2,
    color: context.cores.texto,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void voltar() => context.go(Rotas.estudar);
    void enviarOutro() =>
        enviarDocumento(context, ref, abrir: AbrirSessao.substituir);
    final fotografias = problema == ProblemaFicheiro.fotografias;
    final nome = this.nome;
    return EcraPasso(
      titulo: 'Nova sessão',
      tituloGrande: true,
      onVoltar: voltar,
      filhos: [
        const SizedBox(height: 8),
        _Fotografia(
          imagem: ref.watch(paginaIlegivelProvider).value,
          nome: nome == null ? null : tituloDoFicheiro(nome),
          detalhe: [
            if (paginas case final n?) textoPaginas(n),
            problema.detalhe,
          ].join(', '),
        ),
        const SizedBox(height: 24),
        Semantics(header: true, child: Text(titulo, style: _titulo(context))),
        const SizedBox(height: 20),
        if (fotografias)
          const _Dicas()
        else
          Text(
            problema.texto,
            style: context.letra.corpo.copyWith(
              fontSize: 17,
              height: 1.45,
              color: context.cores.textoSecundario,
            ),
          ),
        const Spacer(),
      ],
      rodape: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Botao('Enviar outro', onTap: enviarOutro),
          const SizedBox(height: 8),
          if (fotografias)
            Botao.texto('Tenho o PDF original', onTap: enviarOutro)
          else
            Botao.texto('Voltar', onTap: voltar),
        ],
      ),
    );
  }
}

/// A primeira página, desfocada e inclinada sobre fundo escuro, com o
/// nome do ficheiro em baixo. Sem a página (um Word, ou ainda a desenhar),
/// uma folha de apontamentos no lugar dela.
class _Fotografia extends StatelessWidget {
  const _Fotografia({
    required this.imagem,
    required this.nome,
    required this.detalhe,
  });

  final ui.Image? imagem;
  final String? nome;
  final String detalhe;

  static const _altura = 192.0;
  static const _folha = 140.0;

  @override
  Widget build(BuildContext context) {
    final imagem = this.imagem;
    final nome = this.nome;
    final folha = imagem == null
        ? const Apontamentos(largura: _folha, linhas: 5)
        : RawImage(image: imagem, width: _folha, fit: BoxFit.fitWidth);
    return MergeSemantics(
      child: Container(
        height: _altura,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Raio.cartaoGrande),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: CorExtra.fotoEscura,
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // A fotografia não se lê em voz alta: o nome diz o que é.
            ExcludeSemantics(
              child: Align(
                alignment: const Alignment(0.05, -0.2),
                child: Transform.rotate(
                  angle: 0.12,
                  child: ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                    child: ColorFiltered(
                      colorFilter: const ColorFilter.mode(
                        Color(0x59000000),
                        BlendMode.srcATop,
                      ),
                      child: folha,
                    ),
                  ),
                ),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.center,
                  colors: [Color(0xF0171B18), Color(0x00171B18)],
                ),
              ),
            ),
            if (nome != null)
              Positioned(
                left: 17,
                right: 17,
                bottom: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nome,
                      style: context.letra.tituloCartao.copyWith(
                        color: CorExtra.branco,
                      ),
                    ),
                    Text(
                      detalhe,
                      style: context.letra.corpo.copyWith(
                        fontSize: 16,
                        color: CorExtra.brancoSuave,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// «Tira outra vez, assim»: três desenhos com o nome por baixo.
class _Dicas extends StatelessWidget {
  const _Dicas();

  static const _dicas = [
    ('ilegivel-luz', 'Com luz'),
    ('ilegivel-direito', 'Direito'),
    ('ilegivel-perto', 'De perto'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Tira outra vez, assim',
            style: context.letra.tituloCartao.copyWith(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: context.cores.texto,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, (desenho, texto)) in _dicas.indexed) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: Column(
                  children: [
                    Ilustracao(
                      desenho,
                      largura: 111,
                      altura: 118,
                      parteDoEcra: 0.18,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      texto,
                      textAlign: TextAlign.center,
                      style: context.letra.corpo.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: context.cores.texto,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
