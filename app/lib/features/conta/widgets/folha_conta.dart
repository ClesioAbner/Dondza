import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/rotas.dart';
import '../../../design/design.dart';
import 'simbolos_redes.dart';

/// Como se quer entrar, escolhido na folha da Capa.
enum EscolhaConta { google, facebook, email }

/// A folha da Capa: «Cria a tua conta» (Começar) ou «Entra na tua conta»
/// (Já tenho conta), com Google, Facebook ou o email. Os três caminhos são
/// os mesmos nos dois casos: quem já tem conta entra, quem não tem cria-a.
///
/// Devolve a escolha, ou `null` se a pessoa fechou a folha. Quem abre a
/// folha segue o caminho, porque a folha já fechou quando ele começa.
Future<EscolhaConta?> abrirFolhaConta(
  BuildContext context, {
  bool jaTemConta = false,
}) {
  return abrirFolhaCom<EscolhaConta>(
    context,
    (_) => _FolhaConta(jaTemConta: jaTemConta),
  );
}

class _FolhaConta extends StatefulWidget {
  const _FolhaConta({required this.jaTemConta});

  final bool jaTemConta;

  @override
  State<_FolhaConta> createState() => _EstadoFolhaConta();
}

class _EstadoFolhaConta extends State<_FolhaConta> {
  late bool _jaTemConta = widget.jaTemConta;

  void _escolher(EscolhaConta escolha) => Navigator.of(context).pop(escolha);

  @override
  Widget build(BuildContext context) {
    return Folha(
      titulo: _jaTemConta ? 'Entra na tua conta' : 'Cria a tua conta',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _jaTemConta
                ? 'Usa a mesma forma com que criaste a conta.'
                : 'O teu progresso fica guardado.',
            style: Letra.corpo.copyWith(color: Cor.textoSecundario),
          ),
          const SizedBox(height: 20),
          Botao.contorno(
            'Continuar com Google',
            simbolo: const SimboloGoogle(),
            onTap: () => _escolher(EscolhaConta.google),
          ),
          const SizedBox(height: 12),
          Botao.contorno(
            'Continuar com Facebook',
            simbolo: const SimboloFacebook(),
            onTap: () => _escolher(EscolhaConta.facebook),
          ),
          const SizedBox(height: 12),
          Botao.contorno(
            'Continuar com email',
            simbolo: const Icone(Icones.email, cor: Cor.texto, tamanho: 20),
            onTap: () => _escolher(EscolhaConta.email),
          ),
          const SizedBox(height: 8),
          const _Termos(),
          _Trocar(
            jaTemConta: _jaTemConta,
            onTap: () => setState(() => _jaTemConta = !_jaTemConta),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

/// «Ao continuar aceitas os Termos e a Política de privacidade.» As duas
/// ligações abrem o texto por cima da folha; voltar regressa a ela.
class _Termos extends StatelessWidget {
  const _Termos();

  @override
  Widget build(BuildContext context) {
    final estilo = Letra.pequena.copyWith(
      fontWeight: FontWeight.w400,
      color: Cor.textoSecundario,
    );
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('Ao continuar aceitas os ', style: estilo),
        _Ligacao('Termos', estilo: estilo, rota: Rotas.termos),
        Text(' e a ', style: estilo),
        _Ligacao(
          'Política de privacidade',
          estilo: estilo,
          rota: Rotas.politicaPrivacidade,
        ),
        Text('.', style: estilo),
      ],
    );
  }
}

/// Uma palavra sublinhada que abre [rota], com 48 de altura para o dedo.
class _Ligacao extends StatelessWidget {
  const _Ligacao(this.texto, {required this.estilo, required this.rota});

  final String texto;
  final TextStyle estilo;
  final String rota;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: () => context.push(rota),
      rotulo: texto,
      child: SizedBox(
        height: Altura.toque,
        child: Center(
          widthFactor: 1,
          child: Text(
            texto,
            style: estilo.copyWith(
              decoration: TextDecoration.underline,
              color: Cor.verdeEscuro,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

/// «Já tens conta? Entrar» ou «Ainda não tens conta? Criar»: muda o título
/// da folha, os botões ficam os mesmos.
class _Trocar extends StatelessWidget {
  const _Trocar({required this.jaTemConta, required this.onTap});

  final bool jaTemConta;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final estilo = Letra.corpo.copyWith(fontSize: 14);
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
                  text: jaTemConta ? 'Criar' : 'Entrar',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Cor.verdeEscuro,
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
