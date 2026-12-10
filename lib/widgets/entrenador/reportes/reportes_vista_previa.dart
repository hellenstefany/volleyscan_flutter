import 'package:flutter/material.dart';

import '../../../models/reporte_entrenador_data.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/dash_colors.dart';
import 'reportes_sparkline_card.dart';
import 'reportes_tablas_listas.dart';

/// Paso 2 de Reportes: vista previa con KPIs, privacidad, sparkline, tablas y listas.
class ReportesVistaPrevia extends StatelessWidget {
  final ReporteEntrenadorData? reporte;
  final Map<String, bool> checks;
  final bool cargando;
  final String error;
  final VoidCallback onReintentar;
  final VoidCallback onVolver;
  final VoidCallback onExportar;

  const ReportesVistaPrevia({
    super.key,
    required this.reporte,
    required this.checks,
    required this.cargando,
    required this.error,
    required this.onReintentar,
    required this.onVolver,
    required this.onExportar,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildBody(),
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
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: (reporte != null && !cargando) ? AppGradients.coachPrimaryBtn : null,
                color: (reporte == null || cargando) ? DashColors.hover : null,
                borderRadius: BorderRadius.circular(10),
              ),
              child: ElevatedButton.icon(
                onPressed: (reporte != null && !cargando) ? onExportar : null,
                icon: const Icon(Icons.file_upload_outlined, size: 17),
                label: const Text('Exportar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  disabledBackgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: DashColors.textPrimary,
                  disabledForegroundColor: DashColors.text3,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBody() {
    if (cargando) {
      return _stateBox(
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2.2, color: DashColors.blueLight),
            ),
            SizedBox(width: 12),
            Text('Cargando reporte...', style: TextStyle(color: DashColors.textMuted)),
          ],
        ),
      );
    }
    if (error.isNotEmpty) {
      return _stateBox(
        Column(
          children: [
            Text(error, textAlign: TextAlign.center, style: const TextStyle(color: DashColors.deltaDown)),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onReintentar,
              icon: const Icon(Icons.refresh, size: 17),
              label: const Text('Reintentar'),
              style: OutlinedButton.styleFrom(
                foregroundColor: DashColors.text1,
                side: const BorderSide(color: DashColors.coachBorder),
              ),
            ),
          ],
        ),
      );
    }
    final rep = reporte;
    if (rep == null) {
      return _stateBox(
        const Text('No hay datos para mostrar.', style: TextStyle(color: DashColors.textMuted)),
      );
    }

    final k = rep.kpis;
    final tituloTipo =
        kReportesTipos.firstWhere((t) => t.id == rep.tipo, orElse: () => kReportesTipos.first).label;
    final subtitulo = rep.tipo == 'individual' && rep.deportista != null
        ? rep.deportista!.nombreCompleto
        : rep.equipo != null
            ? 'Equipo: ${rep.equipo!.nombre}'
            : 'Todos tus deportistas';

    final showRend = checks['Rendimiento'] ?? true;
    final showAsis = checks['Asistencia'] ?? true;
    final showEjer = checks['Ejercicios'] ?? true;

    final statCards = <Widget>[
      if (showRend) ...[
        ReporteKpiTile(
          value: rep.analisisRestringido ? 'No comparte su análisis' : formatReportePct(k.puntuacionMedia),
          label: 'Rendimiento promedio',
          color: DashColors.greenTeal,
          compactText: rep.analisisRestringido,
        ),
        ReporteKpiTile(
          value: k.analisis?.toString() ?? '—',
          label: 'Sesiones analizadas',
          color: DashColors.accent2,
        ),
      ],
      if (showAsis)
        ReporteKpiTile(
          value: formatReportePct(k.asistencia),
          label: 'Asistencia (${k.asistenciaPresentes} presentes · ${k.asistenciaAusencias} ausencias)',
          color: DashColors.blueLight,
        ),
      if (showEjer)
        ReporteKpiTile(
          value: formatReportePct(k.cumplimiento, total: k.ejerciciosTotales),
          label: 'Ejercicios (${k.ejerciciosHechos} / ${k.ejerciciosTotales})',
          color: DashColors.coachPurple,
        ),
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppGradients.coachCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DashColors.coachBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Reporte $tituloTipo', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: DashColors.text1)),
          const SizedBox(height: 3),
          Text(
            '$subtitulo · ${formatReporteFecha(rep.periodo.desde)} – ${formatReporteFecha(rep.periodo.hasta)}',
            style: const TextStyle(fontSize: 12.5, color: DashColors.textMuted),
          ),
          const SizedBox(height: 14),
          if (rep.analisisRestringido || rep.seccionesRestringidas.isNotEmpty)
            _avisoBanner(
              icon: Icons.lock_outline,
              warn: true,
              text: rep.seccionesRestringidas.isNotEmpty
                  ? 'No comparte su análisis de IA (secciones restringidas: ${rep.seccionesRestringidas.join(', ')}). Se muestran Asistencia y Ejercicios.'
                  : 'No comparte su análisis de IA (Rendimiento, Errores y Recomendaciones restringidos). Se muestran Asistencia y Ejercicios.',
            )
          else if (rep.excluidos > 0)
            _avisoBanner(
              icon: Icons.info_outline,
              warn: false,
              text:
                  '${rep.excluidos} ${rep.excluidos == 1 ? 'deportista no comparte' : 'deportistas no comparten'} su análisis de IA y sus métricas de rendimiento se omiten.',
            ),
          if (statCards.isNotEmpty)
            LayoutBuilder(
              builder: (_, c) {
                final cols = c.maxWidth >= 560 ? 2 : 1;
                final tileW = cols == 2 ? (c.maxWidth - 12) / 2 : c.maxWidth;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: statCards.map((w) => SizedBox(width: tileW, child: w)).toList(),
                );
              },
            ),
          if (showRend) ...[
            const SizedBox(height: 14),
            ReporteSparklineCard(evolucion: rep.evolucion, restringido: rep.analisisRestringido),
          ],
          if (showRend && !rep.analisisRestringido && rep.porTecnica.isNotEmpty) ...[
            const SizedBox(height: 16),
            _sectionTitle('DESGLOSE POR TÉCNICA'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: rep.porTecnica.map((t) => ReporteTecnicaChip(item: t)).toList(),
            ),
          ],
          if (rep.tipo == 'grupal') ...[
            const SizedBox(height: 16),
            _sectionTitle('COMPARATIVA POR DEPORTISTA'),
            const SizedBox(height: 8),
            ReporteGrupalTabla(deportistas: rep.deportistas, checks: checks),
          ],
          if (rep.tipo == 'fechas') ...[
            const SizedBox(height: 16),
            _sectionTitle('EVOLUCIÓN DIARIA (${rep.evolucion.length} DÍAS)'),
            const SizedBox(height: 8),
            ReporteFechasTabla(evolucion: rep.evolucion, checks: checks),
          ],
          ReporteErroresRecsSeccion(reporte: rep, checks: checks),
        ],
      ),
    );
  }

  Widget _stateBox(Widget child) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
        decoration: BoxDecoration(
          gradient: AppGradients.coachCardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: DashColors.coachBorder),
        ),
        child: child,
      );

  Widget _sectionTitle(String text) => Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
          color: DashColors.textMuted,
        ),
      );

  Widget _avisoBanner({required IconData icon, required bool warn, required String text}) {
    final c = warn ? DashColors.amber : DashColors.blueLight;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: c),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12.5, color: DashColors.text1, height: 1.35))),
        ],
      ),
    );
  }
}
