import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/estadisticas_entrenador_data.dart';
import '../models/reporte_comparativa_data.dart';
import '../models/reporte_entrenador_data.dart';

/// Generadores de documentos PDF para Reportes, Comparativas y Estadísticas.
class ExportadorPdfBuilder {
  static Future<Uint8List> buildReportePdf(
    ReporteEntrenadorData rep,
    Map<String, bool> checks,
  ) async {
    final doc = pw.Document();
    final rest = rep.analisisRestringido;
    final k = rep.kpis;

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (_) => [
          _header(
            'VolleyScan — Reporte ${rep.tipo.toUpperCase()}',
            'Periodo: ${formatReporteFecha(rep.periodo.desde)} – ${formatReporteFecha(rep.periodo.hasta)}',
          ),
          if (rest)
            _banner(
              'El deportista no comparte su análisis de IA. Las métricas de rendimiento, errores y recomendaciones se omiten.',
            )
          else if (rep.excluidos > 0)
            _banner(
              '${rep.excluidos} deportista(s) no comparten su análisis de IA y fueron excluidos del rendimiento.',
            ),
          pw.SizedBox(height: 10),
          _sectionTitle('Indicadores clave'),
          pw.TableHelper.fromTextArray(
            headers: const ['Indicador', 'Valor'],
            data: [
              ['Deportistas', '${k.deportistas}'],
              if (checks['Rendimiento'] ?? true)
                [
                  'Puntuación media (IA)',
                  rest
                      ? 'No comparte su análisis'
                      : formatReportePct(k.puntuacionMedia),
                ],
              if (checks['Asistencia'] ?? true)
                ['Asistencia', formatReportePct(k.asistencia)],
              if (checks['Ejercicios'] ?? true)
                [
                  'Cumplimiento rutinas',
                  '${formatReportePct(k.cumplimiento)} (${k.ejerciciosHechos}/${k.ejerciciosTotales})',
                ],
            ],
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            cellPadding: const pw.EdgeInsets.all(6),
          ),
          if (rep.deportistas.isNotEmpty) ...[
            pw.SizedBox(height: 14),
            _sectionTitle('Deportistas'),
            pw.TableHelper.fromTextArray(
              headers: const ['Nombre', 'Sesiones', 'Media IA', 'Asistencia', 'Rutinas'],
              data: [
                for (final d in rep.deportistas)
                  [
                    d.nombreCompleto,
                    d.analisisRestringido ? 'No comparte' : '${d.sesiones ?? '—'}',
                    d.analisisRestringido
                        ? 'No comparte'
                        : formatReportePct(d.promedio),
                    formatReportePct(d.asistencia),
                    formatReportePct(d.cumplimiento),
                  ],
              ],
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              cellPadding: const pw.EdgeInsets.all(5),
            ),
          ],
          if ((checks['Errores'] ?? true) && !rest && rep.erroresFrecuentes.isNotEmpty) ...[
            pw.SizedBox(height: 14),
            _sectionTitle('Errores frecuentes'),
            for (final e in rep.erroresFrecuentes.take(8))
              pw.Bullet(
                text: '${limpiarErrorNombre(e.nombre)} (${e.ocurrencias} veces · ${e.severidad})',
              ),
          ],
          if ((checks['Recomendaciones'] ?? true) && !rest && rep.recomendaciones.isNotEmpty) ...[
            pw.SizedBox(height: 14),
            _sectionTitle('Recomendaciones'),
            for (final r in rep.recomendaciones.take(8))
              pw.Bullet(text: r.mensaje),
          ],
        ],
      ),
    );
    return doc.save();
  }

  static Future<Uint8List> buildComparativaPdf(ReporteCompararData cmp) async {
    final doc = pw.Document();
    final headers = [
      'Métrica',
      for (final it in cmp.items) it.titulo(cmp.tipo),
      if (cmp.items.length == 2) 'Diferencia',
    ];
    final rows = <List<String>>[
      for (final f in cmp.tabla)
        [
          f.titulo,
          for (final v in f.valores)
            v.restringido
                ? 'No comparte'
                : (v.valor == null ? '—' : '${v.valor}${f.unidad}'),
          if (cmp.items.length == 2)
            f.diferencia == null
                ? '—'
                : '${f.diferencia! > 0 ? '+' : ''}${f.diferencia}',
        ],
    ];

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (_) => [
          _header(
            'VolleyScan — Comparativa (${cmp.tipo})',
            'Periodo: ${formatReporteFecha(cmp.desde)} – ${formatReporteFecha(cmp.hasta)}',
          ),
          for (final adv in cmp.advertencias) _banner(adv),
          pw.SizedBox(height: 10),
          pw.TableHelper.fromTextArray(
            headers: headers,
            data: rows,
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            cellPadding: const pw.EdgeInsets.all(5),
          ),
        ],
      ),
    );
    return doc.save();
  }

  static Future<Uint8List> buildEstadisticasPdf(CoachStatsResponse stats) async {
    final doc = pw.Document();
    final k = stats.kpis;
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (_) => [
          _header(
            'VolleyScan — Estadísticas del Entrenador',
            '${stats.equipo?.nombre ?? 'Todos los deportistas'} · ${stats.periodo.desde} – ${stats.periodo.hasta}',
          ),
          _sectionTitle('Resumen de KPIs'),
          pw.TableHelper.fromTextArray(
            headers: const ['Indicador', 'Valor'],
            data: [
              ['Deportistas', '${k.deportistas}'],
              ['Análisis realizados', '${k.analisis}'],
              ['Puntuación media', k.puntuacionMedia != null ? '${k.puntuacionMedia}%' : '—'],
              ['Cumplimiento de rutinas', k.cumplimiento != null ? '${k.cumplimiento}%' : '—'],
            ],
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            cellPadding: const pw.EdgeInsets.all(6),
          ),
          if (stats.ranking.isNotEmpty) ...[
            pw.SizedBox(height: 14),
            _sectionTitle('Ranking de deportistas'),
            pw.TableHelper.fromTextArray(
              headers: const ['Deportista', 'Sesiones', 'Media', 'Rutinas'],
              data: [
                for (final r in stats.ranking)
                  [
                    r.nombreCompleto,
                    '${r.sesiones}',
                    r.promedio != null ? '${r.promedio}%' : '—',
                    r.cumplimiento != null ? '${r.cumplimiento}%' : '—',
                  ],
              ],
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              cellPadding: const pw.EdgeInsets.all(5),
            ),
          ],
        ],
      ),
    );
    return doc.save();
  }

  static pw.Widget _header(String title, String subtitle) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            subtitle,
            style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey700),
          ),
          pw.Divider(color: PdfColors.grey400),
        ],
      );

  static pw.Widget _sectionTitle(String t) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 6),
        child: pw.Text(
          t,
          style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
        ),
      );

  static pw.Widget _banner(String t) => pw.Container(
        margin: const pw.EdgeInsets.only(bottom: 8),
        padding: const pw.EdgeInsets.all(8),
        decoration: pw.BoxDecoration(
          color: PdfColors.amber50,
          border: pw.Border.all(color: PdfColors.amber300),
        ),
        child: pw.Text(t, style: const pw.TextStyle(fontSize: 10)),
      );
}
