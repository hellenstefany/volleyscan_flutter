import 'dart:math' as math;

import '../../models/sesion_analisis_payload.dart';
import 'pose_geometry.dart';
import 'pose_scorer.dart';

enum _DetectorState { idle, preparacion, pico, aterrizaje, cooldown }

class _FrameSample {
  final DateTime ts;
  final Map<String, double?> angles;
  final double? hipY, torsoLen, lWristY, rWristY;
  final double avgVis;
  const _FrameSample(this.ts, this.angles, this.hipY, this.torsoLen, this.lWristY, this.rWristY, this.avgVis);
}

class DetectedRepetitionEvent {
  final RepeticionPayload repeticion;
  final String tecnicaDetectada;
  const DetectedRepetitionEvent({required this.repeticion, required this.tecnicaDetectada});
}

/// Máquina de estados en ventana deslizante que detecta repeticiones
/// (inicio, pico/contacto y aterrizaje) y acumula la sesión lista para enviar.
class RepetitionDetector {
  static const int _maxWindowFrames = 90;
  static const Duration _cooldown = Duration(milliseconds: 900);
  static const Duration _maxRep = Duration(milliseconds: 3500);

  String _tecnica, _nivel;
  _DetectorState _state = _DetectorState.idle;
  DateTime? _sessionStart, _repStart, _takeoffTime, _cooldownUntil, _lastFrame;
  double? _baselineHipY, _baselineTorso;
  double _fps = 0;

  final List<_FrameSample> _window = [];
  final List<_FrameSample> _repFrames = [];
  final List<RepeticionPayload> _reps = [];
  Map<String, dynamic>? _ultimoFases4;

  RepetitionDetector({String tecnica = 'auto', String nivel = 'intermedio'})
    : _tecnica = tecnica,
      _nivel = nivel;

  String get tecnica => _tecnica;
  List<RepeticionPayload> get repeticiones => List.unmodifiable(_reps);
  int get totalRepeticiones => _reps.length;
  int get repeticionesValidas => _reps.where((r) => r.valida).length;
  double get fpsActual => _fps;
  String get estadoActual => _state.name;

  void setTecnica(String tecnica) => _tecnica = tecnica;
  void setNivel(String nivel) => _nivel = nivel;

  void resetSession() {
    _state = _DetectorState.idle;
    _sessionStart = _repStart = _takeoffTime = _cooldownUntil = _lastFrame = null;
    _baselineHipY = _baselineTorso = null;
    _fps = 0;
    _window.clear();
    _repFrames.clear();
    _reps.clear();
    _ultimoFases4 = null;
  }

  /// Procesa un frame normalizado y sus ángulos; devuelve evento si cierra repetición.
  DetectedRepetitionEvent? processFrame({
    required List<PosePoint> pts,
    required Map<String, double?> angles,
    DateTime? now,
  }) {
    final ts = now ?? DateTime.now();
    _sessionStart ??= ts;

    if (_lastFrame != null) {
      final dt = ts.difference(_lastFrame!).inMilliseconds;
      if (dt > 0) {
        final inst = 1000.0 / dt;
        _fps = _fps == 0 ? inst : (_fps * 0.8 + inst * 0.2);
      }
    }
    _lastFrame = ts;

    final s = _buildSample(pts, angles, ts);
    _window.add(s);
    if (_window.length > _maxWindowFrames) _window.removeAt(0);
    if (s.avgVis < PoseGeometry.minVisibility) return null;

    if (_state == _DetectorState.idle && s.hipY != null && s.torsoLen != null) {
      _baselineHipY = _baselineHipY == null
          ? s.hipY
          : (_baselineHipY! * 0.92 + s.hipY! * 0.08);
      _baselineTorso = _baselineTorso == null
          ? s.torsoLen
          : (_baselineTorso! * 0.92 + s.torsoLen! * 0.08);
    }

    final knee = _minV(angles['rodillaD'], angles['rodillaI']);
    final shoulder = _maxV(angles['hombroD'], angles['hombroI']);
    final elbow = _maxV(angles['codoD'], angles['codoI']);
    final lift = (_baselineHipY != null && s.hipY != null && _baselineTorso != null && _baselineTorso! > 0.05)
        ? (_baselineHipY! - s.hipY!) / _baselineTorso!
        : 0.0;

    switch (_state) {
      case _DetectorState.cooldown:
        if (_cooldownUntil != null && ts.isAfter(_cooldownUntil!)) _state = _DetectorState.idle;
        return null;
      case _DetectorState.idle:
        if ((knee != null && knee < 142) || (shoulder != null && shoulder > 115)) {
          _state = _DetectorState.preparacion;
          _repStart = ts;
          _takeoffTime = null;
          _repFrames..clear()..add(s);
        }
        return null;
      case _DetectorState.preparacion:
        _repFrames.add(s);
        if (_repStart != null && ts.difference(_repStart!) > _maxRep) {
          _state = _DetectorState.idle;
          _repFrames.clear();
          return null;
        }
        final despego = lift > 0.14;
        final alto = (shoulder != null && shoulder > 135) && (elbow != null && elbow > 135);
        final recep = _tecnica == 'recepcion' && (elbow != null && elbow > 152) && (knee != null && knee < 138);
        if (despego || alto || recep) {
          _state = _DetectorState.pico;
          if (despego) _takeoffTime = ts;
        }
        return null;
      case _DetectorState.pico:
        _repFrames.add(s);
        if (_repStart != null && ts.difference(_repStart!) > _maxRep) return _finalizeRep(ts);
        if ((_takeoffTime != null && lift < 0.06) ||
            (shoulder != null && shoulder < 105 && _repFrames.length >= 6) ||
            _repFrames.length >= 14) {
          _state = _DetectorState.aterrizaje;
        }
        return null;
      case _DetectorState.aterrizaje:
        _repFrames.add(s);
        if (_repFrames.length >= 8 || (_repStart != null && ts.difference(_repStart!) > _maxRep)) {
          return _finalizeRep(ts);
        }
        return null;
    }
  }

