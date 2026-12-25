import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/account/controlador_conta.dart';
import '../../core/account/objectivo.dart';
import '../../core/account/perfil.dart';
import '../../design/design.dart';
import '../conta/widgets/folha_classe.dart';
import 'data/seletor_fotografia.dart';
import 'widgets/foto_perfil.dart';

/// EditarPerfil: a fotografia, o nome, a escola (opcional), a cidade e a
/// classe (ClasseEditar, a folha «Em que classe estás?»). Nada muda até
/// «Guardar alterações»; sem nome não se pode guardar.
class EcraEditarPerfil extends ConsumerStatefulWidget {
  const EcraEditarPerfil({super.key});

  @override
  ConsumerState<EcraEditarPerfil> createState() => _EstadoEditarPerfil();
}

class _EstadoEditarPerfil extends ConsumerState<EcraEditarPerfil> {
  /// O perfil quando o ecrã abriu (o router garante que há sessão).
  late final Perfil _inicio =
      ref.read(contaProvider).profile ?? const Perfil(name: '');
  late final _nome = TextEditingController(text: _inicio.name);
  late final _escola = TextEditingController(text: _inicio.school);
  late final _cidade = TextEditingController(
    text: _inicio.city ?? _inicio.province,
  );
  late String _classe = Classes.curta(_inicio.grade);
  late String? _fotografia = _inicio.photoPath;

  /// Os atrasos de entrada dos campos (`--d` dos HTML).
  static const _atrasos = [80, 140, 200, 260];

  @override
  void dispose() {
    _nome.dispose();
    _escola.dispose();
    _cidade.dispose();
    super.dispose();
  }

  Future<void> _mudarFotografia() async {
    final String? caminho;
    try {
      caminho = await ref.read(seletorFotografiaProvider).escolher();
    } on Object {
      if (mounted) {
        avisarFalha(context, 'Não foi possível abrir as fotografias.');
      }
      return;
    }
    if (caminho != null && mounted) setState(() => _fotografia = caminho);
  }

  Future<void> _escolherClasse() async {
    final classe = await abrirFolhaClasse(context, atual: _classe);
    if (classe != null && mounted) setState(() => _classe = classe);
  }

  void _guardar() {
    String? opcional(TextEditingController campo) =>
        campo.text.trim().isEmpty ? null : campo.text.trim();
    final cidade = opcional(_cidade);
    ref
        .read(contaProvider.notifier)
        .update(
          // Pelo JSON, para a escola e a cidade apagadas ficarem mesmo vazias.
          (perfil) => Perfil.fromJson({
            ...perfil.toJson(),
            'name': _nome.text.trim(),
            'school': opcional(_escola),
            'city': cidade,
            'province': cidade,
            'grade': Classes.porExtenso(_classe),
            'photoPath': _fotografia,
          }),
        );
    context.popOrGo(Rotas.perfil);
  }

  Duration _atraso(int i) => Duration(milliseconds: _atrasos[i]);

  @override
  Widget build(BuildContext context) {
    final pronto = _nome.text.trim().isNotEmpty;
    void mudou(String _) => setState(() {});

    return EcraPasso(
      titulo: 'Editar perfil',
      onVoltar: () => context.popOrGo(Rotas.perfil),
      filhos: [
        Column(
          children: [
            FotoPerfil(
              perfil: _inicio.copyWith(photoPath: _fotografia),
              tamanho: 96,
              anel: 4,
              corAnel: CorExtra.verdeClaro,
            ),
            const SizedBox(height: 4),
            Tocavel(
              onTap: _mudarFotografia,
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
        ).surgir(context),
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
        ).entrar(context, atraso: _atraso(2)),
        const SizedBox(height: 10),
        CartaoLinha(
          titulo: 'Classe',
          valor: _classe,
          onTap: _escolherClasse,
        ).entrar(context, atraso: _atraso(3)),
        const SizedBox(height: 16),
        const Spacer(),
      ],
      rodape: Botao(
        'Guardar alterações',
        relevo: true,
        onTap: pronto ? _guardar : null,
      ),
    );
  }
}
