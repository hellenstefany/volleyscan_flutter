import 'package:flutter/material.dart';

import '../../../services/pose_engine/pose_geometry.dart';
import '../../../theme/dash_colors.dart';

/// Dibuja las conexiones óseas y articulaciones clave sobre `CameraPreview`,
/// respetando el modo espejo (cámara frontal/trasera) y la relación de aspecto.
class PoseSkeletonPainter extends CustomPainter {
  final List<PosePoint> points;
  final Size imageSize;
  final bool isFrontCamera;

  const PoseSkeletonPainter({
    required this.points,
    required this.imageSize,
    required this.isFrontCamera,
  });

  Offset _toCanvas(PosePoint pt, Size canvasSize) {
    final imgW = imageSize.width <= 0 ? canvasSize.width : imageSize.width;
    final imgH = imageSize.height <= 0 ? canvasSize.height : imageSize.height;

    // Ajuste tipo BoxFit.cover para alinear con el preview de cámara.
    final scaleX = canvasSize.width / imgW;
    final scaleY = canvasSize.height / imgH;
    final scale = scaleX > scaleY ? scaleX : scaleY;

    final fittedW = imgW * scale;
    final fittedH = imgH * scale;
    final offsetX = (canvasSize.width - fittedW) / 2.0;
    final offsetY = (canvasSize.height - fittedH) / 2.0;

    final normX = isFrontCamera ? (1.0 - pt.x) : pt.x;
    final dx = offsetX + normX * fittedW;
    final dy = offsetY + pt.y * fittedH;
    return Offset(dx, dy);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < PoseGeometry.totalLandmarks) return;

    final bonePaint = Paint()
      ..color = DashColors.cyan.withValues(alpha: 0.88)
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final majorFill = Paint()
      ..color = DashColors.green
      ..style = PaintingStyle.fill;

    final minorFill = Paint()
      ..color = DashColors.blueLight
      ..style = PaintingStyle.fill;

    final jointRing = Paint()
      ..color = DashColors.textPrimary
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;

    // Conexiones óseas
    for (final edge in PoseGeometry.skeletonEdges) {
      final a = points[edge[0]];
      final b = points[edge[1]];
      if (a.v < PoseGeometry.minVisibility || b.v < PoseGeometry.minVisibility) {
        continue;
      }
      canvas.drawLine(_toCanvas(a, size), _toCanvas(b, size), bonePaint);
    }

    // Articulaciones clave
    for (final idx in PoseGeometry.activeJoints) {
      final pt = points[idx];
      if (pt.v < PoseGeometry.minVisibility) continue;
      final center = _toCanvas(pt, size);
      final isMinor = PoseGeometry.minorJoints.contains(idx);
      final radius = isMinor ? 3.5 : 5.5;
      canvas.drawCircle(center, radius, isMinor ? minorFill : majorFill);
      canvas.drawCircle(center, radius, jointRing);
    }
  }

  @override
  bool shouldRepaint(covariant PoseSkeletonPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.imageSize != imageSize ||
        oldDelegate.isFrontCamera != isFrontCamera;
  }
}
