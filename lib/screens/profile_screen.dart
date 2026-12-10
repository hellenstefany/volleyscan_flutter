import 'package:flutter/material.dart';
import '../models/preferences_data.dart';
import '../models/profile_data.dart';
import '../services/api_service.dart';
import '../services/usuario_extra_api.dart';
import '../theme/app_theme.dart';
import '../theme/dash_colors.dart';
import '../utils/bottom_nav_router.dart';
import '../widgets/usuario/drawer/menu_button.dart';
import '../widgets/usuario/perfil/personal_info_form.dart';
import '../widgets/usuario/perfil/preferences_form.dart';
import '../widgets/usuario/perfil/profile_header_bar.dart';
import '../widgets/usuario/perfil/profile_photo_picker.dart';
import '../widgets/usuario/perfil/profile_section_tabs.dart';
import '../widgets/usuario/perfil/profile_summary_card.dart';
import '../widgets/usuario/perfil/security_form.dart';
import '../widgets/usuario/shared/dashboard_bottom_nav.dart';
import 'login_screen.dart';

/// Pantalla "Perfil de Usuario" alineada con `VolleyScan_Next/src/app/usuario/perfil/page.jsx`.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.userName = '', this.photoPath});

  final String userName;
  final String? photoPath;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _photoPicker = ProfilePhotoPicker();

  ProfileSection _section = ProfileSection.personal;
  bool _loading = true;
  String? _error;
  bool _uploadingPhoto = false;

  ProfileData? _profile;
  PreferencesData? _prefs;

  @override
  void initState() {
    super.initState();
    _cargarPerfil();
  }

  Future<void> _cargarPerfil() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final api = ApiService();
    await Future.wait([
      api.obtenerPerfil().then((data) {
        if (mounted) {
          setState(() {
            _profile = data;
            _loading = false;
          });
        }
      }).catchError((Object err) {
        if (mounted) {
          setState(() {
            _loading = false;
            _error = err is ApiException
                ? err.message
                : 'No se pudo cargar la información del perfil.';
          });
        }
      }),
      api.obtenerConfiguracion().then((cfg) {
        if (mounted) setState(() => _prefs = cfg);
      }).catchError((_) {}),
    ]);
  }

  Future<void> _saveProfile(ProfileData updated) async {
    final current = _profile;
    if (current == null) return;
    final cambios = updated.diffFrom(current);
    if (cambios.isEmpty) {
      showAppToast(context, 'No hay cambios para guardar.', type: 'info');
      return;
    }
    final saved = await ApiService().actualizarPerfil(cambios);
    if (!mounted) return;
    setState(() => _profile = saved);
    showAppToast(context, '✓ Información personal guardada.', type: 'ok');
  }

  Future<void> _savePreferences(PreferencesData data) async {
    if (_prefs == null) return;
    final saved = await ApiService().actualizarConfiguracion(data);
    if (!mounted) return;
    setState(() => _prefs = saved);
    showAppToast(context, '✓ Preferencias guardadas.', type: 'ok');
  }

  Future<String> _changePassword(String current, String next) {
    return ApiService().cambiarPasswordPerfil(
      passwordActual: current,
      passwordNueva: next,
    );
  }

  Future<void> _deleteAccount() async {
    try {
      await ApiService().eliminarCuentaUsuario();
      if (!mounted) return;
      showAppToast(context, 'Tu cuenta ha sido eliminada.', type: 'info');
      final nav = ApiService.navigatorKey.currentState ?? Navigator.of(context);
      nav.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    } on ApiException catch (err) {
      if (mounted && !err.isUnauthorized) {
        showAppToast(context, err.message, type: 'error');
      }
    } catch (_) {
      if (mounted) {
        showAppToast(context, 'No se pudo eliminar la cuenta.', type: 'error');
      }
    }
  }

  Future<void> _changePhoto() async {
    if (_uploadingPhoto || _profile == null) return;
    PickedProfilePhoto? picked;
    try {
      picked = await _photoPicker.pickFromGallery();
    } on ProfilePhotoValidationException catch (err) {
      if (mounted) showAppToast(context, err.message, type: 'error');
      return;
    }
    if (picked == null || !mounted) return;

    setState(() => _uploadingPhoto = true);
    try {
      final nuevaUrl = await ApiService().subirFotoPerfil(
        bytes: picked.bytes,
        filename: picked.filename,
      );
      if (!mounted) return;
      setState(() => _profile = _profile!.copyWith(fotoUrl: nuevaUrl));
      showAppToast(context, '✓ Foto actualizada.', type: 'ok');
    } on ApiException catch (err) {
      if (mounted) showAppToast(context, err.message, type: 'error');
    } catch (_) {
      if (mounted) {
        showAppToast(context, 'Error al subir la foto.', type: 'error');
      }
    } finally {
      if (mounted) setState(() => _uploadingPhoto = false);
    }
  }

  Future<void> _removePhoto() async {
    if (_uploadingPhoto || _profile == null) return;
    setState(() => _uploadingPhoto = true);
    try {
      await ApiService().eliminarFotoPerfil();
      if (!mounted) return;
      setState(() => _profile = _profile!.copyWith(clearFotoUrl: true));
      showAppToast(context, 'Foto eliminada.', type: 'info');
    } on ApiException catch (err) {
      if (mounted) showAppToast(context, err.message, type: 'error');
    } catch (_) {
      if (mounted) {
        showAppToast(context, 'No se pudo quitar la foto.', type: 'error');
      }
    } finally {
      if (mounted) setState(() => _uploadingPhoto = false);
    }
  }

  String get _effectiveName {
    if (_profile != null) return _profile!.fullName;
    if (widget.userName.trim().isNotEmpty) return widget.userName.trim();
    return 'Atleta';
  }

  String? get _effectivePhoto => _profile?.fotoUrl ?? widget.photoPath;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: DashColors.bg,
      drawer: UserDrawer(
        selectedId: 'perfil',
        userName: _effectiveName,
        photoUrl: _effectivePhoto,
      ),
      bottomNavigationBar: DashboardBottomNav(
        currentIndex: 4,
        onTap: (i) => goToTab(context, i, current: 4, userName: _effectiveName),
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppGradients.userPanelBg),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              ProfileHeaderBar(
                onOpenDrawer: () => _scaffoldKey.currentState?.openDrawer(),
              ),
              Expanded(
                child: RefreshIndicator(
                  color: DashColors.blueLight,
                  backgroundColor: DashColors.card,
                  onRefresh: _cargarPerfil,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: _buildBody(),
                      ),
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

  Widget _buildBody() {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 80),
        child: Center(
          child: CircularProgressIndicator(color: DashColors.blueLight),
        ),
      );
    }
    if (_error != null || _profile == null) {
      return ProfileErrorCard(
        message: _error ?? 'No se pudo cargar el perfil.',
        onRetry: _cargarPerfil,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProfileSummaryCard(
          name: _profile!.fullName,
          level: _profile!.nivel,
          role: _profile!.rolLabel,
          photoPath: _profile!.fotoUrl,
        ),
        const SizedBox(height: 14),
        ProfileSectionTabs(
          selected: _section,
          onSelected: (s) => setState(() => _section = s),
        ),
        const SizedBox(height: 14),
        _content(),
      ],
    );
  }

  Widget _content() {
    switch (_section) {
      case ProfileSection.personal:
        return PersonalInfoForm(
          initial: _profile!,
          uploadingPhoto: _uploadingPhoto,
          onSave: _saveProfile,
          onChangePhoto: _changePhoto,
          onRemovePhoto: _removePhoto,
        );
      case ProfileSection.preferences:
        return PreferencesForm(
          initial: _prefs ?? PreferencesData.defaults,
          enabled: _prefs != null,
          onSave: _savePreferences,
        );
      case ProfileSection.security:
        return SecurityForm(
          onChangePassword: _changePassword,
          onDeleteAccount: _deleteAccount,
        );
    }
  }
}
