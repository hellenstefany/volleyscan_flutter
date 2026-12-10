import 'package:flutter/material.dart';

import '../../../theme/dash_colors.dart';

/// Cabecera con selector de pestañas **Reportes** | **Comparar** y contenedor
/// de mensajes para `ReportesScreen`.
class ReportesHeaderTabs extends StatelessWidget {
  final String vista;
  final ValueChanged<String> onSelectVista;

  const ReportesHeaderTabs({
    super.key,
    required this.vista,
    required this.onSelectVista,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          'REPORTES',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: DashColors.text1,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ChoiceChip(
              label: const Text('Reportes'),
              selected: vista == 'reportes',
              onSelected: (_) => onSelectVista('reportes'),
              selectedColor: DashColors.blue.withValues(alpha: 0.3),
              backgroundColor: DashColors.cardDark,
              labelStyle: TextStyle(
                color: vista == 'reportes'
                    ? DashColors.accent2
                    : DashColors.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 10),
            ChoiceChip(
              label: const Text('Comparar'),
              selected: vista == 'comparar',
              onSelected: (_) => onSelectVista('comparar'),
              selectedColor: DashColors.blue.withValues(alpha: 0.3),
              backgroundColor: DashColors.cardDark,
              labelStyle: TextStyle(
                color: vista == 'comparar'
                    ? DashColors.accent2
                    : DashColors.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class ReportesPanelMensaje extends StatelessWidget {
  final Widget child;
  const ReportesPanelMensaje({super.key, required this.child});

  const ReportesPanelMensaje.cargando({super.key})
      : child = const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: DashColors.blueLight,
              ),
            ),
            SizedBox(width: 12),
            Text(
              'Cargando deportistas...',
              style: TextStyle(color: DashColors.textMuted),
            ),
          ],
        );

  const ReportesPanelMensaje.sinDeportistas({super.key})
      : child = const Text(
          'No tienes deportistas vinculados aún. Cuando aceptes solicitudes, podrás generar sus reportes aquí.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13.5,
            color: DashColors.textMuted,
            height: 1.45,
          ),
        );

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
        decoration: BoxDecoration(
          color: DashColors.cardDark,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: DashColors.coachBorder),
        ),
        child: child,
      );
}
