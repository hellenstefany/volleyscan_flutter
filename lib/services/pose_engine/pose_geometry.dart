import 'dart:math' as math;
import 'dart:ui';

import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

/// Índices MediaPipe / ML Kit de los 33 puntos corporales.
class LmIndex {
  static const int nose = 0;
  static const int lShoulder = 11;
  static const int rShoulder = 12;
  static const int lElbow = 13;
  static const int rElbow = 14;
  static const int lWrist = 15;
  static const int rWrist = 16;
  static const int lIndex = 19;
  static const int rIndex = 20;
  static const int lHip = 23;
  static const int rHip = 24;
  static const int lKnee = 25;
  static const int rKnee = 26;
  static const int lAnkle = 27;
  static const int rAnkle = 28;
  static const int lHeel = 29;
  static const int rHeel = 30;
  static const int lFoot = 31;
  static const int rFoot = 32;
}

/// Punto normalizado (0..1 en X/Y, Z relativo al ancho y visibilidad 0..1).
class PosePoint {
  final double x;
  final double y;
  final double z;
  final double v;

  const PosePoint({
    required this.x,
    required this.y,
    this.z = 0,
    required this.v,
  });

  static const PosePoint empty = PosePoint(x: 0, y: 0, z: 0, v: 0);
}

/// Definición de un ángulo articular medido en el punto `b` (entre `b->a` y `b->c`).
class AngleDef {
  final String id;
  final String joint;
  final String side;
  final int a;
  final int b;
  final int c;

  const AngleDef({
    required this.id,
    required this.joint,
    required this.side,
    required this.a,
    required this.b,
    required this.c,
  });
}

/// Resultado de evaluación del encuadre corporal.
class FramingAssessment {
  final String status; // 'none' | 'partial' | 'ok'
  final String hint;

  const FramingAssessment({required this.status, required this.hint});
}

/// Motor geométrico: normalización de 33 landmarks de ML Kit y cálculo de ángulos.
/// Replica las fórmulas de `VolleyScan_Next/volleyscan/src/lib/pose/geometry.js`.
class PoseGeometry {
  static const double minVisibility = 0.5;
  static const int totalLandmarks = 33;

  static const List<List<int>> skeletonEdges = [
    [LmIndex.lShoulder, LmIndex.rShoulder],
    [LmIndex.lShoulder, LmIndex.lHip],
    [LmIndex.rShoulder, LmIndex.rHip],
    [LmIndex.lHip, LmIndex.rHip],
    [LmIndex.lShoulder, LmIndex.lElbow],
    [LmIndex.lElbow, LmIndex.lWrist],
    [LmIndex.rShoulder, LmIndex.rElbow],
    [LmIndex.rElbow, LmIndex.rWrist],
    [LmIndex.lWrist, LmIndex.lIndex],
    [LmIndex.rWrist, LmIndex.rIndex],
    [LmIndex.lHip, LmIndex.lKnee],
    [LmIndex.lKnee, LmIndex.lAnkle],
    [LmIndex.rHip, LmIndex.rKnee],
    [LmIndex.rKnee, LmIndex.rAnkle],
    [LmIndex.lAnkle, LmIndex.lHeel],
    [LmIndex.lHeel, LmIndex.lFoot],
    [LmIndex.lAnkle, LmIndex.lFoot],
    [LmIndex.rAnkle, LmIndex.rHeel],
    [LmIndex.rHeel, LmIndex.rFoot],
    [LmIndex.rAnkle, LmIndex.rFoot],
  ];

  static const Set<int> minorJoints = {
    LmIndex.nose,
    LmIndex.lIndex,
    LmIndex.rIndex,
    LmIndex.lHeel,
    LmIndex.rHeel,
    LmIndex.lFoot,
    LmIndex.rFoot,
  };

  static const List<int> activeJoints = [
    LmIndex.nose,
    LmIndex.lShoulder,
    LmIndex.rShoulder,
    LmIndex.lElbow,
    LmIndex.rElbow,
    LmIndex.lWrist,
    LmIndex.rWrist,
    LmIndex.lIndex,
    LmIndex.rIndex,
    LmIndex.lHip,
    LmIndex.rHip,
    LmIndex.lKnee,
    LmIndex.rKnee,
    LmIndex.lAnkle,
    LmIndex.rAnkle,
    LmIndex.lHeel,
    LmIndex.rHeel,
    LmIndex.lFoot,
    LmIndex.rFoot,
  ];

  /// Los 8 ángulos principales (codo, hombro, cadera, rodilla izq/der) + tobillo.
  static const List<AngleDef> angles = [
    AngleDef(id: 'codoD', joint: 'codo', side: 'D', a: LmIndex.rShoulder, b: LmIndex.rElbow, c: LmIndex.rWrist),
    AngleDef(id: 'codoI', joint: 'codo', side: 'I', a: LmIndex.lShoulder, b: LmIndex.lElbow, c: LmIndex.lWrist),
    AngleDef(id: 'hombroD', joint: 'hombro', side: 'D', a: LmIndex.rElbow, b: LmIndex.rShoulder, c: LmIndex.rHip),
    AngleDef(id: 'hombroI', joint: 'hombro', side: 'I', a: LmIndex.lElbow, b: LmIndex.lShoulder, c: LmIndex.lHip),
    AngleDef(id: 'caderaD', joint: 'cadera', side: 'D', a: LmIndex.rShoulder, b: LmIndex.rHip, c: LmIndex.rKnee),
    AngleDef(id: 'caderaI', joint: 'cadera', side: 'I', a: LmIndex.lShoulder, b: LmIndex.lHip, c: LmIndex.lKnee),
    AngleDef(id: 'rodillaD', joint: 'rodilla', side: 'D', a: LmIndex.rHip, b: LmIndex.rKnee, c: LmIndex.rAnkle),
    AngleDef(id: 'rodillaI', joint: 'rodilla', side: 'I', a: LmIndex.lHip, b: LmIndex.lKnee, c: LmIndex.lAnkle),
    AngleDef(id: 'tobilloD', joint: 'tobillo', side: 'D', a: LmIndex.rKnee, b: LmIndex.rAnkle, c: LmIndex.rFoot),
    AngleDef(id: 'tobilloI', joint: 'tobillo', side: 'I', a: LmIndex.lKnee, b: LmIndex.lAnkle, c: LmIndex.lFoot),
  ];

