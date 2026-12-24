import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/account/repositorio_conta.dart';
import '../../core/imagens.dart';
import '../../design/design.dart';
import 'acoes_conta.dart';
import 'widgets/simbolos_redes.dart';

/// Login: «Cria a tua conta», com Google, Facebook ou o número. Login
/// obrigatório: sem conta não se joga.
class EcraLogin extends ConsumerWidget {
  const EcraLogin({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return EcraPasso(
      fundo: CorExtra.branco,
      onVoltar: () => context.popOrGo(Rotas.capa),
      filhos: [
        const Spacer(),
        Center(
          child: Image.asset(
            Imagens.mascot('ola'),
            width: 196,
            height: 196,
            fit: BoxFit.contain,
            semanticLabel: 'Dondo',
          ).flutuar(context),
        ),
        const SizedBox(height: 20),
        const TituloEcra('Cria a tua conta', centrado: true),
        const SizedBox(height: 10),
        const SubtituloEcra(
          'Precisas de entrar para jogar. Assim o teu percurso fica guardado.',
          centrado: true,
        ),
        const Spacer(),
      ],
      rodape: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          Botao.contorno(
            'Continuar com Google',
            simbolo: const SimboloGoogle(),
            onTap: () => ref.entrarComRede(context, RedeSocial.google),
          ),
          const SizedBox(height: 12),
          Botao.contorno(
            'Continuar com Facebook',
            simbolo: const SimboloFacebook(),
            onTap: () => ref.entrarComRede(context, RedeSocial.facebook),
          ),
          const SizedBox(height: 12),
          Botao(
            'Continuar com o número',
            relevo: true,
            onTap: () => context.push(Rotas.numero),
          ),
          const SizedBox(height: 14),
          const _Termos(),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

/// «Ao continuar aceitas os Termos e a Política de privacidade.»
class _Termos extends StatelessWidget {
  const _Termos();

  @override
  Widget build(BuildContext context) {
    const sublinhado = TextStyle(decoration: TextDecoration.underline);
    return Text.rich(
      TextSpan(
        style: Letra.pequena.copyWith(
          fontWeight: FontWeight.w400,
          color: Cor.textoSecundario,
        ),
        children: const [
          TextSpan(text: 'Ao continuar aceitas os '),
          TextSpan(text: 'Termos', style: sublinhado),
          TextSpan(text: ' e a '),
          TextSpan(text: 'Política de privacidade', style: sublinhado),
          TextSpan(text: '.'),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
