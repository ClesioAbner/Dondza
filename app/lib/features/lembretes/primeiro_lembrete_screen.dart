import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/rotas.dart';
import '../../core/conta/controlador_conta.dart';
import '../../core/conta/lembretes.dart';
import '../../design/design.dart';
import '../disciplinas/data/repositorio_quiz.dart';
import 'domain/agenda_lembretes.dart';
import 'servico_lembretes.dart';
import 'widgets/folha_hora.dart';

/// Depois do primeiro passo passado (`1-depois-do-primeiro-passo`), uma só
/// vez: «A que horas te lembro de marrar?». Só pede a autorização ao
/// telemóvel em «Lembra-me às…»; «Agora não» fecha, não volta a perguntar
/// e deixa o lembrete desligado nas Definições.
class EcraPrimeiroLembrete extends ConsumerStatefulWidget {
  const EcraPrimeiroLembrete({
    super.key,
    required this.depois,
    required this.disciplina,
    required this.passo,
  });

  /// Para onde segue (o caminho).
  final String depois;

  /// O passo que passou: «Matemática, passo 3».
  final String disciplina;
  final int passo;

  /// As horas que se propõem.
  static const propostas = [
    (titulo: 'Depois da escola', hora: 15),
    (titulo: 'Ao fim da tarde', hora: 18),
    (titulo: 'À noite', hora: 20),
  ];

  @override
  ConsumerState<EcraPrimeiroLembrete> createState() =>
      _EstadoPrimeiroLembrete();
}

class _EstadoPrimeiroLembrete extends ConsumerState<EcraPrimeiroLembrete> {
  late HoraMinuto _hora = () {
    final l = ref.read(contaProvider).perfil?.lembretes ?? const Lembretes();
    return (hora: l.hora, minuto: l.minuto);
  }();

  String get _texto =>
      '${_hora.hora.toString().padLeft(2, '0')}:'
      '${_hora.minuto.toString().padLeft(2, '0')}';

  int get _escolhida {
    final i = EcraPrimeiroLembrete.propostas.indexWhere(
      (p) => p.hora == _hora.hora && _hora.minuto == 0,
    );
    return i < 0 ? EcraPrimeiroLembrete.propostas.length : i;
  }

