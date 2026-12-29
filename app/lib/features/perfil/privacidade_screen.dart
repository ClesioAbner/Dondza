import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/definicoes/definicoes.dart';
import '../../core/definicoes/repositorio_definicoes.dart';
import '../../design/design.dart';

/// Privacidade e dados (Definições):
/// quem pode desafiar, o que os outros vêem, a nota do Dondo sobre as
/// batalhas e o que a app guarda. O fluxo não a desenha: segue os grupos
/// das Definições.
class EcraPrivacidade extends ConsumerWidget {
  const EcraPrivacidade({super.key});

  static const _entreGrupos = 18.0;
  static const _atraso = Duration(milliseconds: 60);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final escolhas = ref.watch(definicoesProvider);
    final mudar = ref.read(definicoesProvider.notifier).actualizar;
    return EcraPasso(
      titulo: 'Privacidade e dados',
      onVoltar: () => context.voltarOuIr(Rotas.definicoes),
      filhos: [
        const SizedBox(height: 8),
        const TituloGrupo('Quem te pode desafiar'),
        Segmentos(
          escolhida: escolhas.quemDesafia.index,
          opcoes: [for (final q in QuemDesafia.values) Segmento(q.texto)],
          onEscolher: (i) =>
              mudar((d) => d.copyWith(quemDesafia: QuemDesafia.values[i])),
        ).entrar(context),
        const SizedBox(height: _entreGrupos),
        GrupoLinhas(
          titulo: 'O que os outros vêem',
          linhas: [
            _interruptor(
              icone: Icones.trofeu,
              titulo: 'Aparecer na liga',
              ligado: escolhas.mostrarNaLiga,
              onChanged: (v) => mudar((d) => d.copyWith(mostrarNaLiga: v)),
            ),
            _interruptor(
              icone: Icones.pessoas,
              titulo: 'Perfil só para amigos',
              ligado: escolhas.perfilSoAmigos,
              onChanged: (v) => mudar((d) => d.copyWith(perfilSoAmigos: v)),
            ),
            _interruptor(
              icone: Icones.perfil,
              titulo: 'Mostrar a classe',
              ligado: escolhas.mostrarClasse,
              onChanged: (v) => mudar((d) => d.copyWith(mostrarClasse: v)),
            ),
          ],
        ).entrar(context, atraso: _atraso),
        const SizedBox(height: _entreGrupos),
        const _NotaDondo().entrar(context, atraso: _atraso * 2),
        const SizedBox(height: _entreGrupos),
        const TituloGrupo('Os teus dados'),
        const _Dados().entrar(context, atraso: _atraso * 3),
        const SizedBox(height: _entreGrupos),
        GrupoLinhas(
          titulo: 'Fotografias',
          linhas: [
            LinhaGrupo(
              icone: Icones.globo,
              titulo: 'Créditos das fotografias',
              onTap: () => context.push(Rotas.creditos),
            ),
          ],
        ).entrar(context, atraso: _atraso * 4),
        const SizedBox(height: 8),
        const Spacer(),
        Botao.textoPerigo(
          'Apagar conta',
          onTap: () => context.push(Rotas.apagarConta),
        ),
      ],
    );
  }

  LinhaGrupo _interruptor({
    required String icone,
    required String titulo,
    required bool ligado,
    required ValueChanged<bool> onChanged,
  }) {
    return LinhaGrupo(
      icone: icone,
      titulo: titulo,
      fim: Interruptor(ligado: ligado, rotulo: titulo, onChanged: onChanged),
    );
  }
}

/// O Dondo e a regra das batalhas: só reações prontas, sem conversas.
class _NotaDondo extends StatelessWidget {
  const _NotaDondo();

  @override
  Widget build(BuildContext context) {
    return Cartao(
      sombra: Sombra.suave,
      padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
      child: Row(
        children: [
          const Imagem('masc_boa.png', largura: 56, altura: 56),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'No Dondza não há conversas livres. Nas batalhas só há '
              'reações prontas, para jogarmos em segurança.',
              style: Letra.corpo.copyWith(fontSize: 14, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}

/// O que a app guarda e para quê, em frases curtas.
class _Dados extends StatelessWidget {
  const _Dados();

  static const _frases = [
    'Guardamos o teu nome, email, classe e escola, e as tuas respostas, '
        'para contar o progresso e a liga.',
    'Os documentos que envias servem só para gerar perguntas. Podes '
        'apagá-los quando quiseres.',
    'Não pedimos acesso aos contactos nem aos ficheiros do telemóvel.',
    'Ao apagar a conta, apagamos também os teus dados.',
  ];

  @override
  Widget build(BuildContext context) {
    return Cartao(
      sombra: Sombra.suave,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, frase) in _frases.indexed) ...[
            if (i > 0) const SizedBox(height: 8),
            Text(frase, style: Letra.corpo.copyWith(fontSize: 14, height: 1.5)),
          ],
        ],
      ),
    );
  }
}
