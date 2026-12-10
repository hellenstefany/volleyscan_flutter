import 'package:flutter/material.dart';

import '../../../models/reporte_entrenador_data.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/dash_colors.dart';

/// Paso 3 de Reportes: selección de formato de exportación (muestra toast "Próximamente").
class ReportesExportarPaso extends StatelessWidget {
  final String tipo;
  final String desde;
  final String hasta;
  final String formato;
  final bool puedeExportar;
  final ValueChanged<String> onSelectFormato;
  final VoidCallback onVolver;
  final VoidCallback onExportar;

  const ReportesExportarPaso({
    super.key,
    required this.tipo,
    required this.desde,
    required this.hasta,
    required this.formato,
    required this.puedeExportar,
    required this.onSelectFormato,
    required this.onVolver,
    required this.onExportar,
  });

  static const _opciones = [
    (fmt: 'pdf', icon: Icons.picture_as_pdf_outlined, color: DashColors.deltaDown, label: 'PDF', sub: 'Imprimir / Guardar PDF (A4)'),
    (fmt: 'csv', icon: Icons.table_chart_outlined, color: DashColors.greenTeal, label: 'CSV', sub: 'Excel (UTF-8, ;)'),
    (fmt: 'json', icon: Icons.data_object, color: DashColors.accent2, label: 'JSON', sub: 'Datos limpios'),
  ];

  @override
  Widget build(BuildContext context) {
    final tipoLabel =
        kReportesTipos.firstWhere((t) => t.id == tipo, orElse: () => kReportesTipos.first).label;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: AppGradients.coachCardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: DashColors.coachBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Selecciona el formato de exportación',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: DashColors.text1),
              ),
              const SizedBox(height: 4),
              Text(
                '$tipoLabel · ${formatReporteFecha(desde)} – ${formatReporteFecha(hasta)}',
                style: const TextStyle(fontSize: 12.5, color: DashColors.textMuted),
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (_, c) {
                  final cols = c.maxWidth >= 560 ? 3 : 1;
                  final w = cols == 3 ? (c.maxWidth - 24) / 3 : c.maxWidth;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: _opciones.map((o) {
                      final selected = formato == o.fmt;
                      return SizedBox(
                        width: w,
                        child: InkWell(
                          onTap: () => onSelectFormato(o.fmt),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
                            decoration: BoxDecoration(
                              color: selected
                                  ? DashColors.coachPurple.withValues(alpha: 0.12)
                                  : DashColors.cardDark,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: selected ? DashColors.coachPurple : DashColors.coachBorder,
                                width: selected ? 1.8 : 1.0,
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(o.icon, size: 26, color: o.color),
                                const SizedBox(height: 8),
                                Text(o.label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: DashColors.text1)),
                                const SizedBox(height: 3),
                                Text(o.sub, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: DashColors.textMuted)),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            OutlinedButton.icon(
              onPressed: onVolver,
              icon: const Icon(Icons.arrow_back, size: 17),
              label: const Text('Volver'),
              style: OutlinedButton.styleFrom(
                foregroundColor: DashColors.textMuted,
                side: const BorderSide(color: DashColors.coachBorder),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton.icon(
              onPressed: puedeExportar ? onExportar : null,
              icon: const Icon(Icons.download, size: 17),
              label: const Text('Exportar ahora'),
              style: ElevatedButton.styleFrom(
                backgroundColor: DashColors.greenStrong,
                foregroundColor: DashColors.textPrimary,
                disabledBackgroundColor: DashColors.hover,
                disabledForegroundColor: DashColors.text3,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