  @override
  Widget build(BuildContext context) {
    final nomeDisciplina =
        ref
            .watch(disciplinasProvider)
            .value
            ?.where((d) => d.id == widget.disciplina)
            .firstOrNull
            ?.nome ??
        '';
    const propostas = EcraPrimeiroLembrete.propostas;
    final outra = _escolhida == propostas.length;

    return Scaffold(
      backgroundColor: context.cores.fundo,
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Topo(
                      titulo: '$nomeDisciplina, passo ${widget.passo}',
                      aviso: _Previa(
                        hora: _texto,
                        aviso: _previa(nomeDisciplina),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Margem.ecra,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 20),
                          const TituloEcra('A que horas te lembro de marrar?'),
                          const SizedBox(height: 16),
                          ListaEscolha(
                            direitaForte: true,
                            alturaLinha: 64,
                            tamanhoLetra: 18,
                            opcoes: [
                              for (final p in propostas)
                                LinhaEscolha(
                                  p.titulo,
                                  direita:
                                      '${p.hora.toString().padLeft(2, '0')}:00',
                                ),
                              LinhaEscolha(
                                'Outra hora',
                                direita: outra ? _texto : null,
                              ),
                            ],
                            escolhida: _escolhida,
                            onEscolher: (i) => i < propostas.length
                                ? setState(
                                    () => _hora = (
                                      hora: propostas[i].hora,
                                      minuto: 0,
                                    ),
                                  )
                                : _outraHora(),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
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
                8,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Botao('Lembra-me às $_texto', onTap: _lembrar),
                  const SizedBox(height: 6),
                  Botao.texto('Agora não', onTap: _agoraNao),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// O aviso que vai chegar: o de um dia com a meta por fazer.
  AvisoMarcado? _previa(String disciplina) {
    final perfil = ref.read(contaProvider).perfil;
    if (perfil == null) return null;
    return AgendaLembretes.deHoje(DateTime(0), (
      nome: perfil.primeiroNome,
      meta: perfil.metaDiaria,
      feitasHoje: 0,
      disciplina: disciplina.isEmpty ? null : disciplina,
      segundosPorPergunta: 0,
    ), minutos: false);
  }

  Future<void> _outraHora() async {
    final escolha = await abrirFolhaHora(context, atual: _hora);
    if (escolha != null && mounted) setState(() => _hora = escolha);
  }

  Future<void> _lembrar() async {
    await ref.read(repositorioLembretesProvider).marcarPerguntado();
    final servico = ref.read(servicoLembretesProvider);
    final deixou = await semFalhar(servico.pedirPermissao) ?? false;
    ref.invalidate(permissaoNotificacoesProvider);
    _guardar(ligado: true);
    if (!mounted) return;
    context.go(widget.depois);
    // Recusou: os Lembretes mostram como ligar os avisos.
    if (!deixou) unawaited(context.push(Rotas.lembretes));
  }

  Future<void> _agoraNao() async {
    await ref.read(repositorioLembretesProvider).marcarPerguntado();
    _guardar(ligado: false);
    if (mounted) context.go(widget.depois);
  }

  void _guardar({required bool ligado}) => ref
      .read(contaProvider.notifier)
      .actualizar(
        (p) => p.copyWith(
          lembretes: p.lembretes.copyWith(
            ligado: ligado,
            hora: _hora.hora,
            minuto: _hora.minuto,
          ),
        ),
      );
}

/// O topo verde: «Matemática, passo 3», «Passaste!» e o Dondo a festejar,
/// com a prévia do aviso a meio da borda.
class _Topo extends StatelessWidget {
  const _Topo({required this.titulo, required this.aviso});

  final String titulo;
  final Widget aviso;

  static const _dondo = 170.0;

  @override
  Widget build(BuildContext context) {
    final cimo = MediaQuery.paddingOf(context).top;
    return Stack(
      children: [
        Positioned.fill(
          bottom: 60,
          child: ColoredBox(color: context.cores.cartaoVerde),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(Margem.ecra - 4, cimo + 48, 12, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 40),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            titulo,
                            style: context.letra.corpo.copyWith(
                              color: CorExtra.brancoSuave,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Semantics(
                            header: true,
                            child: Text(
                              'Passaste!',
                              style: context.letra.pergunta.copyWith(
                                fontSize: 40,
                                fontWeight: FontWeight.w900,
                                color: CorExtra.branco,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Imagem(
                    'dondo3d/dondo3d_festa.png',
                    largura: _dondo,
                    altura: _dondo,
                    reduzir: true,
                  ),
                ],
              ),
              Transform.translate(offset: const Offset(0, -24), child: aviso),
            ],
          ),
        ),
      ],
    );
  }
}

/// Como vai aparecer o aviso no telemóvel (só o aspecto).
class _Previa extends StatelessWidget {
  const _Previa({required this.hora, required this.aviso});

  final String hora;
  final AvisoMarcado? aviso;

  @override
  Widget build(BuildContext context) {
    final aviso = this.aviso;
    if (aviso == null) return const SizedBox.shrink();
    final cores = context.cores;
    return Semantics(
      label: 'Assim: ${aviso.titulo}. ${aviso.texto}',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: cores.cartao,
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
              color: CorExtra.sombraImagem,
              blurRadius: 24,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: const Imagem(
                  'marca/icone_dondza.png',
                  largura: 44,
                  altura: 44,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'Dondza',
                            style: context.letra.contador.copyWith(
                              color: cores.texto,
                            ),
                          ),
                          TextSpan(text: ' · $hora'),
                        ],
                      ),
                      style: context.letra.apoio,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      aviso.titulo,
                      style: context.letra.seccao.copyWith(fontSize: 16),
                    ),
                    Text(aviso.texto, style: context.letra.corpo),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