  /// Normaliza los 33 landmarks de ML Kit a coordenadas `[0..1]`.
  static List<PosePoint> normalizePose(Pose pose, Size imageSize) {
    final w = imageSize.width <= 0 ? 1.0 : imageSize.width;
    final h = imageSize.height <= 0 ? 1.0 : imageSize.height;
    final pts = List<PosePoint>.filled(totalLandmarks, PosePoint.empty);

    for (final entry in pose.landmarks.entries) {
      final idx = entry.key.index;
      if (idx < 0 || idx >= totalLandmarks) continue;
      final lm = entry.value;
      pts[idx] = PosePoint(
        x: lm.x / w,
        y: lm.y / h,
        z: lm.z / w,
        v: lm.likelihood.clamp(0.0, 1.0),
      );
    }
    return pts;
  }

  /// Ángulo en grados (0–180) en el punto `b` formado por `a-b-c` (en 3D).
  static double? calcAngle(PosePoint a, PosePoint b, PosePoint c) {
    final v1x = a.x - b.x;
    final v1y = a.y - b.y;
    final v1z = a.z - b.z;
    final v2x = c.x - b.x;
    final v2y = c.y - b.y;
    final v2z = c.z - b.z;

    final mag1 = math.sqrt(v1x * v1x + v1y * v1y + v1z * v1z);
    final mag2 = math.sqrt(v2x * v2x + v2y * v2y + v2z * v2z);
    final mag = mag1 * mag2;
    if (mag == 0) return null;

    final dot = v1x * v2x + v1y * v2y + v1z * v2z;
    final cosVal = (dot / mag).clamp(-1.0, 1.0);
    return (math.acos(cosVal) * 180.0) / math.pi;
  }

  /// Inclinación del tronco respecto a la vertical (0° = erguido, 90° = horizontal).
  static double? measureTrunkLean(List<PosePoint> pts) {
    if (pts.length < totalLandmarks) return null;
    const needed = [
      LmIndex.lShoulder,
      LmIndex.rShoulder,
      LmIndex.lHip,
      LmIndex.rHip,
    ];
    if (!needed.every((i) => pts[i].v >= minVisibility)) return null;

    final vx = (pts[LmIndex.lShoulder].x +
            pts[LmIndex.rShoulder].x -
            pts[LmIndex.lHip].x -
            pts[LmIndex.rHip].x) /
        2.0;
    final vy = (pts[LmIndex.lShoulder].y +
            pts[LmIndex.rShoulder].y -
            pts[LmIndex.lHip].y -
            pts[LmIndex.rHip].y) /
        2.0;
    final vz = (pts[LmIndex.lShoulder].z +
            pts[LmIndex.rShoulder].z -
            pts[LmIndex.lHip].z -
            pts[LmIndex.rHip].z) /
        2.0;

    final len = math.sqrt(vx * vx + vy * vy + vz * vz);
    if (len == 0) return null;
    final cosVal = (vy.abs() / len).clamp(0.0, 1.0);
    return (math.acos(cosVal) * 180.0) / math.pi;
  }

  /// Calcula todos los ángulos articulares y la inclinación del tronco.
  static Map<String, double?> measureAngles(List<PosePoint> pts) {
    final out = <String, double?>{};
    if (pts.length < totalLandmarks) {
      for (final def in angles) {
        out[def.id] = null;
      }
      out['tronco'] = null;
      return out;
    }

    for (final def in angles) {
      final a = pts[def.a];
      final b = pts[def.b];
      final c = pts[def.c];
      final reliable =
          a.v >= minVisibility && b.v >= minVisibility && c.v >= minVisibility;
      out[def.id] = reliable ? calcAngle(a, b, c) : null;
    }
    out['tronco'] = measureTrunkLean(pts);
    return out;
  }

  /// Evalúa si el cuerpo está encuadrado usando coordenadas normalizadas (0..1).
  static FramingAssessment assessFraming(List<PosePoint>? pts) {
    if (pts == null || pts.length < totalLandmarks) {
      return const FramingAssessment(
        status: 'none',
        hint: 'No detectamos tu cuerpo. Colócate de frente a la cámara.',
      );
    }

    bool seen(int i) {
      final p = pts[i];
      return p.v >= minVisibility &&
          p.x >= 0.02 &&
          p.x <= 0.98 &&
          p.y >= 0.02 &&
          p.y <= 0.98;
    }

    const groups = [
      ([LmIndex.lAnkle, LmIndex.rAnkle], 'Aléjate un poco: no se ven tus pies.'),
      ([LmIndex.lKnee, LmIndex.rKnee], 'Aléjate un poco: no se ven tus rodillas.'),
      ([LmIndex.lHip, LmIndex.rHip], 'Ajusta el encuadre: no se ven tus caderas.'),
      ([LmIndex.lShoulder, LmIndex.rShoulder], 'Ajusta el encuadre: no se ven tus hombros.'),
    ];

    for (final (indices, hint) in groups) {
      if (!indices.every(seen)) {
        return FramingAssessment(status: 'partial', hint: hint);
      }
    }
    return const FramingAssessment(status: 'ok', hint: 'Encuadre correcto');
  }
}
