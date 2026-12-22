import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/account/controlador_conta.dart';
import '../../core/widgets/componentes.dart';
import '../profile/data/repositorio_perfil.dart';
import 'controlador_desafios.dart';
import 'domain/pessoa.dart';
import 'fluxo_batalha.dart';
import 'widgets/avatar_pessoa.dart';
import 'widgets/linha_pessoa.dart';

/// K07 · Desafiar um amigo: procurar, o teu código de amigo e quem está
/// online ou é da tua turma.
class EcraAmigos extends ConsumerStatefulWidget {
  const EcraAmigos({super.key});

  @override
  ConsumerState<EcraAmigos> createState() => _EstadoAmigos();
}

class _EstadoAmigos extends ConsumerState<EcraAmigos> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final people = ref.watch(desafiosProvider).value?.people;
    final guest = ref.watch(contaProvider.select((a) => a.isGuest));
    final code = ref.watch(resumoPerfilProvider).value?.friendCode;
    final query = _query.trim().toLowerCase();
    final found = [
      for (final p in people ?? const <Pessoa>[])
        if (p.group != null && p.name.toLowerCase().contains(query)) p,
    ];
    return Ecra(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TopoFormulario(onBack: () => context.popOrGo(Rotas.batalhas)),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 2, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'Desafiar um amigo',
                    style: Tipografia.headline.copyWith(height: 1.05),
                  ),
                ),
                const SizedBox(height: 16),
                _Procurar(onChanged: (text) => setState(() => _query = text)),
                if (!guest && code != null) ...[
                  const SizedBox(height: 16),
                  _CodigoAmigo(code: code),
                ],
                ..._groups(found),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _groups(List<Pessoa> people) {
    const titles = {
      GrupoAmigo.online: 'ONLINE AGORA',
      GrupoAmigo.turma: 'DA TUA TURMA',
    };
    final widgets = <Widget>[];
    for (final MapEntry(key: group, value: title) in titles.entries) {
      final members = people.where((p) => p.group == group);
      if (members.isEmpty) continue;
      widgets
        ..add(TituloSeccao(title, top: widgets.isEmpty ? 20 : 16))
        ..addAll([for (final p in members) _Amigo(person: p)]);
    }
    return widgets;
  }
}

/// Campo de procura em pílula de 56 dp, com o botão «Filtrar».
class _Procurar extends StatelessWidget {
  const _Procurar({required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    const hint = 'Procurar por nome ou código';
    // O HTML usa uma letra mais estreita no campo; -0,01 em deixa a pista
    // caber inteira, como no design.
    final text = Tipografia.body.copyWith(
      fontSize: 16,
      height: 1.2,
      letterSpacing: -0.16,
    );
    return Container(
      height: Tamanhos.button,
      padding: const EdgeInsets.fromLTRB(16, 0, 4, 0),
      decoration: BoxDecoration(
        color: Cores.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(Raios.pill),
      ),
      child: Row(
        spacing: 12,
        children: [
          const Icone(
            Icones.search,
            color: Cores.onSurfaceVariant,
            strokeWidth: 1.8,
          ),
          Expanded(
            child: Semantics(
              label: hint,
              child: TextField(
                onChanged: onChanged,
                style: text,
                cursorColor: Cores.primary,
                decoration: InputDecoration.collapsed(
                  hintText: hint,
                  hintStyle: text.copyWith(color: Cores.onSurfaceVariant),
                ),
              ),
            ),
          ),
          Tocavel(
            onTap: () => showComingSoon(context),
            semanticLabel: 'Filtrar',
            child: const SizedBox.square(
              dimension: 48,
              child: Center(
                child: Icone(
                  Icones.filter,
                  color: Cores.onSurfaceVariant,
                  strokeWidth: 1.8,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// «O teu código de amigo», com copiar e partilhar.
class _CodigoAmigo extends StatelessWidget {
  const _CodigoAmigo({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Cores.surfaceContainerLow,
        borderRadius: BorderRadius.circular(Raios.xl),
      ),
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    'O teu código de amigo',
                    style: Tipografia.bodySmall.copyWith(
                      height: 1.2,
                      color: Cores.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    code,
                    style: Tipografia.title.copyWith(
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.88,
                    ),
                  ),
                ],
              ),
            ),
          ),
          _BotaoRedondo(
            icon: Icones.copy,
            label: 'Copiar código',
            onTap: () {
              Clipboard.setData(ClipboardData(text: code)).ignore();
              mostrarAviso(context, 'Código copiado');
            },
          ),
          _BotaoRedondo(
            icon: Icones.share,
            label: 'Partilhar código',
            onTap: () => showComingSoon(context),
          ),
        ],
      ),
    );
  }
}

/// Botão redondo de 44 dp, branco com borda `divider`.
class _BotaoRedondo extends StatelessWidget {
  const _BotaoRedondo({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final Icones icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tocavel(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        width: Tamanhos.touchMin,
        height: Tamanhos.touchMin,
        decoration: BoxDecoration(
          color: Cores.surface,
          shape: BoxShape.circle,
          border: Border.all(color: Cores.divider, width: 1.5),
        ),
        alignment: Alignment.center,
        child: Icone(icon, size: 22, color: Cores.onSurface),
      ),
    );
  }
}

/// Um amigo, com o botão «Desafiar».
class _Amigo extends ConsumerWidget {
  const _Amigo({required this.person});

  final Pessoa person;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LinhaPessoa(
      avatar: AvatarPessoa(person, showOnline: true),
      name: person.name,
      subtitle: person.detail,
      trailing: BotaoPequeno(
        label: 'Desafiar',
        semanticLabel: 'Desafiar ${person.withArticle}',
        variant: TipoBotaoPequeno.tonal,
        onPressed: () => FluxoBatalha(context, ref).challenge(person.id),
      ),
    );
  }
}
