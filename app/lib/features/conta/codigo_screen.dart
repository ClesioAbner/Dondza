import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/account/perfil.dart';
import '../../core/account/repositorio_conta.dart';
import '../../core/account/telemovel.dart';
import '../../design/design.dart';
import 'acoes_conta.dart';
import 'rascunho_conta.dart';

/// Codigo: as 6 casas do código por SMS e o tempo até se poder pedir
/// outro. Com conta, entra; sem ela, segue para o CriarPerfil.
class EcraCodigo extends ConsumerStatefulWidget {
  const EcraCodigo({super.key});

  /// O tempo até se poder pedir outro código.
  static const espera = Duration(seconds: 60);

  /// Os números do código por SMS.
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

  String get _numero => ref.read(rascunhoContaProvider).phone ?? '';

  Future<void> _pedirOutro() async {
    try {
      await ref.read(repositorioContaProvider).sendCode(_numero);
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
      certo = await repositorio.checkCode(_numero, _codigo.text);
      perfil = certo ? await repositorio.findByPhone(_numero) : null;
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
      ref.entrar(context, perfil);
    } else {
      context.pushReplacement(Rotas.criarPerfil);
    }
  }

  @override
  Widget build(BuildContext context) {
    final numero = ref.watch(rascunhoContaProvider).phone ?? '';
    return EcraPasso(
      onVoltar: () => context.popOrGo(Rotas.numero),
      filhos: [
        const SizedBox(height: 8),
        const TituloEcra('Escreve o código'),
        const SizedBox(height: 10),
        SubtituloEcra('Enviado para ${Telemovel.international(numero)}.'),
        const SizedBox(height: 28),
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
        const Spacer(),
      ],
      rodape: Botao(
        'Confirmar',
        relevo: true,
        onTap: _aConfirmar ? null : _confirmar,
      ),
    );
  }
}

/// «Podes pedir outro código em 0:42.» e, quando o tempo acaba, o botão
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
            const TextSpan(text: 'Podes pedir outro código em '),
            TextSpan(
              text: tempo,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const TextSpan(text: '.'),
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
