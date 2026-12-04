/// Modelo para el objeto `replay` devuelto por `GET /api/ia/analisis/sesiones/<id>`.
library;

class Replay3dPoint {
  final double x;
  final double y;
  final double z;
  final double visibility;

  const Replay3dPoint({
    required this.x,
    required this.y,
    required this.z,
    this.visibility = 1.0,
  });

  factory Replay3dPoint.fromDynamic(dynamic raw) {
    if (raw is Map) {
      return Replay3dPoint(
        x: _num(raw['x']),
        y: _num(raw['y']),
        z: _num(raw['z']),
        visibility: raw['visibility'] != null ? _num(raw['visibility'], 1) : 1,
      );
    }
    if (raw is List && raw.length >= 2) {
      return Replay3dPoint(
        x: _num(raw[0]),
        y: _num(raw[1]),
        z: raw.length >= 3 ? _num(raw[2]) : 0,
        visibility: raw.length >= 4 ? _num(raw[3], 1) : 1,
      );
    }
    return const Replay3dPoint(x: 0, y: 0, z: 0, visibility: 0);
  }
}

class Replay3dData {
  final List<List<Replay3dPoint>> secuenciaLandmarks3d;
  final Map<String, int> indicesFases;
  final Map<String, dynamic> metricasAngulares;
  final Map<String, int> fases4;
  final String creadoEn;

  const Replay3dData({
    this.secuenciaLandmarks3d = const [],
    this.indicesFases = const {},
    this.metricasAngulares = const {},
    this.fases4 = const {},
    this.creadoEn = '',
  });

  bool get tieneFrames => secuenciaLandmarks3d.isNotEmpty;

  factory Replay3dData.fromJson(Map<String, dynamic> json) {
    final frames = <List<Replay3dPoint>>[];
    final rawSeq = json['secuencia_landmarks_3d'] ?? json['secuenciaLandmarks3d'];
    if (rawSeq is List) {
      for (final frame in rawSeq) {
        if (frame is List && frame.isNotEmpty) {
          frames.add(frame.map(Replay3dPoint.fromDynamic).toList());
        } else if (frame is Map && frame['landmarks'] is List) {
          final lm = frame['landmarks'] as List;
          if (lm.isNotEmpty) {
            frames.add(lm.map(Replay3dPoint.fromDynamic).toList());
          }
        }
      }
    }

    final idxFases = <String, int>{};
    final rawIdx = json['indices_fases'] ?? json['indicesFases'];
    if (rawIdx is Map) {
      rawIdx.forEach((k, v) {
        final parsed = v is num ? v.round() : int.tryParse('$v');
        if (parsed != null) idxFases[k.toString()] = parsed;
      });
    }

    final metricas = json['metricas_angulares'] is Map
        ? Map<String, dynamic>.from(json['metricas_angulares'] as Map)
        : (json['metricasAngulares'] is Map
            ? Map<String, dynamic>.from(json['metricasAngulares'] as Map)
            : const <String, dynamic>{});

    final f4Scores = <String, int>{};
    final rawF4 = json['fases4'];
    if (rawF4 is Map) {
      for (final k in ['fase_1', 'fase_2', 'fase_3', 'fase_4']) {
        final f = rawF4[k];
        if (f is Map && f['score'] != null) {
          f4Scores[k] = f['score'] is num
              ? (f['score'] as num).round()
              : int.tryParse('${f['score']}') ?? 0;
        } else if (f is num) {
          f4Scores[k] = f.round();
        }
      }
    }

    return Replay3dData(
      secuenciaLandmarks3d: frames,
      indicesFases: idxFases,
      metricasAngulares: metricas,
      fases4: f4Scores,
      creadoEn: (json['creadoEn'] ?? json['creado_en'] ?? '').toString(),
    );
  }
}

double _num(dynamic v, [double fallback = 0]) {
  if (v is num) return v.toDouble();
  return double.tryParse('${v ?? ''}') ?? fallback;
}
