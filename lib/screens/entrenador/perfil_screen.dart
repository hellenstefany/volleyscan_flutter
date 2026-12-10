import 'package:flutter/material.dart';

import 'package:volleyscan_mobile/services/api_service.dart';
import 'package:volleyscan_mobile/services/entrenador_panel_api.dart';
import 'package:volleyscan_mobile/theme/app_theme.dart';
import 'package:volleyscan_mobile/theme/dash_colors.dart';
import 'package:volleyscan_mobile/widgets/entrenador/perfil/perfil_achievements_card.dart';
import 'package:volleyscan_mobile/widgets/entrenador/perfil/perfil_header.dart';
import 'package:volleyscan_mobile/widgets/entrenador/perfil/perfil_helpers.dart';
import 'package:volleyscan_mobile/widgets/entrenador/perfil/perfil_info_card.dart';
import 'package:volleyscan_mobile/widgets/entrenador/perfil/perfil_logro_dialog.dart';
import 'package:volleyscan_mobile/widgets/entrenador/perfil/perfil_model.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  EntrenadorPerfilData? _profile;
  bool _loading = true;
  bool _saving = false;
  bool _isEditing = false;
  String? _error;

  final _nombreCtrl = TextEditingController();
  final _apellidoCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _clubCtrl = TextEditingController();
  final _experienceCtrl = TextEditingController();
  String _level = 'intermedio';

  List<Achievement> _achievements = const [];

  @override
  void initState() {
    super.initState();
    _cargarPerfil();
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _apellidoCtrl.dispose();
    _phoneCtrl.dispose();
    _clubCtrl.dispose();
    _experienceCtrl.dispose();
    super.dispose();
  }

  void _syncFormFromProfile(EntrenadorPerfilData p) {
    _nombreCtrl.text = p.nombre;
    _apellidoCtrl.text = p.apellido;
    _phoneCtrl.text = p.telefono;
    _clubCtrl.text = p.club;
    _experienceCtrl.text = p.experiencia;
    _level = normalizeCoachNivelValue(p.nivel);
  }

  Future<void> _cargarPerfil() async {
    final guardado = await ApiService.getUsuario();
    if (mounted && guardado != null && _profile == null) {
      final cached = EntrenadorPerfilData.fromJson(guardado);
      setState(() {
        _profile = cached;
        _syncFormFromProfile(cached);
      });
    }
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final remoto = await ApiService().obtenerPerfilEntrenador();
      if (!mounted) return;
      setState(() {
        _profile = remoto;
        _achievements = remoto.logros;
        _syncFormFromProfile(remoto);
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted || e.isUnauthorized) return;
      setState(() {
        _error = e.message.isNotEmpty
            ? e.message
            : 'No se pudo cargar la información del perfil';
        _loading = false;
      });
      showAppToast(context, _error!, type: 'error');
    } catch (_) {
      if (!mounted) return;
      const msg = 'No se pudo cargar la información del perfil';
      setState(() {
        _error = msg;
        _loading = false;
      });
      showAppToast(context, msg, type: 'error');
    }
  }

  void _toggleEdit() {
    if (_profile == null || _saving) return;
    setState(() {
      _syncFormFromProfile(_profile!);
      _isEditing = !_isEditing;
    });
  }

  Future<void> _saveProfile() async {
    if (_saving) return;
    final nombre = _nombreCtrl.text.trim();
    final apellido = _apellidoCtrl.text.trim();
    if (nombre.isEmpty) {
      showAppToast(context, 'El nombre no puede estar vacío', type: 'error');
      return;
    }
    setState(() => _saving = true);
    try {
      final actualizado = await ApiService().actualizarPerfilEntrenador({
        'nombre': nombre,
        'apellido': apellido,
        'telefono': _phoneCtrl.text.trim(),
        'club': _clubCtrl.text.trim(),
        'experiencia': _experienceCtrl.text.trim(),
        'nivel': _level,
      });
      if (!mounted) return;
      setState(() {
        _profile = actualizado;
        _achievements = actualizado.logros.isNotEmpty
            ? actualizado.logros
            : _achievements;
        _syncFormFromProfile(actualizado);
        _isEditing = false;
        _saving = false;
      });
      showAppToast(context, 'Perfil actualizado correctamente', type: 'success');
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      if (!e.isUnauthorized) showAppToast(context, e.message, type: 'error');
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      showAppToast(context, 'Error al actualizar el perfil', type: 'error');
    }
  }

  void _cancelEdit() {
    if (_profile != null) _syncFormFromProfile(_profile!);
    setState(() => _isEditing = false);
    showAppToast(context, 'Edición cancelada', type: 'info');
  }

  Future<void> _addAchievement() async {
    final draft = await showDialog<Achievement>(
      context: context,
      barrierColor: DashColors.modalOverlay,
      builder: (_) => const LogroDialog(),
    );
    if (draft == null || !mounted) return;
    try {
      final created = await ApiService().crearLogroEntrenador(
        titulo: draft.title,
        descripcion: draft.description,
        icono: draft.icon,
      );
      if (!mounted) return;
      setState(() => _achievements = [created, ..._achievements]);
      showAppToast(context, '"${created.title}" añadido', type: 'success');
    } on ApiException catch (e) {
      if (!mounted || e.isUnauthorized) return;
      showAppToast(context, e.message, type: 'error');
    } catch (_) {
      if (!mounted) return;
      showAppToast(context, 'No se pudo guardar el logro', type: 'error');
    }
  }

  Future<void> _deleteAchievement(String id) async {
    final ok = await showDeleteLogroConfirmDialog(context);
    if (!ok || !mounted) return;
    try {
      await ApiService().eliminarLogroEntrenador(id);
      if (!mounted) return;
      setState(
        () => _achievements = _achievements.where((a) => a.id != id).toList(),
      );
      showAppToast(context, 'Logro eliminado', type: 'success');
    } on ApiException catch (e) {
      if (!mounted || e.isUnauthorized) return;
      showAppToast(context, e.message, type: 'error');
    } catch (_) {
      if (!mounted) return;
      showAppToast(context, 'No se pudo eliminar el logro', type: 'error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.of(context).size.width < 900;
    return Material(
      color: DashColors.bg,
      child: RefreshIndicator(
        color: DashColors.blueLight,
        backgroundColor: DashColors.cardDark,
        onRefresh: _cargarPerfil,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(20, narrow ? 64 : 24, 20, 100),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: LayoutBuilder(
                builder: (context, c) {
                  final ancho = c.maxWidth > 900;
                  final info = PerfilInfoCard(
                    isEditing: _isEditing,
                    loading: _loading,
                    saving: _saving,
                    profile: _profile,
                    nombreCtrl: _nombreCtrl,
                    apellidoCtrl: _apellidoCtrl,
                    phoneCtrl: _phoneCtrl,
                    clubCtrl: _clubCtrl,
                    experienceCtrl: _experienceCtrl,
                    level: _level,
                    onLevel: (v) => setState(() => _level = v),
                    onSave: _saveProfile,
                    onCancel: _cancelEdit,
                  );
                  final logros = PerfilAchievementsCard(
                    achievements: _achievements,
                    onAdd: _addAchievement,
                    onDelete: _deleteAchievement,
                  );
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_error != null)
                        PerfilErrorBanner(
                          message: _error!,
                          onRetry: _cargarPerfil,
                        ),
                      PerfilHeader(
                        ancho: ancho,
                        isEditing: _isEditing,
                        loading: _loading,
                        profile: _profile,
                        onToggleEdit: _profile == null ? null : _toggleEdit,
                      ),
                      const SizedBox(height: 32),
                      if (ancho)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: info),
                            const SizedBox(width: 32),
                            SizedBox(width: 360, child: logros),
                          ],
                        )
                      else ...[
                        info,
                        const SizedBox(height: 24),
                        logros,
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
