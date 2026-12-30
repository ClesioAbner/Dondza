import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/apoio.dart';
import '../../core/conta/controlador_conta.dart';
import '../../core/partilha.dart';
import '../../core/versao_app.dart';
import '../../design/design.dart';
import '../estudo/data/repositorio_estudo.dart';
import '../legal/texto_legal.dart';

/// Privacidade e termos (`7-privacidade-e-termos`), aberta nas Definições.
/// Três grupos de linhas finas, sem cartões: o que se lê, os dados da
/// pessoa e os créditos. Em baixo, a versão verdadeira da app.
class EcraPrivacidade extends ConsumerStatefulWidget {
  const EcraPrivacidade({super.key});

  /// Os textos de «Para ler» (os créditos ficam em «Sobre»).
  static const paraLer = [
    TextoLegal.privacidade,
    TextoLegal.termos,
    TextoLegal.regras,
    TextoLegal.encarregados,
  ];

  @override
  ConsumerState<EcraPrivacidade> createState() => _EstadoPrivacidade();
}

class _EstadoPrivacidade extends ConsumerState<EcraPrivacidade> {
  static const _entreGrupos = 36.0;

  /// «Ler documentos com IA»: a autorização guardada no repositório.
  late bool _ia = ref.read(repositorioEstudoProvider).consentiu;

  /// Desligar apaga a autorização já; ligar mostra primeiro
  /// `0-antes-de-enviar`, e só liga se a pessoa concordar.
  Future<void> _mudarIa(bool ligar) async {
    final repositorio = ref.read(repositorioEstudoProvider);
    if (!ligar) {
      setState(() => _ia = false);
      await repositorio.retirarConsentimento();
      return;
    }
    final aceitou = await context.push<bool>(Rotas.estudoAntesDeEnviar);
    if (aceitou != true || !mounted) return;
    await repositorio.consentir();
    if (mounted) setState(() => _ia = true);
  }

  /// Sem servidor que mande o ficheiro, abre um e-mail para o apoio já
  /// escrito.
  Future<void> _pedirCopia() async {
    final email = ref.read(contaProvider).perfil?.email;
    try {
      await ref
          .read(partilhaProvider)
          .escreverEmail(
            para: Apoio.email,
            assunto: PedidosDados.assuntoCopia,
            texto: PedidosDados.textoCopia(email),
          );
    } on Object {
      if (mounted) avisarFalha(context, 'Não foi possível abrir o e-mail.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final versao = ref.watch(versaoAppProvider).value;
    return Scaffold(
      backgroundColor: Cor.fundo,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TopoTitulo(
              'Privacidade e termos',
              onVoltar: () => context.voltarOuIr(Rotas.definicoes),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  Margem.abas,
                  20,
                  Margem.abas,
                  24,
                ),
                children: [
                  ListaFina(
                    titulo: 'Para ler',
                    linhas: [
                      for (final texto in EcraPrivacidade.paraLer)
                        LinhaFina(
                          texto.titulo,
                          onTap: () => context.push(Rotas.legal(texto)),
                        ),
                    ],
                  ).entrar(context),
                  const SizedBox(height: _entreGrupos),
                  ListaFina(
                    titulo: 'Os teus dados',
                    linhas: [
                      LinhaFina(
                        'Ler documentos com IA',
                        subtitulo: 'Podes desligar quando quiseres',
                        fim: Interruptor(
                          ligado: _ia,
                          rotulo: 'Ler documentos com IA',
                          onChanged: _mudarIa,
                        ),
                      ),
                      LinhaFina(
                        'Pessoas bloqueadas',
                        onTap: () => context.push(Rotas.bloqueadas),
                      ),
                      LinhaFina(
                        'Pedir uma cópia dos meus dados',
                        onTap: _pedirCopia,
                      ),
                      LinhaFina(
                        'Apagar a conta',
                        onTap: () => context.push(Rotas.apagarConta),
                      ),
                    ],
                  ).entrar(context, atraso: const Duration(milliseconds: 60)),
                  const SizedBox(height: _entreGrupos),
                  ListaFina(
                    titulo: 'Sobre',
                    linhas: [
                      LinhaFina(
                        TextoLegal.creditos.titulo,
                        onTap: () =>
                            context.push(Rotas.legal(TextoLegal.creditos)),
                      ),
                    ],
                  ).entrar(context, atraso: const Duration(milliseconds: 120)),
                  if (versao != null) ...[
                    const SizedBox(height: 28),
                    Text(
                      'Dondza, versão $versao',
                      textAlign: TextAlign.center,
                      style: Letra.apoio.copyWith(
                        fontSize: 15,
                        color: Cor.textoSecundario,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
