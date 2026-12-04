import 'package:flutter/material.dart';

import '../../models/device_data.dart';
import '../../services/api_service.dart';
import '../../services/entrenador_panel_api.dart';
import '../../theme/app_theme.dart';
import '../../widgets/entrenador/configuracion/config_body_layout.dart';
import '../../widgets/entrenador/configuracion/config_confirm_dialog.dart';
import '../../widgets/entrenador/configuracion/config_data.dart';
import '../../widgets/entrenador/configuracion/config_devices_card.dart';
import '../../widgets/entrenador/configuracion/config_general_section.dart';
import '../../widgets/entrenador/configuracion/config_notifications_section.dart';
import '../../widgets/entrenador/configuracion/config_security_section.dart';
import '../../widgets/entrenador/configuracion/config_theme.dart';
import '../../widgets/entrenador/configuracion/config_topbar.dart';
import '../login_screen.dart';

class ConfiguracionScreen extends StatefulWidget {
  final VoidCallback? onLogout;

  const ConfiguracionScreen({super.key, this.onLogout});

  @override
  State<ConfiguracionScreen> createState() => _ConfiguracionScreenState();
}

class _ConfiguracionScreenState extends State<ConfiguracionScreen> {
  String _section = 'General';
  bool _dirty = false;
  bool _savingConfig = false;
  bool _loggingOut = false;

  Map<String, dynamic> _v = configDefaults();
  Map<String, dynamic> _saved = configDefaults();

  List<ConnectedDevice> _devices = const <ConnectedDevice>[];
  bool _loadingDevices = true;
  String _devicesError = '';
  int? _closingDeviceId;
  bool _closingOtherDevices = false;

  @override
  void initState() {
    super.initState();
    _cargarTodo();
  }

  Future<void> _cargarTodo() async {
    await Future.wait([_cargarConfiguracion(), _cargarDispositivos()]);
  }

  Future<void> _cargarConfiguracion() async {
    try {
      final raw = await ApiService().obtenerConfiguracionEntrenador();
      if (!mounted) return;
      final normalized = configFromApi(raw);
      setState(() {
        _v = Map.of(normalized);
        _saved = Map.of(normalized);
        _dirty = false;
      });
    } on ApiException catch (e) {
      if (!mounted || e.isUnauthorized) return;
      _toast('⚠️', e.message, ConfigTheme.danger);
    } catch (_) {
      if (!mounted) return;
      _toast('⚠️', 'No se pudo cargar la configuración.', ConfigTheme.danger);
    }
  }

  Future<void> _cargarDispositivos() async {
    if (mounted) {
      setState(() {
        _loadingDevices = true;
        _devicesError = '';
      });
    }
    try {
      final list = await ApiService().listarDispositivos();
      if (!mounted) return;
      setState(() {
        _devices = list;
        _loadingDevices = false;
        _devicesError = '';
      });
    } on ApiException catch (e) {
      if (!mounted || e.isUnauthorized) return;
      setState(() {
        _loadingDevices = false;
        _devicesError = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadingDevices = false;
        _devicesError = 'No se pudieron cargar los dispositivos conectados.';
      });
    }
  }

  Future<void> _cerrarDispositivo(ConnectedDevice device) async {
    if (_closingDeviceId != null || _closingOtherDevices) return;
    setState(() => _closingDeviceId = device.id);
    try {
      await ApiService().cerrarDispositivo(device.id);
      if (!mounted) return;
      setState(() {
        _devices = _devices.where((d) => d.id != device.id).toList();
      });
      showAppToast(context, 'Sesión cerrada en "${device.nombre}".');
    } catch (e) {
      if (!mounted) return;
      showConfigApiError(context, e, 'No se pudo cerrar el dispositivo.');
    } finally {
      if (mounted) setState(() => _closingDeviceId = null);
    }
  }

