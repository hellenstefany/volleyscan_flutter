import 'dart:convert';

import '../models/estadisticas_entrenador_data.dart';
import '../models/reporte_comparativa_data.dart';
import '../models/reporte_entrenador_data.dart';
import 'exportador_archivos.dart';
import 'exportador_pdf_builder.dart';

/// Exportador real de Reportes, Comparativas y Estadísticas en PDF, CSV y JSON.
class ExportadorReportes {
  /// Exporta un reporte del entrenador en `'pdf'`, `'csv'` o `'json'`.
  static Future<void> exportarReporte({
    required ReporteEntrenadorData reporte,
    required Map<String, bool> checks,
    required String formato,
  }) async {
    final base = 'volleyscan_reporte_${reporte.tipo}_${reporte.periodo.desde}';
    if (formato == 'pdf') {
      final bytes = await ExportadorPdfBuilder.buildReportePdf(reporte, checks);
      await ExportadorArchivos.compartirPdf(bytes, '$base.pdf');
      return;
    }

    if (formato == 'json') {
      final rest = reporte.analisisRestringido;
      final payload = {
        'tipo': reporte.tipo,
        'periodo': {
          'desde': reporte.periodo.desde,
          'hasta': reporte.periodo.hasta,
        },
        'analisis_restringido': rest,
        'secciones_restringidas': reporte.seccionesRestringidas,
        'excluidos': reporte.excluidos,
        'kpis': {
          'deportistas': reporte.kpis.deportistas,
          if (checks['Rendimiento'] ?? true)
            'puntuacion_media': rest ? null : reporte.kpis.puntuacionMedia,
          if (checks['Asistencia'] ?? true)
            'asistencia': reporte.kpis.asistencia,
          if (checks['Ejercicios'] ?? true)
            'cumplimiento': reporte.kpis.cumplimiento,
        },
        'deportistas': [
          for (final d in reporte.deportistas)
            {
              'nombre': d.nombreCompleto,
              'analisis_restringido': d.analisisRestringido,
              'sesiones': d.analisisRestringido ? null : d.sesiones,
              'puntuacion_media':
                  d.analisisRestringido ? null : d.promedio,
              'asistencia': d.asistencia,
              'cumplimiento': d.cumplimiento,
            },
        ],
      };
      const encoder = JsonEncoder.withIndent('  ');
      await ExportadorArchivos.compartirTexto(
        contenido: encoder.convert(payload),
        filename: '$base.json',
        mimeType: 'application/json',
      );
      return;
    }

    // CSV
    final lines = <String>[
      ExportadorArchivos.csvRow([
        'Reporte',
        reporte.tipo,
        'Desde',
        reporte.periodo.desde,
        'Hasta',
        reporte.periodo.hasta,
      ]),
      if (reporte.analisisRestringido)
        ExportadorArchivos.csvRow(['Aviso', 'No comparte su análisis de IA']),
      '',
      ExportadorArchivos.csvRow([
        'Deportista',
        'Sesiones IA',
        'Puntuación media',
        'Asistencia %',
        'Rutinas %',
      ]),
      for (final d in reporte.deportistas)
        ExportadorArchivos.csvRow([
          d.nombreCompleto,
          d.analisisRestringido ? 'No comparte' : (d.sesiones ?? ''),
          d.analisisRestringido ? 'No comparte' : (d.promedio ?? ''),
          d.asistencia ?? '',
          d.cumplimiento ?? '',
        ]),
    ];
    await ExportadorArchivos.compartirTexto(
      contenido: lines.join('\r\n'),
      filename: '$base.csv',
      mimeType: 'text/csv',
      conBom: true,
    );
  }

  /// Exporta una comparativa (`/api/ia/reportes/comparar`) en `'pdf'` o `'csv'`.
  static Future<void> exportarComparativa({
    required ReporteCompararData data,
    required String formato,
  }) async {
    final base = 'volleyscan_comparativa_${data.tipo}_${data.desde}';
    if (formato == 'pdf') {
      final bytes = await ExportadorPdfBuilder.buildComparativaPdf(data);
      await ExportadorArchivos.compartirPdf(bytes, '$base.pdf');
      return;
    }
    final lines = <String>[
      ExportadorArchivos.csvRow([
        'Métrica',
        for (final it in data.items) it.titulo(data.tipo),
        if (data.items.length == 2) 'Diferencia',
      ]),
      for (final f in data.tabla)
        ExportadorArchivos.csvRow([
          f.titulo,
          for (final v in f.valores)
            v.restringido ? 'No comparte' : (v.valor ?? ''),
          if (data.items.length == 2) (f.diferencia ?? ''),
        ]),
    ];
    await ExportadorArchivos.compartirTexto(
      contenido: lines.join('\r\n'),
      filename: '$base.csv',
      mimeType: 'text/csv',
      conBom: true,
    );
  }

  /// Exporta las estadísticas del entrenador en `'pdf'` o `'csv'`.
  static Future<void> exportarEstadisticas({
    required CoachStatsResponse stats,
    required String formato,
  }) async {
    final base = 'volleyscan_estadisticas_${stats.periodo.desde}';
    if (formato == 'pdf') {
      final bytes = await ExportadorPdfBuilder.buildEstadisticasPdf(stats);
      await ExportadorArchivos.compartirPdf(bytes, '$base.pdf');
      return;
    }
    final lines = <String>[
      ExportadorArchivos.csvRow([
        'Periodo',
        '${stats.periodo.desde} - ${stats.periodo.hasta}',
        'Equipo',
        stats.equipo?.nombre ?? 'Todos',
      ]),
      '',
      ExportadorArchivos.csvRow(['Deportista', 'Sesiones', 'Media IA', 'Rutinas %']),
      for (final r in stats.ranking)
        ExportadorArchivos.csvRow([
          r.nombreCompleto,
          r.sesiones,
          r.promedio ?? '',
          r.cumplimiento ?? '',
        ]),
    ];
    await ExportadorArchivos.compartirTexto(
      contenido: lines.join('\r\n'),
      filename: '$base.csv',
      mimeType: 'text/csv',
      conBom: true,
    );
  }
}
