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
import 'widgets/cartoes_legais.dart';

/// Privacidade e termos (`1-privacidade-e-termos`), aberta nas Definições:
/// os quatro cartões dos textos, com o Dondo no canto; «Os teus dados» num
/// cartão com contorno; os cartões Khanimambo e Créditos; em baixo, a versão
/// verdadeira da app.
class EcraPrivacidade extends ConsumerStatefulWidget {
  const EcraPrivacidade({super.key});

  @override
  ConsumerState<EcraPrivacidade> createState() => _EstadoPrivacidade();
}

class _EstadoPrivacidade extends ConsumerState<EcraPrivacidade> {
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
      backgroundColor: context.cores.fundo,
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
                  4,
                  Margem.abas,
                  24,
                ),
                children: [
                  CartoesLegais(
                    onAbrir: (texto) => context.push(Rotas.legal(texto)),
                  ).entrar(context),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Semantics(
                      header: true,
                      child: Text(
                        'Os teus dados',
                        style: context.letra.tituloAba.copyWith(
                          fontSize: 21,
                          letterSpacing: -0.8,
                        ),
                      ),
                    ),
                  ),
                  _comContorno(
                    ListaFina(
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
                    ),
                  ).entrar(context, atraso: const Duration(milliseconds: 60)),
                  const SizedBox(height: 12),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: CartaoContorno(
                            titulo: 'Khanimambo',
                            subtitulo: 'A quem ajudou',
                            onTap: () => context.push(Rotas.agradecimentos),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CartaoContorno(
                            titulo: 'Créditos',
                            subtitulo: 'Fotografias e licenças',
                            onTap: () =>
                                context.push(Rotas.legal(TextoLegal.creditos)),
                          ),
                        ),
                      ],
                    ),
                  ).entrar(context, atraso: const Duration(milliseconds: 120)),
                  if (versao != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      'Versão $versao',
                      textAlign: TextAlign.center,
                      style: context.letra.apoio.copyWith(
                        fontSize: 15,
                        color: context.cores.textoSecundario,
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

  /// O cartão branco com contorno de «Os teus dados».
  Widget _comContorno(Widget filho) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: context.cores.cartao,
        borderRadius: BorderRadius.circular(Raio.cartaoGrande),
        border: Border.all(color: context.cores.contorno),
      ),
      child: filho,
    );
  }
}
