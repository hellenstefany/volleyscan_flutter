import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../models/usuario_progreso_data.dart';
import '../../../theme/dash_colors.dart';
import '../shared/dash_card.dart';

class ProgresoSaltoChartCard extends StatelessWidget {
  final List<SaltoEvolucionPoint> serieRaw;

  const ProgresoSaltoChartCard({super.key, required this.serieRaw});

  @override
  Widget build(BuildContext context) {
    final serie = serieRaw.length == 1
        ? [
            serieRaw.first,
            SaltoEvolucionPoint(
              etiqueta: 'Actual',
              fechaIso: serieRaw.first.fechaIso,
              saltoMaximoCm: serieRaw.first.saltoMaximoCm,
              saltoPromedioCm: serieRaw.first.saltoPromedioCm,
            ),
          ]
        : serieRaw;

    return DashCard(
      padding: const EdgeInsets.all(18),
      backgroundColor: DashColors.card2,
      borderColor: DashColors.border2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 6,
            children: [
              const Text(
                'Evolución de Salto Vertical (cm)',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: DashColors.textPrimary,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: DashColors.cyan,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: DashColors.cyan.withValues(alpha: 0.7),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'Altura de Salto',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: DashColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (serie.isEmpty)
            const SizedBox(
              height: 190,
              child: Center(
                child: Text(
                  'Sin registros de salto en este periodo.',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12.5,
                    color: DashColors.textMuted,
                  ),
                ),
              ),
            )
          else
            SizedBox(
              height: 210,
              width: double.infinity,
              child: CustomPaint(painter: _SaltoChartPainter(serie)),
            ),
        ],
      ),
    );
  }
}

class _SaltoChartPainter extends CustomPainter {
  final List<SaltoEvolucionPoint> serie;

  _SaltoChartPainter(this.serie);

  String _formatDateLabel(SaltoEvolucionPoint item, int idx) {
    final iso = item.fechaIso;
    if (iso.length >= 10 && iso.contains('-')) {
      return '${iso.substring(8, 10)}/${iso.substring(5, 7)}';
    }
    final match = RegExp(r'(\d{2})-(\d{2})').firstMatch(item.etiqueta);
    if (match != null) return '${match.group(2)}/${match.group(1)}';
    return item.etiqueta.isNotEmpty ? item.etiqueta : 'S${idx + 1}';
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (serie.length < 2) return;

    const padL = 34.0;
    const padR = 12.0;
    const padT = 12.0;
    const padB = 26.0;
    final chartW = size.width - padL - padR;
    final chartH = size.height - padT - padB;
    if (chartW <= 0 || chartH <= 0) return;

    final rawMax = serie.map((e) => e.saltoMaximoCm).reduce(math.max);
    final maxY = math.max(10.0, (rawMax * 1.15).ceilToDouble());

    final gridPaint = Paint()
      ..color = DashColors.textMuted.withValues(alpha: 0.14)
      ..strokeWidth = 1;

    const ticks = 4;
    for (var i = 0; i <= ticks; i++) {
      final ratio = i / ticks;
      final y = padT + chartH - (ratio * chartH);
      canvas.drawLine(Offset(padL, y), Offset(padL + chartW, y), gridPaint);
      final val = (maxY * ratio).round();
      final tp = TextPainter(
        text: TextSpan(
          text: '$val',
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 10.5,
            color: DashColors.textMuted,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(padL - tp.width - 6, y - tp.height / 2));
    }

    final pts = <Offset>[];
    for (var i = 0; i < serie.length; i++) {
      final x = padL + (chartW * i / (serie.length - 1));
      final y = padT + chartH - ((serie[i].saltoMaximoCm / maxY) * chartH);
      pts.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 0; i < pts.length - 1; i++) {
      final p0 = pts[i];
      final p1 = pts[i + 1];
      final cx = (p0.dx + p1.dx) / 2;
      linePath.cubicTo(cx, p0.dy, cx, p1.dy, p1.dx, p1.dy);
    }

    final areaPath = Path.from(linePath)
      ..lineTo(pts.last.dx, padT + chartH)
      ..lineTo(pts.first.dx, padT + chartH)
      ..close();

    final areaPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          DashColors.cyan.withValues(alpha: 0.36),
          DashColors.cyan.withValues(alpha: 0.08),
          DashColors.cyan.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.7, 1.0],
      ).createShader(Rect.fromLTWH(padL, padT, chartW, chartH));
    canvas.drawPath(areaPath, areaPaint);

    canvas.drawPath(
      linePath,
      Paint()
        ..color = DashColors.cyan
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );

    final borderPaint = Paint()
      ..color = DashColors.bg
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final fillPaint = Paint()..color = DashColors.sky;

    for (final p in pts) {
      canvas.drawCircle(p, 4.5, fillPaint);
      canvas.drawCircle(p, 4.5, borderPaint);
    }

    final labelStep = serie.length > 6 ? (serie.length / 5).ceil() : 1;
    for (var i = 0; i < serie.length; i++) {
      if (i != 0 && i != serie.length - 1 && i % labelStep != 0) continue;
      final label = _formatDateLabel(serie[i], i);
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 10.5,
            color: DashColors.textMuted,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final dx = (pts[i].dx - tp.width / 2)
          .clamp(padL, size.width - padR - tp.width);
      tp.paint(canvas, Offset(dx, padT + chartH + 8));
    }
  }

  @override
  bool shouldRepaint(covariant _SaltoChartPainter old) => old.serie != serie;
}
