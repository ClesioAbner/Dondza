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
import 'widgets/ecra_entrada.dart';

/// Codigo: as 6 casas do código enviado por email e o tempo até se poder
/// pedir outro. Com conta, entra; sem ela, segue para o Nome.
class EcraCodigo extends ConsumerStatefulWidget {
  const EcraCodigo({super.key});

  /// O tempo até se poder pedir outro código.
  static const espera = Duration(seconds: 60);

  /// Os números do código.
  static const casas = 6;

  @override
  ConsumerState<EcraCodigo> createState() => _EstadoCodigo();
}

class _EstadoCodigo extends ConsumerState<EcraCodigo> {
  final _codigo = TextEditingController();
  Timer? _timer;
  late int _segundos;
  bool _errado = false;
  bool _aConfirmar = false;

  @override
  void initState() {
    super.initState();
    _contar();
    // O aviso de código errado sai quando se volta a escrever.
    _codigo.addListener(() {
      if (_errado) setState(() => _errado = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codigo.dispose();
    super.dispose();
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
      if (mounted) avisarFalha(context, _falhaRede);
      return;
    }
    if (mounted) setState(_contar);
  }

  static const _falhaRede = 'Sem ligação. Tenta outra vez.';

  Future<void> _confirmar() async {
    // Como nos PNG, o botão está sempre activo: sem os 6 números, avisa.
    if (_codigo.text.length < EcraCodigo.casas) {
      setState(() => _errado = true);
      return;
    }
    setState(() => _aConfirmar = true);
    final repositorio = ref.read(repositorioContaProvider);
    final bool certo;
    final Perfil? perfil;
    try {
      certo = await repositorio.confirmarCodigo(_email, _codigo.text);
      perfil = certo ? await repositorio.procurarPorEmail(_email) : null;
    } on Object {
      if (mounted) {
        setState(() => _aConfirmar = false);
        avisarFalha(context, _falhaRede);
      }
      return;
    }
    if (!mounted) return;
    setState(() {
      _errado = !certo;
      _aConfirmar = false;
    });
    if (!certo) return;
    if (perfil != null) {
      ref.entrar(context, perfil, FormaEntrada.email);
    } else {
      context.pushReplacement(Rotas.nome);
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = ref.watch(rascunhoContaProvider).email ?? '';
    return EcraEntrada(
      onVoltar: () => context.voltarOuIr(Rotas.email),
      titulo: 'Escreve o código',
      texto: 'Foi para $email.',
      filhos: [
        CampoCodigo(
          controller: _codigo,
          casas: EcraCodigo.casas,
          onCompleto: (_) => setState(() => _errado = false),
        ),
        const SizedBox(height: 20),
        if (_errado)
          Text(
            'Código errado. Confirma os números.',
            style: Letra.corpo.copyWith(
              fontSize: 14,
              color: CorExtra.laranjaTexto,
            ),
          )
        else
          _Reenviar(segundos: _segundos, onPedir: _pedirOutro),
        const SizedBox(height: 20),
      ],
      rodape: Botao(
        'Confirmar',
        relevo: true,
        onTap: _aConfirmar ? null : _confirmar,
      ),
    );
  }
}

/// «Não chegou? Pede outro em 0:42» e, quando o tempo acaba, o botão
/// para o pedir.
class _Reenviar extends StatelessWidget {
  const _Reenviar({required this.segundos, required this.onPedir});

  final int segundos;
  final VoidCallback onPedir;

  @override
  Widget build(BuildContext context) {
    final estilo = Letra.corpo.copyWith(
      fontSize: 14,
      height: Letra.alturaNormal,
    );
    if (segundos > 0) {
      final tempo =
          '${segundos ~/ 60}:${(segundos % 60).toString().padLeft(2, '0')}';
      return Text.rich(
        TextSpan(
          style: estilo,
          children: [
            const TextSpan(text: 'Não chegou? Pede outro em '),
            TextSpan(
              text: tempo,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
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
            child: Text(
              'Pedir outro código',
              style: estilo.copyWith(
                fontWeight: FontWeight.w700,
                color: Cor.verdeEscuro,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
