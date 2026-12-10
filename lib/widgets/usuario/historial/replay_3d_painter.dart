import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../models/replay_3d_data.dart';
import '../../../theme/dash_colors.dart';

/// Conexiones anatómicas estándar de MediaPipe Pose (33 landmarks).
const List<(int, int)> kPose3dConnections = [
  (11, 12), // hombros
  (11, 23), (12, 24), (23, 24), // torso
  (11, 13), (13, 15), // brazo izquierdo
  (12, 14), (14, 16), // brazo derecho
  (23, 25), (25, 27), (27, 29), (27, 31), // pierna izquierda
  (24, 26), (26, 28), (28, 30), (28, 32), // pierna derecha
  (0, 11), (0, 12), // cabeza-hombros
];

/// Pintor de proyección 3D con rotación táctil (yaw / pitch) y piso de referencia.
class Replay3dPainter extends CustomPainter {
  final List<Replay3dPoint> landmarks;
  final double yaw;
  final double pitch;

  const Replay3dPainter({
    required this.landmarks,
    required this.yaw,
    required this.pitch,
  });

  Offset _project(
    double x,
    double y,
    double z,
    Size size,
    double scale,
  ) {
    final cy = math.cos(yaw);
    final sy = math.sin(yaw);
    final cp = math.cos(pitch);
    final sp = math.sin(pitch);

    // Rotación Y (yaw)
    final rx = x * cy - z * sy;
    final rz1 = x * sy + z * cy;
    // Rotación X (pitch)
    final ry = y * cp - rz1 * sp;
    final rz = y * sp + rz1 * cp;

    // Perspectiva suave
    final dist = 3.2;
    final factor = dist / (dist - rz.clamp(-1.8, 1.8));
    return Offset(
      size.width / 2 + rx * scale * factor,
      size.height / 2 + ry * scale * factor,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width, size.height) * 0.42;

    // Piso 3D de referencia
    final gridPaint = Paint()
      ..color = DashColors.border2.withValues(alpha: 0.45)
      ..strokeWidth = 1;
    for (var i = -2; i <= 2; i++) {
      final t = i * 0.35;
      canvas.drawLine(
        _project(-0.7, 0.72, t, size, scale),
        _project(0.7, 0.72, t, size, scale),
        gridPaint,
      );
      canvas.drawLine(
        _project(t, 0.72, -0.7, size, scale),
        _project(t, 0.72, 0.7, size, scale),
        gridPaint,
      );
    }

    if (landmarks.isEmpty) return;

    // Centrar landmarks en el origen
    double cx = 0, cy = 0, cz = 0;
    var count = 0;
    for (final p in landmarks) {
      if (p.visibility > 0.1) {
        cx += p.x;
        cy += p.y;
        cz += p.z;
        count++;
      }
    }
    if (count > 0) {
      cx /= count;
      cy /= count;
      cz /= count;
    }

    final projected = <int, Offset>{};
    for (var i = 0; i < landmarks.length; i++) {
      final p = landmarks[i];
      if (p.visibility <= 0.1) continue;
      projected[i] = _project(
        (p.x - cx) * 1.4,
        (p.y - cy) * 1.4,
        (p.z - cz) * 1.4,
        size,
        scale,
      );
    }

    final bonePaint = Paint()
      ..color = DashColors.cyan
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    for (final edge in kPose3dConnections) {
      final a = projected[edge.$1];
      final b = projected[edge.$2];
      if (a != null && b != null) {
        canvas.drawLine(a, b, bonePaint);
      }
    }

    final jointFill = Paint()..color = DashColors.blueLight;
    final jointRing = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;

    for (final entry in projected.entries) {
      final radius = entry.key == 0 ? 6.5 : 4.2;
      canvas.drawCircle(entry.value, radius, jointFill);
      canvas.drawCircle(entry.value, radius, jointRing);
    }
  }

  @override
  bool shouldRepaint(covariant Replay3dPainter oldDelegate) =>
      oldDelegate.landmarks != landmarks ||
      oldDelegate.yaw != yaw ||
      oldDelegate.pitch != pitch;
}
