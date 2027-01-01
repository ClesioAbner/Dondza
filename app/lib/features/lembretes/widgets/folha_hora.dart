import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';

/// A hora escolhida: (hora, minuto).
typedef HoraMinuto = ({int hora, int minuto});

/// «A que horas?» (`3-mudar-a-hora`): duas rodas, as horas e os minutos de
/// 5 em 5. Na hora em que mais marra, diz-se. `null` se cancelou.
Future<HoraMinuto?> abrirFolhaHora(
  BuildContext context, {
  required HoraMinuto atual,
  int? maisUsada,
}) => abrirFolha<HoraMinuto>(
  context,
  conteudo: (_) => _FolhaHora(atual: atual, maisUsada: maisUsada),
);

class _FolhaHora extends StatefulWidget {
  const _FolhaHora({required this.atual, required this.maisUsada});

  final HoraMinuto atual;
  final int? maisUsada;

  @override
  State<_FolhaHora> createState() => _EstadoFolhaHora();
}

class _EstadoFolhaHora extends State<_FolhaHora> {
  static const _passoMinutos = 5;

  late var _hora = widget.atual.hora;
  late var _minuto = widget.atual.minuto - widget.atual.minuto % _passoMinutos;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text('A que horas?', style: context.letra.pergunta),
        ),
        const SizedBox(height: 16),
        _Rodas(
          hora: _hora,
          minuto: _minuto,
          onHora: (h) => setState(() => _hora = h),
          onMinuto: (m) => setState(() => _minuto = m),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 22,
          child: widget.maisUsada == _hora
              ? Text(
                  'É a hora em que mais marras.',
                  textAlign: TextAlign.center,
                  style: context.letra.corpo,
                )
              : null,
        ),
        const SizedBox(height: 16),
        Botao(
          'Guardar',
          onTap: () =>
              Navigator.of(context).pop((hora: _hora, minuto: _minuto)),
        ),
        const SizedBox(height: 6),
        Botao.texto('Cancelar', onTap: () => Navigator.of(context).pop()),
      ],
    );
  }
}

/// As duas rodas, com a faixa da hora escolhida por trás.
class _Rodas extends StatelessWidget {
  const _Rodas({
    required this.hora,
    required this.minuto,
    required this.onHora,
    required this.onMinuto,
  });

  final int hora;
  final int minuto;
  final ValueChanged<int> onHora;
  final ValueChanged<int> onMinuto;

  static const _linha = 56.0;
  static const _visiveis = 5;

  @override
  Widget build(BuildContext context) {
    final escala = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6);
    final linha = _linha * escala;
    return SizedBox(
      height: linha * _visiveis,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: linha,
            decoration: BoxDecoration(
              color: context.cores.mentaForte,
              borderRadius: BorderRadius.circular(Raio.cartao),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: _Roda(
                  valores: [for (var h = 0; h < 24; h++) h],
                  atual: hora,
                  linha: linha,
                  rotulo: 'Hora',
                  onMudar: onHora,
                ),
              ),
              ExcludeSemantics(
                child: Text(
                  ':',
                  style: context.letra.pergunta.copyWith(fontSize: 40),
                ),
              ),
              Expanded(
                child: _Roda(
                  valores: [for (var m = 0; m < 60; m += 5) m],
                  atual: minuto,
                  linha: linha,
                  rotulo: 'Minutos',
                  onMudar: onMinuto,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Roda extends StatefulWidget {
  const _Roda({
    required this.valores,
    required this.atual,
    required this.linha,
    required this.rotulo,
    required this.onMudar,
  });

  final List<int> valores;
  final int atual;
  final double linha;
  final String rotulo;
  final ValueChanged<int> onMudar;

  @override
  State<_Roda> createState() => _EstadoRoda();
}

class _EstadoRoda extends State<_Roda> {
  late final _controlo = FixedExtentScrollController(
    initialItem: widget.valores.indexOf(widget.atual).clamp(0, 999),
  );

  @override
  void dispose() {
    _controlo.dispose();
    super.dispose();
  }

  /// O índice a [passo] do actual, dando a volta (23 → 00).
  int _indice(int passo) =>
      (widget.valores.indexOf(widget.atual) + passo) % widget.valores.length;

  String _texto(int valor) => valor.toString().padLeft(2, '0');

  void _mexer(int passo) {
    final i = _indice(passo);
    _controlo.jumpToItem(i);
    widget.onMudar(widget.valores[i]);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.rotulo,
      value: _texto(widget.atual),
      increasedValue: _texto(widget.valores[_indice(1)]),
      decreasedValue: _texto(widget.valores[_indice(-1)]),
      onIncrease: () => _mexer(1),
      onDecrease: () => _mexer(-1),
      child: ExcludeSemantics(
        child: ListWheelScrollView.useDelegate(
          controller: _controlo,
          itemExtent: widget.linha,
          physics: const FixedExtentScrollPhysics(),
          diameterRatio: 3,
          onSelectedItemChanged: (i) =>
              widget.onMudar(widget.valores[i % widget.valores.length]),
          childDelegate: ListWheelChildLoopingListDelegate(
            children: [
              for (final v in widget.valores)
                Center(
                  child: Text(
                    v.toString().padLeft(2, '0'),
                    style: context.letra.pergunta.copyWith(
                      fontSize: v == widget.atual ? 48 : 32,
                      fontWeight: FontWeight.w900,
                      color: v == widget.atual
                          ? context.cores.texto
                          : context.cores.textoSecundario.withValues(
                              alpha: 0.6,
                            ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
