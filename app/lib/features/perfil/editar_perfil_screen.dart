import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/conta/classes.dart';
import '../../core/conta/controlador_conta.dart';
import '../../core/conta/perfil.dart';
import '../../design/design.dart';
import '../conta/rascunho_conta.dart';
import '../conta/widgets/folha_classe.dart';
import 'data/seletor_fotografia.dart';
import 'widgets/foto_perfil.dart';

/// EditarPerfil (`5-editar-perfil`): o avatar com «Mudar avatar» e «Usar
/// uma fotografia», o nome (obrigatório, com as regras do registo), a
/// classe (uma lista, com «Não dizer»), a cidade e a escola. Nada muda até
/// «Guardar», que só acende se algo mudou; sair com alterações por guardar
/// pergunta primeiro.
class EcraEditarPerfil extends ConsumerStatefulWidget {
  const EcraEditarPerfil({super.key});

  @override
  ConsumerState<EcraEditarPerfil> createState() => _EstadoEditarPerfil();
}

class _EstadoEditarPerfil extends ConsumerState<EcraEditarPerfil> {
  /// O perfil quando o ecrã abriu (o router garante que há sessão).
  late final Perfil _inicio =
      ref.read(contaProvider).perfil ?? const Perfil(nome: '');
  late final _nome = TextEditingController(text: _inicio.nome);
  late final _escola = TextEditingController(text: _inicio.escola ?? '');
  late final _cidade = TextEditingController(
    text: _inicio.cidade ?? _inicio.provincia ?? '',
  );
  late String? _classe = Classes.daGuardada(_inicio.classe);
  late String? _fotografia = _inicio.fotografia;

  /// Lido no início: no dispose já não se pode usar o ref.
  late final SeletorFotografia _seletor;

  /// Já se guardou: a fotografia escolhida ficou no perfil.
  var _guardou = false;

  static const _avatar = 104.0;

  @override
  void initState() {
    super.initState();
    _seletor = ref.read(seletorFotografiaProvider);
  }

  @override
  void dispose() {
    // Saiu sem guardar: a fotografia escolhida não serve para nada.
    if (!_guardou) _apagarEscolhida();
    _nome.dispose();
    _escola.dispose();
    _cidade.dispose();
    super.dispose();
  }

  static String? _opcional(TextEditingController campo) =>
      campo.text.trim().isEmpty ? null : campo.text.trim();

  /// Algo mudou desde que o ecrã abriu.
  bool get _mudou =>
      _nome.text.trim() != _inicio.nome ||
      _opcional(_escola) != _inicio.escola ||
      _opcional(_cidade) != (_inicio.cidade ?? _inicio.provincia) ||
      _classe != Classes.daGuardada(_inicio.classe) ||
      _fotografia != _inicio.fotografia;

  bool get _nomeValido => _nome.text.trim().length >= RascunhoConta.minNome;

  /// Apaga a cópia escolhida aqui se ela não ficou no perfil.
  void _apagarEscolhida() {
    final escolhida = _fotografia;
    if (escolhida != null && escolhida != _inicio.fotografia) {
      unawaited(_seletor.apagar(escolhida));
    }
  }

  Future<void> _usarFotografia() async {
    final String? caminho;
    try {
      caminho = await _seletor.escolher();
    } on Object {
      if (mounted) {
        avisarFalha(context, 'Não foi possível abrir as fotografias.');
      }
      return;
    }
    if (caminho == null || !mounted) return;
    // Escolheu outra antes de guardar: a anterior já não serve.
    _apagarEscolhida();
    setState(() => _fotografia = caminho);
  }

  Future<void> _escolherClasse() async {
    final escolha = await abrirFolhaClasse(context, atual: _classe);
    if (escolha == null || !mounted) return;
    setState(() => _classe = escolha == Classes.naoDizer ? null : escolha);
  }

