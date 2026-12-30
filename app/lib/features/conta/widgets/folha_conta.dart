import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/rotas.dart';
import '../../../core/conta/perfil.dart';
import '../../../core/conta/repositorio_conta.dart';
import '../../../design/design.dart';
import 'botao_metodo.dart';
import 'painel_conta.dart';
import 'simbolos_redes.dart';

/// O que saiu da folha da Capa.
sealed class SaidaFolha {
  const SaidaFolha();
}

/// «Continuar com email»: segue para o Email.
final class PeloEmail extends SaidaFolha {
  const PeloEmail();
}

/// Google ou Facebook, já respondido: com [perfil] a pessoa tinha conta e
/// entra; sem ele, segue para o Nome (o rascunho já tem o nome da rede).
final class PelaRede extends SaidaFolha {
  const PelaRede(this.rede, this.perfil);

  final RedeSocial rede;
  final Perfil? perfil;
}

/// A folha da Capa (`12-conta/1-criar-conta` e `2-entrar`): «Cria a tua
/// conta» (Começar) ou «Entra na tua conta» (Já tenho conta), com Google,
/// Facebook ou o email. Os três caminhos são os mesmos nos dois casos:
/// quem já tem conta entra, quem não tem cria-a; nunca se manda voltar.
///
/// Com Google ou Facebook a folha fica aberta e o botão mostra um
/// indicador até a rede responder ([perguntarRede]). Devolve a saída, ou
/// `null` se a pessoa fechou a folha.
Future<SaidaFolha?> abrirFolhaConta(
  BuildContext context, {
  bool jaTemConta = false,
  required Future<Perfil?> Function(RedeSocial rede) perguntarRede,
}) {
  return abrirFolhaCom<SaidaFolha>(
    context,
    (_) => _FolhaConta(jaTemConta: jaTemConta, perguntarRede: perguntarRede),
    // A fotografia da Capa vê-se limpa por cima da folha, como no PNG.
    veu: _veu,
  );
}

const _veu = Color(0x1F0B1A12);

class _FolhaConta extends StatefulWidget {
  const _FolhaConta({required this.jaTemConta, required this.perguntarRede});

  final bool jaTemConta;
  final Future<Perfil?> Function(RedeSocial rede) perguntarRede;

  @override
  State<_FolhaConta> createState() => _EstadoFolhaConta();
}

class _EstadoFolhaConta extends State<_FolhaConta> {
  late bool _jaTemConta = widget.jaTemConta;

  /// A rede que está a responder; enquanto responde, os outros botões
  /// ficam presos.
  RedeSocial? _aEntrar;
  bool _semRede = false;

  Future<void> _rede(RedeSocial rede) async {
    setState(() {
      _aEntrar = rede;
      _semRede = false;
    });
    final Perfil? perfil;
    try {
      perfil = await widget.perguntarRede(rede);
    } on Object {
      if (mounted) {
        setState(() {
          _aEntrar = null;
          _semRede = true;
        });
      }
      return;
    }
    if (mounted) Navigator.of(context).pop(PelaRede(rede, perfil));
  }

  VoidCallback? _seLivre(VoidCallback accao) => _aEntrar == null ? accao : null;

  @override
  Widget build(BuildContext context) {
    return Folha(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          Semantics(
            header: true,
            child: Text(
              _jaTemConta ? 'Entra na tua conta' : 'Cria a tua conta',
              style: EstiloConta.titulo(context),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _jaTemConta
                ? 'Usa a mesma forma da última vez.'
                : 'O teu progresso fica guardado.',
            style: EstiloConta.texto(context),
          ),
          const SizedBox(height: 24),
          BotaoMetodo(
            texto: 'Continuar com Google',
            simbolo: const SimboloGoogle(),
            aEntrar: _aEntrar == RedeSocial.google,
            onTap: _seLivre(() => _rede(RedeSocial.google)),
          ),
          const SizedBox(height: 12),
          BotaoMetodo(
            texto: 'Continuar com Facebook',
            simbolo: const SimboloFacebook(),
            aEntrar: _aEntrar == RedeSocial.facebook,
            onTap: _seLivre(() => _rede(RedeSocial.facebook)),
          ),
          const SizedBox(height: 12),
          BotaoMetodo(
            texto: 'Continuar com email',
            simbolo: Icone(Icones.email, cor: context.cores.texto, tamanho: 22),
            onTap: _seLivre(() => Navigator.of(context).pop(const PeloEmail())),
          ),
          if (_semRede) const AvisoErro(AvisoErro.semInternet),
          const SizedBox(height: 4),
          const _Termos(),
          _Trocar(
            jaTemConta: _jaTemConta,
            onTap: _seLivre(() => setState(() => _jaTemConta = !_jaTemConta)),
          ),
        ],
      ),
    );
  }
}

/// «Ao continuar aceitas os Termos / e a Política de privacidade.», em duas
/// linhas a 20 uma da outra. Cada ligação tem 48 de altura para o dedo, por
/// isso as linhas sobrepõem-se: a de cima fica por cima, e só as ligações
/// recebem toques. As ligações abrem o texto por cima da folha.
class _Termos extends StatelessWidget {
  const _Termos();

  static const _entreLinhas = 20.0;

  @override
  Widget build(BuildContext context) {
    final estilo = context.letra.corpo.copyWith(fontSize: 14, height: 1.3);
    return SizedBox(
      height: Altura.toque + _entreLinhas,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: _entreLinhas,
            height: Altura.toque,
            child: _Linha(
              antes: 'e a ',
              ligacao: 'Política de privacidade',
              depois: '.',
              rota: Rotas.politicaPrivacidade,
              estilo: estilo,
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: Altura.toque,
            child: _Linha(
              antes: 'Ao continuar aceitas os ',
              ligacao: 'Termos',
              rota: Rotas.termos,
              estilo: estilo,
            ),
          ),
        ],
      ),
    );
  }
}

/// Uma linha dos termos: texto, a ligação sublinhada (48 de altura) e o
/// resto.
class _Linha extends StatelessWidget {
  const _Linha({
    required this.antes,
    required this.ligacao,
    required this.rota,
    required this.estilo,
    this.depois = '',
  });

  final String antes;
  final String ligacao;
  final String depois;
  final String rota;
  final TextStyle estilo;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IgnorePointer(child: Text(antes, style: estilo)),
        Tocavel(
          onTap: () => context.push(rota),
          rotulo: ligacao,
          child: SizedBox(
            height: Altura.toque,
            child: Center(
              widthFactor: 1,
              child: Text(
                ligacao,
                style: estilo.copyWith(
                  color: context.cores.texto,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ),
        if (depois.isNotEmpty)
          IgnorePointer(child: Text(depois, style: estilo)),
      ],
    );
  }
}

/// «Já tens conta? Entrar» ou «Ainda não tens conta? Criar conta»: muda o
/// título da folha, os botões ficam os mesmos.
class _Trocar extends StatelessWidget {
  const _Trocar({required this.jaTemConta, required this.onTap});

  final bool jaTemConta;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final estilo = context.letra.corpo.copyWith(fontSize: 17, height: 1.3);
    return Tocavel(
      onTap: onTap,
      child: SizedBox(
        height: Altura.toque,
        child: Center(
          child: Text.rich(
            TextSpan(
              style: estilo,
              children: [
                TextSpan(
                  text: jaTemConta
                      ? 'Ainda não tens conta? '
                      : 'Já tens conta? ',
                ),
                TextSpan(
                  text: jaTemConta ? 'Criar conta' : 'Entrar',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: context.cores.verdeEscuro,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