  DetectedRepetitionEvent _finalizeRep(DateTime ts) {
    final frames = List<_FrameSample>.from(_repFrames);
    _repFrames.clear();
    _state = _DetectorState.cooldown;
    _cooldownUntil = ts.add(_cooldown);

    final n = frames.length;
    final f1 = frames[(n * 0.15).floor().clamp(0, n - 1)];
    final f2 = frames[(n * 0.45).floor().clamp(0, n - 1)];
    final f3 = _pickPeak(frames);
    final f4 = frames[(n * 0.90).floor().clamp(0, n - 1)];

    final brazo = _dominantArm(f3);
    final side = brazo == 'izquierdo' ? 'I' : 'D';
    final salto = _jumpHeight(frames);
    final vueloMs = _takeoffTime != null
        ? ts.difference(_takeoffTime!).inMilliseconds.clamp(0, 65535)
        : null;

    final tec = _tecnica == 'auto'
        ? PoseScorer.detectarTecnicaAuto(
            alturaSalto: salto,
            hombroPico: f3.angles['hombro$side'],
            codoPico: f3.angles['codo$side'],
            rodillaPrep: _minV(f1.angles['rodillaD'], f1.angles['rodillaI']),
            troncoPico: f3.angles['tronco'],
          )
        : _tecnica;

    final eval = PoseScorer.evaluarRepeticion(
      tecnica: tec,
      nivel: _nivel,
      valores: {
        'rodilla_impulso': _minV(f1.angles['rodillaD'], f1.angles['rodillaI']),
        'codo_armado': f2.angles['codo$side'],
        'codo_contacto': f3.angles['codo$side'],
        'hombro_contacto': f3.angles['hombro$side'],
        'tronco_contacto': f3.angles['tronco'],
        'rodilla_aterrizaje': _minV(f4.angles['rodillaD'], f4.angles['rodillaI']),
      },
    );

    final vis = frames.fold<double>(0, (a, f) => a + f.avgVis) / math.max(1, n);
    final conf = vis >= 0.8 ? 'alta' : (vis >= 0.65 ? 'media' : 'baja');

    final fases4 = {
      'fase_1': {'nombre': PoseScorer.nombresFases['fase_1'], 'angulos': _compact(f1.angles)},
      'fase_2': {'nombre': PoseScorer.nombresFases['fase_2'], 'angulos': _compact(f2.angles)},
      'fase_3': {'nombre': PoseScorer.nombresFases['fase_3'], 'angulos': _compact(f3.angles)},
      'fase_4': {'nombre': PoseScorer.nombresFases['fase_4'], 'angulos': _compact(f4.angles)},
    };
    _ultimoFases4 = fases4;

    final rep = RepeticionPayload(
      valida: eval.valida,
      score: eval.score,
      registradaEn: ts,
      brazo: brazo,
      motivo: eval.motivo,
      duracionVueloMs: vueloMs,
      alturaSalto: salto > 0 ? double.parse(salto.toStringAsFixed(2)) : null,
      version: eval.version,
      nivel: eval.nivel,
      confianza: conf,
      fpsMedio: _fps > 0 ? _fps.round() : null,
      movimiento: eval.movimiento,
      medidas: eval.medidas,
      errores: eval.errores,
      principal: eval.principal,
      puntosClave: eval.puntosClave,
      claves: {'movimiento': eval.movimiento, 'fases4': fases4},
    );

    _reps.add(rep);
    _repStart = _takeoffTime = null;
    return DetectedRepetitionEvent(repeticion: rep, tecnicaDetectada: eval.movimiento);
  }

