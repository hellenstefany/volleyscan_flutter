import 'package:flutter/material.dart';

import '../../../theme/dash_colors.dart';

/// Vistas informativas (instrucciones, Web, permiso denegado, error) para el panel de cámara.
class AnalysisCameraInfoBox extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const AnalysisCameraInfoBox({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 10),
      child: Column(
        children: [
          Icon(icon, size: 42, color: DashColors.accent2),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: DashColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: DashColors.textMuted,
              fontSize: 13.5,
              height: 1.4,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onAction,
              style: ElevatedButton.styleFrom(
                backgroundColor: DashColors.blueLight,
                foregroundColor: DashColors.textPrimary,
              ),
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

/// Guía de encuadre mostrada cuando la cámara está apagada.
class AnalysisCameraInstructions extends StatelessWidget {
  const AnalysisCameraInstructions({super.key});

  static const _tips = [
    'Cámara fija, de lado o en diagonal',
    'Cuerpo completo dentro del marco',
    'A 3 o 4 metros, con luz de frente',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Activa la cámara y colócate en el marco.',
          style: TextStyle(
            color: DashColors.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 14),
        for (final t in _tips)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  size: 18,
                  color: DashColors.cyan,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    t,
                    style: const TextStyle(
                      color: DashColors.textSecondary,
                      fontSize: 14.5,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 6),
        const Text(
          'El video se procesa en tu dispositivo con ML Kit y no se sube a ningún servidor.',
          style: TextStyle(
            color: DashColors.textMuted,
            fontSize: 13,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
