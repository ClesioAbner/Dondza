import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/imagens.dart';
import '../../design/design.dart';
import 'widgets/fotos_alternadas.dart';

/// Capa: fotos de jovens a jogar que se vão trocando, o nome, a frase e
/// os dois caminhos: «Começar» (apresentação) e «Já tenho conta» (Login).
class EcraCapa extends StatelessWidget {
  const EcraCapa({super.key});

  /// As 5 fotos, pela ordem dos HTML, com o seu `object-position`.
  static final _fotos = <FotoFundo>[
    (
      caminho: Imagens.file('splash_laranja.jpg'),
      enquadramento: const Alignment(0, -0.56),
    ),
    (
      caminho: Imagens.file('capa_afro.jpg'),
      enquadramento: const Alignment(0, -0.2),
    ),
    (
      caminho: Imagens.file('cartaz_rapaz.jpg'),
      enquadramento: const Alignment(0, -0.6),
    ),
    (
      caminho: Imagens.file('cartaz_capulana.jpg'),
      enquadramento: const Alignment(0, -0.6),
    ),
    (
      caminho: Imagens.file('cartaz_vitoria.jpg'),
      enquadramento: const Alignment(0, -0.6),
    ),
  ];

  /// `linear-gradient(#0B1A1299, #0B1A1200 24%, #0B1A1200 45%, #0B1A12D9
  /// 72%, #0B1A12F7)`: escuro em cima e em baixo, para o texto se ler.
  static const _veu = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0x990B1A12),
      Color(0x000B1A12),
      Color(0x000B1A12),
      Color(0xD90B1A12),
      Color(0xF70B1A12),
    ],
    stops: [0, 0.24, 0.45, 0.72, 1],
  );

  static const _atrasoTitulo = Duration(milliseconds: 150);
  static const _atrasoFrase = Duration(milliseconds: 250);
  static const _atrasoComecar = Duration(milliseconds: 350);
  static const _atrasoConta = Duration(milliseconds: 420);

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: CorExtra.noite,
        body: Stack(
          fit: StackFit.expand,
          children: [
            FotosAlternadas(
              fotos: _fotos,
              descricao: 'Jovem a jogar no telemóvel',
            ),
            const DecoratedBox(decoration: BoxDecoration(gradient: _veu)),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  Margem.ecra,
                  12,
                  Margem.ecra,
                  8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Row(
                      children: [
                        SimboloDondza(),
                        SizedBox(width: 10),
                        PalavraDondza(cor: CorExtra.branco),
                      ],
                    ).entrar(context),
                    const Spacer(),
                    Semantics(
                      header: true,
                      child: Text(
                        'Aprende a jogar,\num pouco por dia.',
                        style: Letra.pergunta.copyWith(
                          fontSize: 34,
                          height: 1.12,
                          letterSpacing: -0.85,
                          color: CorExtra.branco,
                        ),
                      ),
                    ).entrar(context, atraso: _atrasoTitulo),
                    const SizedBox(height: 12),
                    Text(
                      'Treina sozinho ou desafia os teus colegas.',
                      style: Letra.corpo.copyWith(color: CorExtra.brancoSuave),
                    ).entrar(context, atraso: _atrasoFrase),
                    const SizedBox(height: 24),
                    Botao.branco(
                      'Começar',
                      onTap: () => context.push(Rotas.walk(1)),
                    ).entrar(context, atraso: _atrasoComecar),
                    const SizedBox(height: 10),
                    Botao.contornoClaro(
                      'Já tenho conta',
                      onTap: () => context.push(Rotas.login),
                    ).entrar(context, atraso: _atrasoConta),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
