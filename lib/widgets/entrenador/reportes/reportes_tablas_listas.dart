import 'package:flutter/material.dart';

import '../../../models/reporte_entrenador_data.dart';
import '../../../theme/dash_colors.dart';

/// Tabla comparativa por deportista (cuando `tipo == 'grupal'`).
class ReporteGrupalTabla extends StatelessWidget {
  final List<ReporteDeportistaItem> deportistas;
  final Map<String, bool> checks;

  const ReporteGrupalTabla({
    super.key,
    required this.deportistas,
    required this.checks,
  });

  @override
  Widget build(BuildContext context) {
    if (deportistas.isEmpty) {
      return const Text(
        'No hay deportistas en este filtro.',
        style: TextStyle(fontSize: 12.5, color: DashColors.textMuted),
      );
    }
    final showRend = checks['Rendimiento'] ?? true;
    final showAsis = checks['Asistencia'] ?? true;
    final showEjer = checks['Ejercicios'] ?? true;

    return _TableShell(
      child: DataTable(
        headingRowHeight: 38,
        dataRowMinHeight: 40,
        dataRowMaxHeight: 46,
        columnSpacing: 18,
        headingTextStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: DashColors.textMuted,
        ),
        dataTextStyle: const TextStyle(fontSize: 12.5, color: DashColors.text1),
        columns: [
          const DataColumn(label: Text('DEPORTISTA')),
          const DataColumn(label: Text('ESTADO')),
          if (showRend) const DataColumn(label: Text('SESIONES')),
          if (showRend) const DataColumn(label: Text('PROMEDIO')),
          if (showAsis) const DataColumn(label: Text('ASISTENCIA')),
          if (showEjer) const DataColumn(label: Text('EJERCICIOS')),
        ],
        rows: deportistas.map((d) {
          final rest = d.analisisRestringido;
          return DataRow(
            cells: [
              DataCell(Text(d.nombreCompleto)),
              DataCell(Text(formatReporteEstado(d.estado, restringido: rest))),
              if (showRend)
                DataCell(Text(rest ? 'No comparte' : (d.sesiones?.toString() ?? '—'))),
              if (showRend)
                DataCell(Text(rest ? '—' : formatReportePct(d.promedio))),
              if (showAsis) DataCell(Text(formatReportePct(d.asistencia))),
              if (showEjer)
                DataCell(
                  Text(formatReportePct(d.cumplimiento, total: d.ejerciciosTotales)),
                ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

/// Tabla de evolución diaria (cuando `tipo == 'fechas'`).
class ReporteFechasTabla extends StatelessWidget {
  final List<ReporteEvolucionPoint> evolucion;
  final Map<String, bool> checks;

  const ReporteFechasTabla({
    super.key,
    required this.evolucion,
    required this.checks,
  });

  @override
  Widget build(BuildContext context) {
    final showRend = checks['Rendimiento'] ?? true;
    final showAsis = checks['Asistencia'] ?? true;
    final showEjer = checks['Ejercicios'] ?? true;

    return _TableShell(
      maxHeight: 320,
      child: DataTable(
        headingRowHeight: 38,
        dataRowMinHeight: 38,
        dataRowMaxHeight: 44,
        columnSpacing: 18,
        headingTextStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: DashColors.textMuted,
        ),
        dataTextStyle: const TextStyle(fontSize: 12.5, color: DashColors.text1),
        columns: [
          const DataColumn(label: Text('DÍA')),
          if (showRend) const DataColumn(label: Text('SESIONES')),
          if (showRend) const DataColumn(label: Text('PROMEDIO')),
          if (showAsis) const DataColumn(label: Text('ASISTENCIA')),
          if (showEjer) const DataColumn(label: Text('EJERCICIOS')),
        ],
        rows: evolucion.map((p) {
          return DataRow(
            cells: [
              DataCell(Text(formatReporteFecha(p.desde))),
              if (showRend) DataCell(Text(p.sesiones?.toString() ?? '—')),
              if (showRend) DataCell(Text(formatReportePct(p.promedio))),
              if (showAsis) DataCell(Text(formatReportePct(p.asistencia))),
              if (showEjer)
                DataCell(
                  Text(formatReportePct(p.cumplimiento, total: p.ejerciciosTotales)),
                ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _TableShell extends StatelessWidget {
  final Widget child;
  final double? maxHeight;
  const _TableShell({required this.child, this.maxHeight});

  @override
  Widget build(BuildContext context) {
    final horizontal = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: child,
    );
    return Container(
      decoration: BoxDecoration(
        color: DashColors.cardDark,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: DashColors.coachBorder),
      ),
      child: maxHeight != null
          ? ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight!),
              child: SingleChildScrollView(child: horizontal),
            )
          : horizontal,
    );
  }
}

/// Lista de errores frecuentes y recomendaciones IA.
class ReporteErroresRecsSeccion extends StatelessWidget {
  final ReporteEntrenadorData reporte;
  final Map<String, bool> checks;

  const ReporteErroresRecsSeccion({
    super.key,
    required this.reporte,
    required this.checks,
  });

  @override
  Widget build(BuildContext context) {
    final showErr = checks['Errores'] ?? true;
    final showRec = checks['Recomendaciones'] ?? true;
    final rest = reporte.analisisRestringido;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showErr) ...[
          const SizedBox(height: 16),
          _label('ERRORES FRECUENTES'),
          const SizedBox(height: 8),
          if (rest)
            const Text('No comparte su análisis.', style: TextStyle(fontSize: 12.5, color: DashColors.textMuted))
          else if (reporte.erroresFrecuentes.isEmpty)
            const Text('Sin errores registrados en el periodo.', style: TextStyle(fontSize: 12.5, color: DashColors.textMuted))
          else
            for (final e in reporte.erroresFrecuentes)
              _itemRow(
                leading: Text(limpiarErrorNombre(e.nombre), style: const TextStyle(fontSize: 12.5, color: DashColors.text1)),
                trailing: Text(
                  '${kReportesSeveridad[e.severidad] ?? e.severidad} · ${e.sesiones} ses.',
                  style: const TextStyle(fontSize: 12, color: DashColors.textMuted),
                ),
              ),
        ],
        if (showRec) ...[
          const SizedBox(height: 16),
          _label('RECOMENDACIONES IA'),
          const SizedBox(height: 8),
          if (rest)
            const Text('No comparte su análisis.', style: TextStyle(fontSize: 12.5, color: DashColors.textMuted))
          else if (reporte.recomendaciones.isEmpty)
            const Text('Sin recomendaciones generadas en el periodo.', style: TextStyle(fontSize: 12.5, color: DashColors.textMuted))
          else
            for (final r in reporte.recomendaciones)
              _itemRow(
                leading: Row(
                  children: [
                    const Icon(Icons.check_circle, size: 15, color: DashColors.greenTeal),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(r.mensaje, style: const TextStyle(fontSize: 12.5, color: DashColors.text1)),
                    ),
                  ],
                ),
              ),
        ],
      ],
    );
  }

  Widget _label(String text) => Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
          color: DashColors.textMuted,
        ),
      );

  Widget _itemRow({required Widget leading, Widget? trailing}) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: DashColors.hover,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Expanded(child: leading),
            if (trailing != null) ...[const SizedBox(width: 10), trailing],
          ],
        ),
      );
}