  void _guardar() {
    final cidade = _opcional(_cidade);
    ref
        .read(contaProvider.notifier)
        .actualizar(
          (perfil) => perfil.editado(
            nome: _nome.text.trim(),
            escola: _opcional(_escola),
            cidade: cidade,
            provincia: cidade,
            classe: _classe,
            fotografia: _fotografia,
          ),
        );
    _guardou = true;
    // A fotografia antiga foi trocada: a cópia dela já não serve.
    final antiga = _inicio.fotografia;
    if (antiga != null && antiga != _fotografia) {
      unawaited(_seletor.apagar(antiga));
    }
    context.voltarOuIr(Rotas.perfil);
  }

  /// Voltar: com alterações por guardar, pergunta primeiro.
  Future<void> _voltar() async {
    if (_mudou) {
      final sair = await confirmarNaFolha(
        context,
        titulo: 'Sair sem guardar?',
        texto: 'O que mudaste no perfil perde-se.',
        ficar: 'Continuar a editar',
        sair: 'Sair sem guardar',
      );
      if (!sair || !mounted) return;
    }
    context.voltarOuIr(Rotas.perfil);
  }

  @override
  Widget build(BuildContext context) {
    // O avatar pode mudar no ecrã de escolher, aberto daqui.
    final perfil = ref.watch(contaProvider).perfil ?? _inicio;
    void mudou(String _) => setState(() {});

    return PopScope(
      canPop: !_mudou,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) unawaited(_voltar());
      },
      child: Scaffold(
        backgroundColor: context.cores.fundo,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TopoTitulo('Editar perfil', onVoltar: _voltar),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    Margem.ecra,
                    12,
                    Margem.ecra,
                    16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          FotoPerfil(
                            perfil: perfil.copyWith(fotografia: _fotografia),
                            tamanho: _avatar,
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _Ligacao(
                                  'Mudar avatar',
                                  onTap: () => context.push(Rotas.avatar),
                                ),
                                _Ligacao(
                                  'Usar uma fotografia',
                                  onTap: _usarFotografia,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ).surgir(context),
                      const SizedBox(height: 14),
                      Text(
                        'A fotografia só aparece aos teus amigos. As outras '
                        'pessoas vêem sempre o avatar.',
                        style: context.letra.corpo.copyWith(
                          fontSize: 16,
                          color: context.cores.textoSecundario,
                        ),
                      ),
                      const SizedBox(height: 22),
                      CampoTexto(
                        rotulo: 'Nome',
                        controller: _nome,
                        maiusculas: TextCapitalization.words,
                        onChanged: mudou,
                        filtros: [
                          // As regras do registo (Nome): letras, espaços,
                          // apóstrofo e hífen, até 40.
                          FilteringTextInputFormatter.allow(
                            RegExp(r"[\p{L}\p{M} '’-]", unicode: true),
                          ),
                          LengthLimitingTextInputFormatter(
                            RascunhoConta.maxNome,
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      CampoEscolha(
                        rotulo: 'Classe',
                        opcional: true,
                        valor: _classe,
                        onTap: _escolherClasse,
                      ),
                      const SizedBox(height: 18),
                      CampoTexto(
                        rotulo: 'Cidade',
                        opcional: true,
                        controller: _cidade,
                        maiusculas: TextCapitalization.words,
                        onChanged: mudou,
                      ),
                      const SizedBox(height: 18),
                      CampoTexto(
                        rotulo: 'Escola',
                        opcional: true,
                        controller: _escola,
                        maiusculas: TextCapitalization.words,
                        onChanged: mudou,
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Margem.ecra,
                  8,
                  Margem.ecra,
                  16,
                ),
                child: Botao(
                  'Guardar',
                  onTap: _mudou && _nomeValido ? _guardar : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// «Mudar avatar» e «Usar uma fotografia»: texto verde, 48 de altura.
class _Ligacao extends StatelessWidget {
  const _Ligacao(this.texto, {required this.onTap});

  final String texto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      rotulo: texto,
      child: SizedBox(
        height: Altura.toque,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            texto,
            style: context.letra.botao.copyWith(
              fontSize: 18,
              color: context.cores.verdeEscuro,
            ),
          ),
        ),
      ),
    );
  }
}