  Future<void> _cerrarOtrosDispositivos() async {
    if (_closingOtherDevices || _closingDeviceId != null) return;
    setState(() => _closingOtherDevices = true);
    try {
      final cerrados = await ApiService().cerrarOtrosDispositivos();
      if (!mounted) return;
      setState(() {
        _devices = _devices.where((d) => d.actual).toList();
      });
      showAppToast(
        context,
        cerrados > 0
            ? 'Se cerraron $cerrados sesiones en otros dispositivos.'
            : 'No había otras sesiones activas.',
      );
    } catch (e) {
      if (!mounted) return;
      showConfigApiError(
        context,
        e,
        'No se pudieron cerrar las otras sesiones.',
      );
    } finally {
      if (mounted) setState(() => _closingOtherDevices = false);
    }
  }

  void _set(String key, dynamic value) {
    setState(() {
      _v[key] = value;
      _dirty = configDiff(_v, _saved).isNotEmpty;
    });
  }

  void _toast(String icon, String msg, [Color color = ConfigTheme.accent]) {
    final type = color == ConfigTheme.danger
        ? 'error'
        : color == ConfigTheme.accent5
            ? 'success'
            : 'info';
    showAppToast(context, icon.isNotEmpty ? '$icon $msg' : msg, type: type);
  }

  Future<void> _saveAll() async {
    if (_savingConfig) return;
    final diff = configDiff(_v, _saved);
    if (diff.isEmpty) {
      setState(() => _dirty = false);
      return;
    }
    setState(() => _savingConfig = true);
    try {
      final updated = await ApiService().actualizarConfiguracionEntrenador(diff);
      if (!mounted) return;
      final normalized = configFromApi({..._v, ...updated});
      setState(() {
        _v = Map.of(normalized);
        _saved = Map.of(normalized);
        _dirty = false;
      });
      _toast('✅', 'Configuración guardada correctamente', ConfigTheme.accent5);
    } on ApiException catch (e) {
      if (!mounted || e.isUnauthorized) return;
      _toast('⚠️', e.message, ConfigTheme.danger);
    } catch (_) {
      if (!mounted) return;
      _toast('⚠️', 'No se pudo guardar la configuración.', ConfigTheme.danger);
    } finally {
      if (mounted) setState(() => _savingConfig = false);
    }
  }

  void _discard() {
    setState(() {
      _v = Map.of(_saved);
      _dirty = false;
    });
    _toast('↩', 'Cambios descartados', ConfigTheme.muted);
  }

  Future<void> _logout() async {
    if (_loggingOut) return;
    final ok = await showConfigConfirmDialog(
      context,
      title: 'Cerrar sesión',
      message: '¿Seguro que deseas cerrar tu sesión en este dispositivo?',
      confirmLabel: 'Cerrar sesión',
    );
    if (!ok || !mounted) return;
    setState(() => _loggingOut = true);
    if (widget.onLogout != null) {
      widget.onLogout!();
      return;
    }
    final nav = ApiService.navigatorKey.currentState ?? Navigator.of(context);
    await ApiService().cerrarSesionCompleta();
    if (mounted) showAppToast(context, '👋 Sesión cerrada', type: 'info');
    nav.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Widget _buildSection(double w) {
    switch (_section) {
      case 'seguridad':
        return ConfigSecuritySection(
          onToast: _toast,
          devices: _devices,
          loadingDevices: _loadingDevices,
          devicesError: _devicesError,
          closingDeviceId: _closingDeviceId,
          closingOtherDevices: _closingOtherDevices,
          onRetryDevices: _cargarDispositivos,
          onCloseDevice: _cerrarDispositivo,
          onCloseOtherDevices: _cerrarOtrosDispositivos,
        );
      case 'notificaciones':
        return ConfigNotificationsSection(values: _v, onSet: _set);
      default:
        return ConfigGeneralSection(
          width: w,
          values: _v,
          onSet: _set,
          onLogout: _logout,
          loggingOut: _loggingOut,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, outer) {
        final narrow = outer.maxWidth < 900;
        return Material(
          color: ConfigTheme.bg,
          child: Column(
            children: [
              ConfigTopbar(
                narrow: narrow,
                dirty: _dirty,
                onDiscard: _discard,
                onSave: _saveAll,
              ),
              Expanded(
                child: ConfigBodyLayout(
                  narrow: narrow,
                  section: _section,
                  onSelectSection: (s) => setState(() => _section = s),
                  onRefresh: _cargarTodo,
                  sectionBuilder: _buildSection,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