  /// Construye el payload completo listo para `POST /api/ia/analisis/sesiones`.
  SesionAnalisisPayload buildSessionPayload() {
    final now = DateTime.now();
    final inicio = _sessionStart ?? now;
    return SesionAnalisisPayload(
      tecnica: _tecnica,
      modeloIa: 'mlkit-pose-4fases',
      inicio: inicio,
      fin: now.isBefore(inicio) ? inicio : now,
      repeticiones: List<RepeticionPayload>.from(_reps),
      replay: _ultimoFases4 != null ? ReplayPayload(fases4: _ultimoFases4) : null,
    );
  }

  _FrameSample _buildSample(List<PosePoint> p, Map<String, double?> a, DateTime ts) {
    final lH = p[LmIndex.lHip], rH = p[LmIndex.rHip];
    final lS = p[LmIndex.lShoulder], rS = p[LmIndex.rShoulder];
    final hipY = (lH.v >= 0.5 && rH.v >= 0.5) ? (lH.y + rH.y) / 2 : null;
    final shY = (lS.v >= 0.5 && rS.v >= 0.5) ? (lS.y + rS.y) / 2 : null;
    final torso = (hipY != null && shY != null) ? (hipY - shY).abs() : null;
    const core = [11, 12, 13, 14, 23, 24, 25, 26];
    final vis = core.fold<double>(0, (acc, i) => acc + p[i].v) / core.length;
    return _FrameSample(
      ts, a, hipY, torso,
      p[LmIndex.lWrist].v >= 0.5 ? p[LmIndex.lWrist].y : null,
      p[LmIndex.rWrist].v >= 0.5 ? p[LmIndex.rWrist].y : null,
      vis,
    );
  }

  _FrameSample _pickPeak(List<_FrameSample> frames) {
    var best = frames.first;
    var bestScore = -1e9;
    for (final f in frames) {
      final lift = (_baselineHipY != null && f.hipY != null) ? (_baselineHipY! - f.hipY!) * 200 : 0.0;
      final sc = lift + (_maxV(f.angles['hombroD'], f.angles['hombroI']) ?? 0.0);
      if (sc > bestScore) {
        bestScore = sc;
        best = f;
      }
    }
    return best;
  }

  String _dominantArm(_FrameSample p) {
    if (p.lWristY != null && p.rWristY != null) {
      return p.lWristY! < p.rWristY! ? 'izquierdo' : 'derecho';
    }
    return (p.angles['hombroI'] ?? 0) > (p.angles['hombroD'] ?? 0) ? 'izquierdo' : 'derecho';
  }

  double _jumpHeight(List<_FrameSample> frames) {
    if (_baselineHipY == null || _baselineTorso == null || _baselineTorso! <= 0.05) return 0;
    var maxL = 0.0;
    for (final f in frames) {
      if (f.hipY != null) maxL = math.max(maxL, (_baselineHipY! - f.hipY!) / _baselineTorso!);
    }
    return maxL.clamp(0.0, 2.5);
  }

  Map<String, double> _compact(Map<String, double?> a) => {
    for (final e in a.entries)
      if (e.value != null && e.value!.isFinite) e.key: double.parse(e.value!.toStringAsFixed(1)),
  };

  double? _minV(double? a, double? b) => a == null ? b : (b == null ? a : math.min(a, b));
  double? _maxV(double? a, double? b) => a == null ? b : (b == null ? a : math.max(a, b));
}
