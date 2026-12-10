import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../models/reporte_entrenador_data.dart';
import '../../../theme/dash_colors.dart';

/// Gráfica sparkline de evolución del rendimiento en el periodo.
class ReporteSparklineCard extends StatelessWidget {
  final List<ReporteEvolucionPoint> evolucion;
  final bool restringido;

  const ReporteSparklineCard({
    super.key,
    required this.evolucion,
    required this.restringido,
  });

  @override
  Widget build(BuildContext context) {
    final puntos = evolucion.where((p) => p.promedio != null).toList();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: DashColors.cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: DashColors.coachBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'EVOLUCIÓN DEL RENDIMIENTO',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: DashColors.textMuted,
            ),
          ),
          const SizedBox(height: 10),
          if (restringido)
            const Text(
              'No comparte su análisis.',
              style: TextStyle(fontSize: 12.5, color: DashColors.textMuted),
            )
          else if (puntos.isEmpty)
            const Text(
              'Sin datos de rendimiento en este rango.',
              style: TextStyle(fontSize: 12.5, color: DashColors.textMuted),
            )
          else if (puntos.length == 1)
            Text(
              '1 punto registrado (${formatReporteFecha(puntos.first.desde)}): ${puntos.first.promedio}%',
              style: const TextStyle(fontSize: 12.5, color: DashColors.text1),
            )
          else
            SizedBox(
              height: 78,
              width: double.infinity,
              child: CustomPaint(painter: _SparklinePainter(puntos)),
            ),
        ],
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<ReporteEvolucionPoint> puntos;
  const _SparklinePainter(this.puntos);

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 6.0;
    final vals = puntos.map((p) => p.promedio!.toDouble()).toList();
    final minVal = vals.reduce(math.min);
    final maxVal = vals.reduce(math.max);
    final span = (maxVal - minVal) == 0 ? 1.0 : (maxVal - minVal);

    double xp(int i) => pad + (i * (size.width - pad * 2)) / (puntos.length - 1);
    double yp(double v) =>
        size.height - pad - ((v - minVal) / span) * (size.height - pad * 2);

    final line = Path();
    final area = Path();
    for (var i = 0; i < puntos.length; i++) {
      final x = xp(i);
      final y = yp(vals[i]);
      if (i == 0) {
        line.moveTo(x, y);
        area.moveTo(x, size.height);
        area.lineTo(x, y);
      } else {
        line.lineTo(x, y);
        area.lineTo(x, y);
      }
    }
    area.lineTo(xp(puntos.length - 1), size.height);
    area.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          DashColors.blueLight.withValues(alpha: 0.35),
          DashColors.blueLight.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(area, fillPaint);

    final strokePaint = Paint()
      ..color = DashColors.blueLight
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(line, strokePaint);

    if (puntos.length <= 45) {
      final dotPaint = Paint()..color = DashColors.accent2;
      for (var i = 0; i < puntos.length; i++) {
        canvas.drawCircle(Offset(xp(i), yp(vals[i])), 2.8, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) =>
      oldDelegate.puntos != puntos;
}

/// Tarjeta KPI individual dentro de la vista previa.
class ReporteKpiTile extends StatelessWidget {
  final String value, label;
  final Color color;
  final bool compactText;

  const ReporteKpiTile({
    super.key,
    required this.value,
    required this.label,
    required this.color,
    this.compactText = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: DashColors.cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: DashColors.coachBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: compactText ? 15 : 22,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 11.5, color: DashColors.textMuted)),
        ],
      ),
    );
  }
}

/// Chip de desglose por técnica en la vista previa.
class ReporteTecnicaChip extends StatelessWidget {
  final ReporteTecnicaItem item;
  const ReporteTecnicaChip({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: DashColors.cardDark,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: DashColors.coachBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(item.label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: DashColors.text1)),
          const SizedBox(height: 2),
          Text(
            '${formatReportePct(item.promedio)} · ${item.sesiones ?? 0} ses.',
            style: const TextStyle(fontSize: 11.5, color: DashColors.textMuted),
          ),
        ],
      ),
    );
  }
}
