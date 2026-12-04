import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../theme/dash_colors.dart';

enum PanelExitAction { cancel, exitToHome, logout }

/// Diálogo de confirmación al pulsar "Atrás" en la vista raíz del panel,
/// evitando salidas accidentales.
Future<PanelExitAction> showPanelExitConfirmDialog(BuildContext context) async {
  final res = await showDialog<PanelExitAction>(
    context: context,
    barrierColor: DashColors.modalOverlay,
    builder: (ctx) => AlertDialog(
      backgroundColor: DashColors.cardDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        side: const BorderSide(color: DashColors.border2),
      ),
      title: const Text(
        'Salir del panel',
        style: TextStyle(
          color: DashColors.text1,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: const Text(
        '¿Deseas cerrar sesión o salir del panel?',
        style: TextStyle(color: DashColors.textMuted, fontSize: 13.5),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(PanelExitAction.cancel),
          child: const Text(
            'Cancelar',
            style: TextStyle(color: DashColors.textMuted),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(PanelExitAction.exitToHome),
          child: const Text(
            'Salir al inicio',
            style: TextStyle(color: DashColors.accent2),
          ),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(ctx).pop(PanelExitAction.logout),
          style: ElevatedButton.styleFrom(
            backgroundColor: DashColors.red,
            foregroundColor: Colors.white,
          ),
          child: const Text('Cerrar sesión'),
        ),
      ],
    ),
  );
  return res ?? PanelExitAction.cancel;
}
