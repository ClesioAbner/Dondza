import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/conta/forma_entrada.dart';
import '../../core/conta/perfil.dart';
import '../../core/conta/repositorio_conta.dart';
import '../../design/design.dart';
import 'acoes_conta.dart';
import 'rascunho_conta.dart';
import 'widgets/painel_conta.dart';

/// Codigo (`12-conta/4-codigo`): as 6 casas do código enviado por email.
/// Sem botão: ao sexto número confirma sozinho. Com conta, entra; sem ela,
/// segue para o Nome.
///
/// Código errado: as casas ficam vermelhas e o próximo toque apaga-as.
/// «Mandar outro código» aparece ao fim de 60 s.
class EcraCodigo extends ConsumerStatefulWidget {
  const EcraCodigo({super.key});

  /// O tempo até se poder pedir outro código.
  static const espera = Duration(seconds: 60);

  /// Os números do código.
  static const casas = 6;

  static const avisoErrado = 'Código errado. Vê o email outra vez.';

  @override
  ConsumerState<EcraCodigo> createState() => _EstadoCodigo();
}

class _EstadoCodigo extends ConsumerState<EcraCodigo> {
  final _codigo = TextEditingController();
  Timer? _timer;
  late int _segundos;
  bool _errado = false;
  bool _semRede = false;
  bool _aConfirmar = false;

  /// O último código visto: mudar só o cursor não apaga o aviso.
  String _visto = '';

  @override
  void initState() {
    super.initState();
    _contar();
    _codigo.addListener(_mudou);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codigo.dispose();
    super.dispose();
  }

  /// Ao escrever de novo, o aviso sai (e, depois de um código errado, o
  /// número escrito substitui os 6 antigos: estavam todos escolhidos).
  void _mudou() {
    if (_codigo.text == _visto) return;
    _visto = _codigo.text;
    if (_errado || _semRede) {
      setState(() {
        _errado = false;
        _semRede = false;
      });
    }
  }

  void _contar() {
    _timer?.cancel();
    _segundos = EcraCodigo.espera.inSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _segundos--);
      if (_segundos <= 0) timer.cancel();
    });
  }

  String get _email => ref.read(rascunhoContaProvider).email ?? '';

  Future<void> _pedirOutro() async {
    try {
      await ref.read(repositorioContaProvider).enviarCodigo(_email);
    } on Object {
      if (mounted) setState(() => _semRede = true);
      return;
    }
    if (mounted) setState(_contar);
  }

  Future<void> _confirmar(String codigo) async {
    if (_aConfirmar) return;
    setState(() => _aConfirmar = true);
    final repositorio = ref.read(repositorioContaProvider);
    final bool certo;
    final Perfil? perfil;
    try {
      certo = await repositorio.confirmarCodigo(_email, codigo);
      perfil = certo ? await repositorio.procurarPorEmail(_email) : null;
    } on Object {
      if (mounted) {
        setState(() {
          _aConfirmar = false;
          _semRede = true;
        });
      }
      return;
    }
    if (!mounted) return;
    setState(() => _aConfirmar = false);
    if (!certo) {
      setState(() => _errado = true);
      // Escolhe os 6: o próximo número escrito apaga-os.
      _codigo.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _codigo.text.length,
      );
      return;
    }
    if (perfil != null) {
      ref.entrar(context, perfil, FormaEntrada.email);
    } else {
      context.pushReplacement(Rotas.nome);
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = ref.watch(rascunhoContaProvider).email ?? '';
    return PainelConta(
      onVoltar: () => context.voltarOuIr(Rotas.email),
      titulo: 'Escreve o código',
      texto: 'Foi para $email.',
      corpo: [
        CampoCodigo(
          controller: _codigo,
          casas: EcraCodigo.casas,
          errado: _errado,
          onCompleto: _confirmar,
        ),
        if (_errado) const AvisoErro(EcraCodigo.avisoErrado),
        if (_semRede) const AvisoErro(AvisoErro.semInternet),
        const SizedBox(height: 8),
        _Reenviar(segundos: _segundos, onPedir: _pedirOutro),
      ],
    );
  }
}

/// «Não chegou? Pede outro em 0:42» e, quando o tempo acaba, «Mandar
/// outro código», com 48 de altura para o dedo.
class _Reenviar extends StatelessWidget {
  const _Reenviar({required this.segundos, required this.onPedir});

  final int segundos;
  final VoidCallback onPedir;

  @override
  Widget build(BuildContext context) {
    if (segundos > 0) {
      final tempo =
          '${segundos ~/ 60}:${(segundos % 60).toString().padLeft(2, '0')}';
      return SizedBox(
        height: Altura.toque,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text.rich(
            TextSpan(
              style: context.letra.corpo.copyWith(fontSize: 15, height: 1.3),
              children: [
                const TextSpan(text: 'Não chegou? Pede outro em '),
                TextSpan(
                  text: tempo,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Align(
      alignment: Alignment.centerLeft,
      child: Tocavel(
        onTap: onPedir,
        child: SizedBox(
          height: Altura.toque,
          child: Center(
            widthFactor: 1,
            child: Text(
              'Mandar outro código',
              style: context.letra.botao.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: context.cores.verdeEscuro,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
