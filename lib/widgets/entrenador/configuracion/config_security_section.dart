import 'package:flutter/material.dart';

import '../../../models/device_data.dart';
import '../../../services/api_service.dart';
import '../../../services/entrenador_panel_api.dart';
import 'config_btn.dart';
import 'config_card.dart';
import 'config_data.dart';
import 'config_devices_card.dart';
import 'config_section_header.dart';
import 'config_theme.dart';

class ConfigSecuritySection extends StatefulWidget {
  final ConfigToast onToast;
  final List<ConnectedDevice> devices;
  final bool loadingDevices;
  final String devicesError;
  final int? closingDeviceId;
  final bool closingOtherDevices;
  final VoidCallback onRetryDevices;
  final Future<void> Function(ConnectedDevice device) onCloseDevice;
  final Future<void> Function() onCloseOtherDevices;

  const ConfigSecuritySection({
    super.key,
    required this.onToast,
    required this.devices,
    required this.loadingDevices,
    required this.devicesError,
    required this.closingDeviceId,
    required this.closingOtherDevices,
    required this.onRetryDevices,
    required this.onCloseDevice,
    required this.onCloseOtherDevices,
  });

  @override
  State<ConfigSecuritySection> createState() => _ConfigSecuritySectionState();
}

class _ConfigSecuritySectionState extends State<ConfigSecuritySection> {
  final _actualCtrl = TextEditingController();
  final _nuevaCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _savingPassword = false;

  @override
  void dispose() {
    _actualCtrl.dispose();
    _nuevaCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _cambiarPassword() async {
    if (_savingPassword) return;
    final actual = _actualCtrl.text;
    final nueva = _nuevaCtrl.text;
    final confirm = _confirmCtrl.text;

    if (actual.isEmpty || nueva.isEmpty || confirm.isEmpty) {
      widget.onToast(
        '⚠️',
        'Completa todos los campos de contraseña.',
        ConfigTheme.danger,
      );
      return;
    }
    if (nueva.length < 8) {
      widget.onToast(
        '⚠️',
        'La nueva contraseña debe tener al menos 8 caracteres.',
        ConfigTheme.danger,
      );
      return;
    }
    if (nueva != confirm) {
      widget.onToast(
        '⚠️',
        'Las contraseñas nuevas no coinciden.',
        ConfigTheme.danger,
      );
      return;
    }

    setState(() => _savingPassword = true);
    try {
      final msg = await ApiService().cambiarPasswordEntrenador(
        passwordActual: actual,
        passwordNueva: nueva,
      );
      if (!mounted) return;
      _actualCtrl.clear();
      _nuevaCtrl.clear();
      _confirmCtrl.clear();
      widget.onToast('🔑', msg, ConfigTheme.accent5);
    } on ApiException catch (e) {
      if (!mounted || e.isUnauthorized) return;
      widget.onToast('⚠️', e.message, ConfigTheme.danger);
    } catch (_) {
      if (!mounted) return;
      widget.onToast(
        '⚠️',
        'No se pudo actualizar la contraseña.',
        ConfigTheme.danger,
      );
    } finally {
      if (mounted) setState(() => _savingPassword = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fields = [
      ('CONTRASEÑA ACTUAL', _actualCtrl),
      ('NUEVA CONTRASEÑA', _nuevaCtrl),
      ('CONFIRMAR CONTRASEÑA', _confirmCtrl),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ConfigSectionHeader(
          'Seguridad',
          'Actualiza tu contraseña y administra tus dispositivos conectados.',
        ),
        ConfigCard(
          title: 'Contraseña',
          children: [
            for (final f in fields)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      f.$1,
                      style: const TextStyle(
                        fontSize: 11,
                        color: ConfigTheme.muted,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: ConfigTheme.panel2,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: ConfigTheme.border),
                      ),
                      child: TextField(
                        controller: f.$2,
                        obscureText: true,
                        enabled: !_savingPassword,
                        cursorColor: ConfigTheme.accent,
                        style: const TextStyle(
                          color: ConfigTheme.text,
                          fontSize: 13,
                        ),
                        decoration: const InputDecoration(
                          hintText: '••••••••',
                          hintStyle: TextStyle(color: ConfigTheme.muted),
                          border: InputBorder.none,
                          isCollapsed: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: ConfigBtn(
                label: _savingPassword
                    ? 'Actualizando…'
                    : 'Cambiar contraseña',
                style: ConfigBtnStyle.success,
                onTap: _savingPassword ? () {} : _cambiarPassword,
              ),
            ),
          ],
        ),
        ConfigDevicesCard(
          devices: widget.devices,
          loading: widget.loadingDevices,
          error: widget.devicesError,
          closingId: widget.closingDeviceId,
          closingOthers: widget.closingOtherDevices,
          onRetry: widget.onRetryDevices,
          onCloseDevice: widget.onCloseDevice,
          onCloseOthers: widget.onCloseOtherDevices,
        ),
      ],
    );
  }
}
