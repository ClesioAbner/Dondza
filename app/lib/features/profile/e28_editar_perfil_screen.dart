import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/aparencia.dart';
import '../../app/paginas.dart';
import '../../app/rotas.dart';
import '../../core/account/controlador_conta.dart';
import '../../core/account/perfil.dart';
import '../../core/imagens.dart';
import '../../core/widgets/componentes.dart';
import 'domain/resumo_perfil.dart';
import 'widgets/com_resumo.dart';

/// E28 · Editar perfil: foto, nome, nome de utilizador, classe e
/// província. «Guardar» grava e volta ao perfil.
class EcraEditarPerfil extends StatelessWidget {
  const EcraEditarPerfil({super.key});

  @override
  Widget build(BuildContext context) {
    return ComResumo(
      builder: (context, profile, data) =>
          _Formulario(profile: profile, data: data),
    );
  }
}

class _Formulario extends ConsumerStatefulWidget {
  const _Formulario({required this.profile, required this.data});

  final Perfil profile;
  final ResumoPerfil data;

  @override
  ConsumerState<_Formulario> createState() => _EstadoFormulario();
}

class _EstadoFormulario extends ConsumerState<_Formulario> {
  late final _name = TextEditingController(text: widget.profile.name);
  late final _username = TextEditingController(text: widget.profile.handle);
  late final _grade = TextEditingController(text: widget.profile.grade);
  late final _province = TextEditingController(text: widget.profile.province);
  late String? _photo = widget.profile.photo;

  @override
  void dispose() {
    for (final c in [_name, _username, _grade, _province]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _valid => _name.text.trim().isNotEmpty;

  void _save() {
    String? text(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    ref
        .read(contaProvider.notifier)
        .update(
          (p) => p.copyWith(
            name: _name.text.trim(),
            username: text(_username)?.replaceAll('@', ''),
            grade: text(_grade),
            province: text(_province),
            photo: _photo,
          ),
        );
    context.popOrGo(Rotas.perfil);
  }

  /// Sem câmara nesta fase: passa para a foto de exemplo seguinte.
  void _nextPhoto() {
    final photos = widget.data.photos;
    final index = photos.indexOf(_photo ?? '');
    setState(() => _photo = photos[(index + 1) % photos.length]);
  }

  Future<void> _choose(
    TextEditingController field,
    String title,
    List<String> options,
  ) async {
    final choice = await escolherOpcao(
      context,
      title: title,
      options: options,
      selected: field.text,
    );
    if (choice != null) setState(() => field.text = choice);
  }

  @override
  Widget build(BuildContext context) {
    final initials = Perfil(name: _name.text.isEmpty ? '?' : _name.text);
    return EcraFormulario(
      title: 'Editar perfil',
      onBack: () => context.popOrGo(Rotas.perfil),
      trailing: BotaoLigacao(
        label: 'Guardar',
        onPressed: _valid ? _save : null,
        style: Tipografia.body.copyWith(
          fontWeight: FontWeight.w500,
          color: _valid ? Cores.primary : Cores.outline,
        ),
      ),
      children: [
        const SizedBox(height: 4),
        Center(
          child: Avatar(
            size: 96,
            photo: switch (_photo) {
              final photo? => Imagens.photo(photo),
              null => null,
            },
            initials: initials.initials,
            badge: Icones.camera,
            badgeSize: 32,
            badgeInset: 0,
            badgeLabel: 'Mudar foto',
            onBadge: _nextPhoto,
          ),
        ),
        // A ligação tem 32 dp no HTML; aqui 44 (alvo mínimo), 6 dp a mais
        // em cima e em baixo.
        const SizedBox(height: 2),
        Center(
          child: BotaoLigacao(label: 'Mudar foto', onPressed: _nextPhoto),
        ),
        const SizedBox(height: 14),
        CampoContorno(
          label: 'Nome',
          controller: _name,
          icon: Icones.user,
          hint: 'Como te chamas?',
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 20),
        CampoContorno(
          label: 'Nome de utilizador',
          controller: _username,
          prefix: '@',
          hint: 'nome.apelido',
          helper: 'Os amigos encontram-te por aqui.',
        ),
        const SizedBox(height: 20),
        CampoContorno(
          label: 'Classe',
          controller: _grade,
          hint: 'Escolhe',
          helper: 'Ajusta as perguntas ao teu nível. É opcional.',
          onTap: () => _choose(_grade, 'Classe', widget.data.grades),
        ),
        const SizedBox(height: 20),
        CampoContorno(
          label: 'Província',
          controller: _province,
          hint: 'Escolhe',
          onTap: () => _choose(_province, 'Província', widget.data.provinces),
        ),
      ],
    );
  }
}
