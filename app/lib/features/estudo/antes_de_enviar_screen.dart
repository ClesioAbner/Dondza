import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../design/design.dart';

/// O serviço de IA que faz as perguntas dos documentos. O utilizador pediu
/// para não dizer o nome; se um dia quiser, basta pô-lo aqui («Groq»).
abstract final class ServicoIa {
  static const String? nome = null;

  /// «As perguntas são feitas por uma inteligência artificial [da Groq].»
  static String get frase =>
      'As perguntas são feitas por uma inteligência artificial'
      '${nome == null ? '' : ' da $nome'}.';
}

/// «Quem lê o teu documento» (`1-quem-le-o-documento`): aparece uma só
/// vez, antes do primeiro envio. Sem «Concordo», nada sai do telemóvel.
/// Devolve `true` com «Concordo, continuar».
class EcraAntesDeEnviar extends StatelessWidget {
  const EcraAntesDeEnviar({super.key});

  static const titulo = 'Quem lê o teu documento';

  @override
  Widget build(BuildContext context) {
    void sair([bool aceitou = false]) => context.pop(aceitou);
    final cores = context.cores;
    return PaginaAviso(
      onFechar: sair,
      filhos: [
        const Center(
          child: Ilustracao(
            'quem-le',
            largura: 353,
            altura: 218,
            parteDoEcra: 0.22,
          ),
        ),
        const SizedBox(height: 18),
        const TituloAviso(titulo, tamanho: 28),
        TextoAviso(ServicoIa.frase),
        const SizedBox(height: 16),
        _Cartao(
          linhas: [
            _Linha(
              icone: Icones.certo,
              cor: cores.verde,
              titulo: 'Vai o texto do ficheiro',
              texto: 'Só do que escolheres.',
            ),
            const _Separador(),
            _Linha(
              icone: Icones.fechar,
              cor: cores.laranjaTexto,
              titulo: 'O teu nome não vai',
              texto: 'Nem o teu e-mail.',
            ),
            const _Separador(),
            _Linha(
              icone: Icones.lixo,
              cor: cores.verde,
              titulo: 'Apagas e desaparece',
              texto: 'O ficheiro sai do servidor.',
            ),
          ],
        ),
        const SizedBox(height: 4),
        Align(
          alignment: Alignment.centerLeft,
          child: Botao.texto(
            'Ler a política de privacidade',
            onTap: () => context.push(Rotas.politicaPrivacidade),
          ),
        ),
      ],
      principal: Botao('Concordo, continuar', onTap: () => sair(true)),
      segundo: Botao.texto('Agora não', onTap: sair),
    );
  }
}

/// O cartão das três linhas: branco, com contorno fino.
class _Cartao extends StatelessWidget {
  const _Cartao({required this.linhas});

  final List<Widget> linhas;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.cores.cartao,
        borderRadius: BorderRadius.circular(Raio.cartao),
        border: Border.all(color: context.cores.contornoBloco, width: 1.5),
      ),
      child: Column(children: linhas),
    );
  }
}

/// Uma linha do que vai e do que não vai, com o ícone na sua cor (o texto
/// diz o mesmo: o estado não fica só na cor).
class _Linha extends StatelessWidget {
  const _Linha({
    required this.icone,
    required this.cor,
    required this.titulo,
    required this.texto,
  });

  final String icone;
  final Color cor;
  final String titulo;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 13, 16, 13),
        child: Row(
          children: [
            Icone(icone, cor: cor),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: context.letra.tituloCartao.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    texto,
                    style: context.letra.corpo.copyWith(fontSize: 17),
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

class _Separador extends StatelessWidget {
  const _Separador();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 60,
      color: context.cores.separador,
    );
  }
}
