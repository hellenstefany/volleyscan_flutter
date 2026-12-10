import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../../../theme/dash_colors.dart';

class _TechniqueOption {
  final String id;
  final String label;
  const _TechniqueOption(this.id, this.label);
}

/// Barra de controles para elegir técnica, encender/detener cámara, ver métricas
/// de sesión (repeticiones y FPS) y finalizar/guardar en el backend.
class AnalysisControlsBar extends StatelessWidget {
  final String selectedTechnique;
  final ValueChanged<String> onTechniqueChanged;
  final bool cameraOn;
  final VoidCallback onToggleCamera;
  final int repetitionsCount;
  final double fps;
  final int? lastScore;
  final bool isSaving;
  final VoidCallback onSaveSession;

  const AnalysisControlsBar({
    super.key,
    required this.selectedTechnique,
    required this.onTechniqueChanged,
    required this.cameraOn,
    required this.onToggleCamera,
    required this.repetitionsCount,
    required this.fps,
    this.lastScore,
    required this.isSaving,
    required this.onSaveSession,
  });

  static const List<_TechniqueOption> _options = [
    _TechniqueOption('auto', 'Auto'),
    _TechniqueOption('remate', 'Remate'),
    _TechniqueOption('saque', 'Saque'),
    _TechniqueOption('pase', 'Voleo'),
    _TechniqueOption('bloqueo', 'Bloqueo'),
    _TechniqueOption('recepcion', 'Recepción'),
  ];

  @override
  Widget build(BuildContext context) {
    final canSave = repetitionsCount > 0 && !isSaving;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DashColors.cardDark,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: DashColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Técnica a analizar',
            style: TextStyle(
              color: DashColors.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final opt in _options)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(opt.label),
                      selected: selectedTechnique == opt.id,
                      onSelected: (_) => onTechniqueChanged(opt.id),
                      selectedColor: DashColors.blueLight,
                      backgroundColor: DashColors.surface,
                      side: BorderSide(
                        color: selectedTechnique == opt.id
                            ? DashColors.accent2
                            : DashColors.border2,
                      ),
                      labelStyle: TextStyle(
                        color: selectedTechnique == opt.id
                            ? DashColors.textPrimary
                            : DashColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _MetricBadge(
                icon: Icons.repeat_rounded,
                label: 'Reps',
                value: '$repetitionsCount',
                accent: DashColors.cyan,
              ),
              const SizedBox(width: 10),
              _MetricBadge(
                icon: Icons.speed_rounded,
                label: 'FPS',
                value: cameraOn ? fps.toStringAsFixed(0) : '0',
                accent: DashColors.green,
              ),
              if (lastScore != null) ...[
                const SizedBox(width: 10),
                _MetricBadge(
                  icon: Icons.star_rounded,
                  label: 'Último',
                  value: '$lastScore%',
                  accent: DashColors.amber,
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onToggleCamera,
                  icon: Icon(
                    cameraOn
                        ? Icons.videocam_off_rounded
                        : Icons.videocam_rounded,
                    size: 18,
                  ),
                  label: Text(
                    cameraOn ? 'Detener cámara' : 'Activar cámara',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cameraOn
                        ? DashColors.red
                        : DashColors.blueLight,
                    foregroundColor: DashColors.textPrimary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.btn),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: canSave ? onSaveSession : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: DashColors.greenStrong,
                    disabledBackgroundColor: DashColors.surface,
                    foregroundColor: DashColors.textPrimary,
                    disabledForegroundColor: DashColors.text3,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.btn),
                    ),
                  ),
                  child: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: DashColors.textPrimary,
                          ),
                        )
                      : const Text(
                          'Finalizar y Guardar',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  const _MetricBadge({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: DashColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.sm),
          border: Border.all(color: DashColors.borderSubtle),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: accent),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: DashColors.textMuted,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    value,
                    style: const TextStyle(
                      color: DashColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
