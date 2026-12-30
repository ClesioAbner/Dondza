import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../design/design.dart';
import 'controlador_mundo.dart';
import 'domain/lugar.dart';
import 'domain/volta.dart';

/// Um lugar da Volta ao mundo (`9-volta-ao-mundo/2-lugar`), o mesmo ecrã
/// para os 34: a fotografia inteira, a província ou o país, o nome, três
/// factos, o crédito da foto (só quando a licença o pede) e «Responder a
/// 6 perguntas», ou «Faltam N perguntas» se já acertou algumas.
class EcraLugar extends ConsumerWidget {
  const EcraLugar({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final volta = ref.watch(voltaProvider);
    void voltar() => context.voltarOuIr(Rotas.mundo);
    return switch (volta) {
      AsyncValue(:final value?) => switch (value.lugar(id)) {
        final lugar? => _Lugar(lugar, faltam: _faltam(value, lugar)),
        // Um lugar que já não existe (ou por rever): volta à entrada.
        null => _Simples(child: ErroCarregar(onTentar: voltar)),
      },
      AsyncError() => _Simples(
        child: ErroCarregar(onTentar: () => ref.invalidate(voltaProvider)),
      ),
      _ => const _Simples(child: ACarregar()),
    };
  }
}

/// As que faltam; com o lugar feito (ou por começar), todas: responde-se
/// outra vez às 6.
int _faltam(VoltaAoMundo volta, Lugar lugar) {
  final faltam = volta.faltamDe(lugar).length;
  return faltam == 0 ? lugar.perguntas.length : faltam;
}

class _Simples extends StatelessWidget {
  const _Simples({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Cor.fundo,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Margem.ecra),
              child: Topo(onVoltar: () => context.voltarOuIr(Rotas.mundo)),
            ),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

class _Lugar extends StatelessWidget {
  const _Lugar(this.lugar, {required this.faltam});

  final Lugar lugar;
  final int faltam;

  String get _botao => switch (faltam) {
    _ when faltam == lugar.perguntas.length => 'Responder a $faltam perguntas',
    1 => 'Falta 1 pergunta',
    _ => 'Faltam $faltam perguntas',
  };

  /// A folha começa a 452 do cimo do ecrã; a foto vai por baixo dos cantos.
  static const _alturaFoto = 452.0;

  @override
  Widget build(BuildContext context) {
    final cimo = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Cor.fundo,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: _alturaFoto + Raio.folha,
                    child: Imagem(lugar.foto, ajuste: BoxFit.cover),
                  ),
                  SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          height: _alturaFoto,
                          child: _Cabeca(lugar: lugar, cimo: cimo),
                        ),
                        _Folha(lugar),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            ColoredBox(
              color: Cor.fundo,
              child: SafeArea(
                top: false,
                minimum: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Margem.ecra,
                    8,
                    Margem.ecra,
                    0,
                  ),
                  child: Botao(
                    _botao,
                    onTap: () => context.push(Rotas.perguntasLugar(lugar.id)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A seta branca e, em baixo, a província e o nome, sobre o véu da foto.
class _Cabeca extends StatelessWidget {
  const _Cabeca({required this.lugar, required this.cimo});

  final Lugar lugar;
  final double cimo;

  static final _nome = Letra.tituloAba.copyWith(
    fontSize: 34,
    height: 1.05,
    letterSpacing: -1.2,
    color: CorExtra.branco,
  );

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            CorExtra.veuFoto[1],
            CorExtra.veuFoto[2],
            CorExtra.veuFoto[2],
            CorExtra.veuFoto[1],
          ],
          stops: const [0, 0.25, 0.6, 1],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          Margem.ecra - Topo.recuo,
          cimo + 8,
          Margem.ecra,
          Raio.folha + 4,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BotaoIcone(
              icone: Icones.voltar,
              rotulo: 'Voltar',
              cor: CorExtra.branco,
              onTap: () => context.voltarOuIr(Rotas.mundo),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(left: Topo.recuo),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lugar.onde,
                    style: Letra.opcao.copyWith(color: CorExtra.branco),
                  ),
                  Semantics(
                    header: true,
                    child: Text(
                      lugar.nome,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: _nome,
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

/// A folha clara com os três factos e o crédito da fotografia.
class _Folha extends StatelessWidget {
  const _Folha(this.lugar);

  final Lugar lugar;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(0, -Raio.folha),
      child: Container(
        padding: const EdgeInsets.fromLTRB(Margem.ecra, 20, Margem.ecra, 0),
        decoration: const BoxDecoration(
          color: Cor.fundo,
          borderRadius: BorderRadius.vertical(top: Radius.circular(Raio.folha)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, facto) in lugar.factos.indexed) ...[
              if (i > 0) const Divider(height: 1, color: Cor.linha),
              _LinhaFacto(facto),
            ],
            if (lugar.mostraCredito) ...[
              const SizedBox(height: 16),
              Text(
                'Foto: ${lugar.credito}',
                style: Letra.apoio.copyWith(color: Cor.textoSecundario),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LinhaFacto extends StatelessWidget {
  const _LinhaFacto(this.facto);

  final Facto facto;

  static const _largura = 120.0;

  static final _destaque = Letra.tituloAba.copyWith(
    fontSize: 30,
    letterSpacing: -1,
    color: Cor.verde,
  );

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: _largura,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(facto.destaque, style: _destaque),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                facto.texto,
                style: Letra.opcao.copyWith(fontWeight: FontWeight.w400),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
