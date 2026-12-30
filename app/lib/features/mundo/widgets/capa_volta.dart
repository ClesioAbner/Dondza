import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../design/design.dart';

/// A capa da Volta ao mundo (`0-capa`): o Dondo à porta do avião em ecrã
/// inteiro, o título, a frase e «Embarcar».
///
/// Na primeira vez fica até tocar em «Embarcar». Depois aparece 900 ms e
/// segue sozinha; um toque salta-a. Os textos entram a subir (sem
/// movimento, aparecem logo).
class CapaVolta extends StatefulWidget {
  const CapaVolta({
    super.key,
    required this.primeiraVez,
    required this.onSeguir,
    required this.onFechar,
  });

  final bool primeiraVez;
  final VoidCallback onSeguir;
  final VoidCallback onFechar;

  static const imagem = 'lugares/volta-capa.jpg';
  static const _sozinha = Duration(milliseconds: 900);

  @override
  State<CapaVolta> createState() => _CapaVoltaState();
}

class _CapaVoltaState extends State<CapaVolta> {
  Timer? _relogio;

  @override
  void initState() {
    super.initState();
    if (!widget.primeiraVez) {
      _relogio = Timer(CapaVolta._sozinha, widget.onSeguir);
    }
  }

  @override
  void dispose() {
    _relogio?.cancel();
    super.dispose();
  }

  void _saltar() {
    _relogio?.cancel();
    widget.onSeguir();
  }

  static final _titulo = Letra.tituloAba.copyWith(
    fontSize: 46,
    height: 1.05,
    letterSpacing: -1.8,
    color: Cor.sombraBotao,
  );
  static final _frase = Letra.destaque.copyWith(
    fontSize: 20,
    color: Cor.verdeEscuro,
  );

  @override
  Widget build(BuildContext context) {
    final conteudo = Stack(
      fit: StackFit.expand,
      children: [
        const Imagem(CapaVolta.imagem, ajuste: BoxFit.cover),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              Margem.abas - Topo.recuo,
              8,
              Margem.abas,
              16,
            ),
            // Com letra grande, a capa desliza em vez de transbordar.
            child: CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BotaoIcone(
                        icone: Icones.fechar,
                        rotulo: 'Fechar',
                        onTap: widget.onFechar,
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          Topo.recuo + 4,
                          18,
                          0,
                          0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              header: true,
                              child: Text('Volta ao mundo', style: _titulo),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Vamos juntos nessa viagem, bro.',
                              style: _frase,
                            ),
                          ],
                        ).entrar(context),
                      ),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          Topo.recuo + 4,
                          0,
                          0,
                          20,
                        ),
                        child:
                            Text(
                              'O Dondo leva-te a conhecer lugares e culturas. '
                              'A primeira paragem é Moçambique.',
                              style: Letra.corpo.copyWith(
                                fontSize: 18,
                                color: Cor.texto,
                              ),
                            ).entrar(
                              context,
                              atraso: const Duration(milliseconds: 80),
                            ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: Topo.recuo),
                        child: Botao('Embarcar', onTap: _saltar),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
    if (widget.primeiraVez) return conteudo;
    // Depois da primeira vez, um toque em qualquer lado salta a capa.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _saltar,
      child: conteudo,
    );
  }
}
