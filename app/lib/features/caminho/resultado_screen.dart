import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/nivel_trilha.dart';
import '../../design/design.dart';
import '../lembretes/pedir_lembrete.dart';
import 'controlador_caminho.dart';
import 'data/repositorio_passos.dart';
import 'domain/caminho.dart';
import 'domain/passo.dart';
import 'domain/textos_fim.dart';
import 'widgets/bolinhas_passos.dart';
import 'widgets/marcas_certas.dart';
import 'widgets/niveis_resultado.dart';
import 'widgets/pecas_fim.dart';

/// O resultado de uma Marra (`13-quiz-e-passos`, 5 a 9): passou, ainda
/// não, passou de nível ou acabou. O × e o botão voltar levam ao caminho,
/// nunca à última pergunta. Da primeira vez que passa, pergunta antes pelo
/// lembrete.
class EcraResultado extends ConsumerWidget {
  const EcraResultado({super.key, required this.disciplina});

  final String disciplina;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fim = fimDe(ref, disciplina);
    if (fim == null) return SemLicao(disciplina: disciplina);
    final regras =
        ref.watch(regrasPassosProvider).value ?? const RegrasPassos();
    final progresso = ref.watch(caminhoProvider(disciplina));
    final textos = textosDoFim(fim, paraPassar: regras.certasParaPassar);
    final tipo = fim.tipo;
    final resultado = fim.resultado;

    void fazer(AccaoFim accao, {bool principal = false}) =>
        _fazer(context, ref, fim, accao, principal: principal);
    void fechar() => context.go(Rotas.caminho(disciplina));

    final cabecalho = textos.cabecalho;
    final texto = textos.texto;
    final fraseNivel = textos.fraseNivel;
    final cor = tipo.deNivel
        ? CorCabeca.nivel
        : tipo.passou
        ? CorCabeca.passou
        : CorCabeca.aindaNao;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) fechar();
      },
      child: Scaffold(
        backgroundColor: context.cores.fundo,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CabecaResultado(
                      cor: cor,
                      subtitulo: textos.subtitulo,
                      titulo: textos.titulo,
                      corpo: textos.corpo,
                      dondo: tipo.passou
                          ? EstadoDondo.festeja
                          : EstadoDondo.explica,
                      pose: tipo.passou ? null : PoseDondo.pensa,
                      onFechar: fechar,
                      fundo: fraseNivel != null
                          // A frase fica mais acima do fundo que as marcas.
                          ? Padding(
                              padding: const EdgeInsets.only(bottom: 28),
                              child: Text(
                                fraseNivel,
                                style: _fraseNivel.copyWith(
                                  color: cor.letra(context.cores),
                                ),
                              ),
                            )
                          : MarcasCertas(
                              certas: resultado.certas,
                              total: resultado.total,
                              paraPassar: regras.certasParaPassar,
                              acesa: tipo.passou
                                  ? CorExtra.branco
                                  : Cor.laranja,
                              apagada: tipo.passou
                                  ? CorExtra.brancoTrilho
                                  : CorExtra.branco,
                              texto: cor.letra(context.cores),
                            ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        Margem.ecra,
                        28,
                        Margem.ecra,
                        24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (cabecalho != null)
                            Semantics(
                              header: true,
                              child: Text(
                                cabecalho,
                                style: _cabecalho(context),
                              ),
                            ),
                          if (texto != null) ...[
                            const SizedBox(height: 6),
                            Text(texto, style: _texto(context)),
                          ],
                          if (tipo.deNivel)
                            NiveisResultado(
                              estados: _estadosNiveis(fim, progresso),
                              passosPorNivel: regras.passosPorNivel,
                            )
                          else if (tipo != TipoFim.passasteSemMais) ...[
                            const SizedBox(height: 22),
                            BolinhasPassos(
                              estados: [
                                for (var n = 1; n <= regras.passosPorNivel; n++)
                                  progresso.estadoDoPasso(fim.nivel, n),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  Margem.ecra,
                  8,
                  Margem.ecra,
                  8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Botao(
                      textos.principal.texto,
                      onTap: () =>
                          fazer(textos.principal.accao, principal: true),
                    ),
                    const SizedBox(height: 8),
                    Botao.texto(
                      textos.segunda.texto,
                      onTap: () => fazer(textos.segunda.accao),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static TextStyle _cabecalho(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 22,
    fontWeight: FontWeight.w800,
    height: 1.2,
    letterSpacing: -0.6,
    color: context.cores.texto,
  );

  static TextStyle _texto(BuildContext context) => TextStyle(
    fontFamily: Letra.familia,
    fontSize: 17,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: context.cores.textoSecundario,
  );

  static const _fraseNivel = TextStyle(
    fontFamily: Letra.familia,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.25,
  );

  /// Os níveis no cartão: os acabados com o visto; o seguinte ao que
  /// acabou aberto (ou «Em breve», se ainda não está escrito); os outros
  /// fechados.
  static Map<NivelTrilha, EstadoNivelFim> _estadosNiveis(
    FimLicao fim,
    ProgressoCaminho progresso,
  ) => {
    for (final nivel in NivelTrilha.values)
      nivel: progresso.estadoDoNivel(nivel) == EstadoNivel.concluido
          ? EstadoNivelFim.feito
          : nivel == fim.nivel.seguinte
          ? (fim.tipo == TipoFim.passasteNivel
                ? EstadoNivelFim.aberto
                : EstadoNivelFim.emBreve)
          : EstadoNivelFim.fechado,
  };

  void _fazer(
    BuildContext context,
    WidgetRef ref,
    FimLicao fim,
    AccaoFim accao, {
    required bool principal,
  }) {
    final destino = switch (accao) {
      AccaoFim.passoSeguinte => Rotas.caminho(disciplina, andou: fim.avancou),
      AccaoFim.inicio => Rotas.inicio,
      AccaoFim.rever => null,
      AccaoFim.tentarOutraVez => Rotas.licao(
        disciplina,
        fim.nivel,
        fim.resultado.no,
      ),
      AccaoFim.verQuadro => Rotas.percebe(
        disciplina,
        fim.nivel,
        fim.resultado.no,
      ),
      AccaoFim.comecarNivel => Rotas.percebe(
        disciplina,
        fim.nivel.seguinte ?? fim.nivel,
        0,
      ),
      AccaoFim.outraDisciplina => Rotas.disciplinas,
      AccaoFim.repetirDisciplina => Rotas.caminho(disciplina),
    };
    if (destino == null) {
      context.push(Rotas.rever(disciplina));
      return;
    }
    // O botão principal, da primeira vez que passa um passo: o lembrete
    // (uma só vez).
    if (fim.avancou && principal) {
      seguirComLembrete(
        context,
        ref,
        depois: destino,
        disciplina: disciplina,
        // O `no` começa em 0; o passo 1 é o 0.
        passo: fim.resultado.no + 1,
      );
    } else {
      context.go(destino);
    }
  }
}
