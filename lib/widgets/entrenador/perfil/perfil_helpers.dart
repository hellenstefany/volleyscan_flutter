import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../../../theme/dash_colors.dart';

/// Banner de error con botón Reintentar para el Perfil de Entrenador.
class PerfilErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const PerfilErrorBanner({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: DashColors.cardDark,
        borderRadius: BorderRadius.circular(AppRadii.panel),
        border: Border.all(color: DashColors.dangerOutlineBorder),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: DashColors.red,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 13, color: DashColors.text1),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: const Text(
              'Reintentar',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: DashColors.accent2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Diálogo de confirmación para eliminar un logro del entrenador.
Future<bool> showDeleteLogroConfirmDialog(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    barrierColor: DashColors.modalOverlay,
    builder: (ctx) => AlertDialog(
      backgroundColor: DashColors.card2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        side: const BorderSide(color: DashColors.border2),
      ),
      title: const Text(
        'Eliminar logro',
        style: TextStyle(color: DashColors.text1, fontSize: 18),
      ),
      content: const Text(
        '¿Eliminar este logro?',
        style: TextStyle(color: DashColors.textMuted),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text(
            'Cancelar',
            style: TextStyle(color: DashColors.textMuted),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text(
            'Eliminar',
            style: TextStyle(color: DashColors.red),
          ),
        ),
      ],
    ),
  );
  return ok == true;
}
