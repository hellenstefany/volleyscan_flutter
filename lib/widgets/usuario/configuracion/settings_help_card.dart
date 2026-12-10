import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/dash_colors.dart';
import '../shared/dash_card.dart';
import 'settings_help_modals.dart';
import 'settings_support_modal.dart';

/// Sección "Ayuda y soporte" (`SeccionAyuda.jsx` en Next) conectada a
/// `POST /api/usuario/soporte/`.
class SettingsHelpCard extends StatelessWidget {
  const SettingsHelpCard({super.key});

  @override
  Widget build(BuildContext context) {
    final items = <(IconData, String, String, VoidCallback)>[
      (
        Icons.menu_book_rounded,
        'Centro de ayuda',
        'Guías y preguntas frecuentes',
        () => showHelpCenterModal(context),
      ),
      (
        Icons.mail_rounded,
        'Contactar soporte',
        'volleyscan@gmail.com',
        () => showSettingsSupportModal(
              context,
              isReport: false,
              frameBuilder: buildSettingsHelpModalFrame,
            ),
      ),
      (
        Icons.bug_report_rounded,
        'Reportar un problema',
        'Cuéntanos qué no funciona',
        () => showSettingsSupportModal(
              context,
              isReport: true,
              frameBuilder: buildSettingsHelpModalFrame,
            ),
      ),
      (
        Icons.info_rounded,
        'Versión de la app',
        'VolleyScan v1.0.0 · Build 1',
        () => showAppVersionModal(context),
      ),
    ];

    return DashCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ayuda y soporte',
            style: TextStyle(
              color: DashColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          for (final it in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: DashColors.surface,
                borderRadius: BorderRadius.circular(AppRadii.md),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  onTap: it.$4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      border: Border.all(color: DashColors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: DashColors.blueGlow,
                            borderRadius: BorderRadius.circular(AppRadii.sm),
                          ),
                          child: Icon(
                            it.$1,
                            size: 18,
                            color: DashColors.blueLight,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                it.$2,
                                style: const TextStyle(
                                  color: DashColors.textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                it.$3,
                                style: const TextStyle(
                                  color: DashColors.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: DashColors.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
