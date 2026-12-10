import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../models/historial_sesion_data.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/dash_colors.dart';
import '../shared/dash_card.dart';

String formatTecnicaNombre(String raw) {
  final t = raw.trim().toLowerCase();
  if (t.contains('saque')) return 'Saque';
  if (t.contains('voleo') || t.contains('coloc') || t.contains('pase')) {
    return 'Voleo';
  }
  if (t.contains('recep') || t.contains('defen')) return 'Recepción';
  if (t.contains('bloq')) return 'Bloqueo';
  return 'Remate';
}

String formatHistorialFecha(String iso) {
  final dt = DateTime.tryParse(iso);
  if (dt == null) return iso.isNotEmpty ? iso : 'Sesión reciente';
  final local = dt.toLocal();
  const meses = [
    'ene', 'feb', 'mar', 'abr', 'may', 'jun',
    'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
  ];
  final dd = local.day.toString().padLeft(2, '0');
  final mes = meses[local.month - 1];
  final hh = local.hour.toString().padLeft(2, '0');
  final mm = local.minute.toString().padLeft(2, '0');
  return '$dd $mes ${local.year} · $hh:$mm';
}

String formatHistorialDuracion(int segRaw) {
  final seg = math.max(0, segRaw);
  final m = (seg ~/ 60).toString().padLeft(2, '0');
  final s = (seg % 60).toString().padLeft(2, '0');
  return '$m:$s min';
}

Color scoreRingColor(int score) {
  if (score >= 80) return DashColors.greenTeal;
  if (score >= 60) return DashColors.amber;
  return DashColors.deltaDown;
}

class HistorialScoreRing extends StatelessWidget {
  final int score;
  final double size;

  const HistorialScoreRing({
    super.key,
    required this.score,
    this.size = 56,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = score.clamp(0, 100);
    final color = scoreRingColor(clamped);

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(progress: clamped / 100, color: color),
        child: Center(
          child: Text(
            '$clamped',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: size >= 64 ? 17 : 13.5,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;

  _RingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 4;
    final bgPaint = Paint()
      ..color = DashColors.surface
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5;
    final fgPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress || old.color != color;
}

class HistorialSesionCard extends StatelessWidget {
  final HistorialSesionResumen sesion;
  final bool confirmingDelete;
  final bool deleting;
  final VoidCallback onTap;
  final VoidCallback onRequestDelete;
  final VoidCallback onCancelDelete;
  final VoidCallback onConfirmDelete;

  const HistorialSesionCard({
    super.key,
    required this.sesion,
    required this.confirmingDelete,
    required this.deleting,
    required this.onTap,
    required this.onRequestDelete,
    required this.onCancelDelete,
    required this.onConfirmDelete,
  });

  @override
  Widget build(BuildContext context) {
    final repsCount = sesion.totalRepeticiones > 0
        ? sesion.totalRepeticiones
        : sesion.repeticionesValidas;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: DashCard(
          padding: const EdgeInsets.all(15),
          backgroundColor: DashColors.card2,
          borderColor: DashColors.border2,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            formatTecnicaNombre(sesion.tecnica),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: DashColors.textPrimary,
                            ),
                          ),
                        ),
                        if (sesion.revisadoPorEntrenador) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: DashColors.green.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'Revisado',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: DashColors.successBadgeText,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatHistorialFecha(sesion.creadoEn),
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: DashColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.schedule_rounded,
                              size: 13,
                              color: DashColors.textMuted,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              formatHistorialDuracion(sesion.duracionSeg),
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 11.5,
                                color: DashColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: DashColors.surface,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: DashColors.border),
                          ),
                          child: Text(
                            '$repsCount ${repsCount == 1 ? 'gesto' : 'gestos'}',
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: DashColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                children: [
                  HistorialScoreRing(score: sesion.puntuacion),
                  const SizedBox(height: 6),
                  if (!confirmingDelete)
                    IconButton(
                      onPressed: deleting ? null : onRequestDelete,
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      color: DashColors.textMuted,
                      tooltip: 'Eliminar sesión',
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                      padding: EdgeInsets.zero,
                    )
                  else
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ElevatedButton(
                          onPressed: deleting ? null : onConfirmDelete,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: DashColors.red,
                            foregroundColor: DashColors.textPrimary,
                            elevation: 0,
                            minimumSize: const Size(0, 26),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            textStyle: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          child: deleting
                              ? const SizedBox(
                                  width: 12,
                                  height: 12,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: DashColors.textPrimary,
                                  ),
                                )
                              : const Text('Borrar'),
                        ),
                        const SizedBox(width: 4),
                        TextButton(
                          onPressed: deleting ? null : onCancelDelete,
                          style: TextButton.styleFrom(
                            foregroundColor: DashColors.textSecondary,
                            minimumSize: const Size(0, 26),
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            textStyle: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11,
                            ),
                          ),
                          child: const Text('No'),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
