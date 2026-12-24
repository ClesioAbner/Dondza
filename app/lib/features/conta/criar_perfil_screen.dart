import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/imagens.dart';
import '../../design/design.dart';
import 'rascunho_conta.dart';
import 'widgets/folha_classe.dart';

/// CriarPerfil: a foto, o nome, a escola (opcional), a cidade e a classe
/// (abre a folha Classe). «Guardar e continuar» pede o nome e a cidade.
class EcraCriarPerfil extends ConsumerStatefulWidget {
  const EcraCriarPerfil({super.key});

  @override
  ConsumerState<EcraCriarPerfil> createState() => _EstadoCriarPerfil();
}

class _EstadoCriarPerfil extends ConsumerState<EcraCriarPerfil> {
  late final RascunhoConta _inicio = ref.read(rascunhoContaProvider);
  late final _nome = TextEditingController(text: _inicio.name);
  late final _escola = TextEditingController(text: _inicio.school);
  late final _cidade = TextEditingController(text: _inicio.city);

  /// Os atrasos de entrada dos campos (`--d` dos HTML).
  static const _atrasos = [80, 140, 200, 260];

  @override
  void dispose() {
    _nome.dispose();
    _escola.dispose();
    _cidade.dispose();
    super.dispose();
  }

  void _guardarTexto() {
    ref
        .read(rascunhoContaProvider.notifier)
        .mudar(
          (r) => r.copyWith(
            name: _nome.text,
            school: _escola.text,
            city: _cidade.text,
          ),
        );
  }

  Future<void> _escolherClasse() async {
    final atual = ref.read(rascunhoContaProvider).classe;
    final classe = await abrirFolhaClasse(context, atual: atual);
    if (classe == null) return;
    ref
        .read(rascunhoContaProvider.notifier)
        .mudar((r) => r.copyWith(classe: classe));
  }

  void _continuar() {
    _guardarTexto();
    context.push(Rotas.objectivo);
  }

  void _mudarFotografia() {
    // Escolher uma foto precisa do seletor do sistema (um pacote novo, por
    // aprovar): por agora fica a foto de exemplo.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('A fotografia de perfil chega em breve.')),
    );
  }

  Duration _atraso(int i) => Duration(milliseconds: _atrasos[i]);

  @override
  Widget build(BuildContext context) {
    final classe = ref.watch(rascunhoContaProvider).classe;
    final pronto =
        _nome.text.trim().isNotEmpty && _cidade.text.trim().isNotEmpty;
    void mudou(String _) => setState(() {});

    return EcraPasso(
      titulo: 'Criar perfil',
      onVoltar: () => context.popOrGo(Rotas.login),
      filhos: [
        _Foto(onMudar: _mudarFotografia).surgir(context),
        const SizedBox(height: 14),
        CampoTexto(
          rotulo: 'Nome',
          controller: _nome,
          maiusculas: TextCapitalization.words,
          onChanged: mudou,
        ).entrar(context, atraso: _atraso(0)),
        const SizedBox(height: 14),
        CampoTexto(
          rotulo: 'Escola (opcional)',
          controller: _escola,
          maiusculas: TextCapitalization.words,
        ).entrar(context, atraso: _atraso(1)),
        const SizedBox(height: 14),
        CampoTexto(
          rotulo: 'Cidade',
          controller: _cidade,
          maiusculas: TextCapitalization.words,
          onChanged: mudou,
        ).entrar(context, atraso: _atraso(2)),
        const SizedBox(height: 10),
        CartaoLinha(
          titulo: 'Classe',
          valor: classe,
          onTap: _escolherClasse,
        ).entrar(context, atraso: _atraso(3)),
        const SizedBox(height: 16),
        const Spacer(),
      ],
      rodape: Botao(
        'Guardar e continuar',
        relevo: true,
        onTap: pronto ? _continuar : null,
      ),
    );
  }
}

/// A foto de 96 com anel verde-claro de 4 e «Mudar fotografia».
class _Foto extends StatelessWidget {
  const _Foto({required this.onMudar});

  final VoidCallback onMudar;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 96,
          height: 96,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: CorExtra.verdeClaro, spreadRadius: 4)],
          ),
          child: ClipOval(
            child: Image.asset(
              Imagens.photo('s_aluno'),
              fit: BoxFit.cover,
              semanticLabel: 'Fotografia de perfil',
            ),
          ),
        ),
        const SizedBox(height: 4),
        Tocavel(
          onTap: onMudar,
          child: SizedBox(
            height: Altura.toque,
            child: Center(
              child: Text(
                'Mudar fotografia',
                style: Letra.contador.copyWith(
                  fontSize: 14,
                  color: Cor.verdeEscuro,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
