import 'package:uuid/uuid.dart';

/// Medida individual evaluada dentro de una repetición.
/// Cumple el esquema esperado por `Backend_VolleyScan/analisis/mapeo.py`.
class MedidaPayload {
  final String id;
  final String nombre;
  final String fase;
  final String unidad;
  final double? valor;
  final List<double> ideal;
  final int peso;
  final double? puntaje;
  final String estado; // 'ok' | 'bajo' | 'alto' | 'sin_dato'

  const MedidaPayload({
    required this.id,
    required this.nombre,
    required this.fase,
    required this.unidad,
    required this.valor,
    required this.ideal,
    required this.peso,
    required this.puntaje,
    required this.estado,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'nombre': nombre,
    'fase': fase,
    'unidad': unidad,
    'valor': valor,
    'ideal': ideal,
    'peso': peso,
    'puntaje': puntaje,
    'estado': estado,
  };
}

/// Error técnico detectado por el motor biomecánico en una repetición.
class ErrorPayload {
  final String medidaId;
  final String? fase;
  final String severidad; // 'alta' | 'media' | 'baja'
  final String nombre;
  final String mensaje;
  final String? porQue;
  final String? ejercicio;
  final double? valor;
  final List<double>? ideal;
  final double impacto;

  const ErrorPayload({
    required this.medidaId,
    this.fase,
    required this.severidad,
    required this.nombre,
    required this.mensaje,
    this.porQue,
    this.ejercicio,
    this.valor,
    this.ideal,
    required this.impacto,
  });

  Map<String, dynamic> toJson() => {
    'medidaId': medidaId,
    'fase': fase,
    'severidad': severidad,
    'nombre': nombre,
    'mensaje': mensaje,
    'porQue': porQue,
    'ejercicio': ejercicio,
    'valor': valor,
    'ideal': ideal,
    'impacto': impacto,
  };
}

/// Repetición individual dentro de una sesión de análisis IA.
class RepeticionPayload {
  final bool valida;
  final int? score;
  final DateTime registradaEn;
  final String? brazo; // 'derecho' | 'izquierdo'
  final String? motivo;
  final int? duracionVueloMs;
  final double? alturaSalto;
  final String version;
  final String? nivel; // 'principiante' | 'intermedio' | 'avanzado' | 'profesional'
  final String? confianza; // 'alta' | 'media' | 'baja'
  final int? fpsMedio;
  final String? movimiento;
  final List<MedidaPayload> medidas;
  final List<ErrorPayload> errores;
  final ErrorPayload? principal;
  final List<String> puntosClave;
  final Map<String, dynamic>? claves;

  const RepeticionPayload({
    required this.valida,
    this.score,
    required this.registradaEn,
    this.brazo,
    this.motivo,
    this.duracionVueloMs,
    this.alturaSalto,
    this.version = '1.0',
    this.nivel,
    this.confianza,
    this.fpsMedio,
    this.movimiento,
    required this.medidas,
    this.errores = const [],
    this.principal,
    this.puntosClave = const [],
    this.claves,
  });

  Map<String, dynamic> toJson() => {
    'valida': valida,
    'score': score,
    'registradaEn': registradaEn.toUtc().toIso8601String(),
    'brazo': brazo,
    'motivo': motivo,
    'duracionVueloMs': duracionVueloMs,
    'alturaSalto': alturaSalto,
    'version': version,
    'nivel': nivel,
    'confianza': confianza,
    'fpsMedio': fpsMedio,
    'movimiento': movimiento,
    'medidas': medidas.map((m) => m.toJson()).toList(),
    'errores': errores.map((e) => e.toJson()).toList(),
    'principal': principal?.toJson(),
    'puntosClave': puntosClave,
    if (claves != null) 'claves': claves,
  };
}

/// Objeto opcional `replay` con el resumen de las 4 fases biomecánicas.
class ReplayPayload {
  final Map<String, dynamic>? fases4;
  final Map<String, dynamic>? indicesFases;
  final Map<String, dynamic>? metricasAngulares;
  final List<dynamic>? secuenciaLandmarks3d;

  const ReplayPayload({
    this.fases4,
    this.indicesFases,
    this.metricasAngulares,
    this.secuenciaLandmarks3d,
  });

  Map<String, dynamic> toJson() => {
    if (secuenciaLandmarks3d != null)
      'secuencia_landmarks_3d': secuenciaLandmarks3d,
    if (indicesFases != null) 'indices_fases': indicesFases,
    if (metricasAngulares != null) 'metricas_angulares': metricasAngulares,
    if (fases4 != null) 'fases4': fases4,
  };
}

/// Payload completo para `POST /api/ia/analisis/sesiones`.
class SesionAnalisisPayload {
  static const Uuid _uuid = Uuid();
  static const Set<String> tecnicasValidas = {
    'remate',
    'saque',
    'recepcion',
    'bloqueo',
    'pase',
  };

  final String clienteUuid;
  final String tecnica;
  final String modeloIa;
  final DateTime inicio;
  final DateTime fin;
  final List<RepeticionPayload> repeticiones;
  final ReplayPayload? replay;

  SesionAnalisisPayload({
    String? clienteUuid,
    required String tecnica,
    this.modeloIa = 'mlkit-pose-4fases',
    required this.inicio,
    required this.fin,
    required this.repeticiones,
    this.replay,
  }) : clienteUuid = clienteUuid ?? _uuid.v4(),
       tecnica = _resolverTecnica(tecnica, repeticiones);

  static String _resolverTecnica(
    String tecnica,
    List<RepeticionPayload> repeticiones,
  ) {
    final norm = tecnica.trim().toLowerCase();
    if (tecnicasValidas.contains(norm)) return norm;

    final conteo = <String, int>{};
    for (final rep in repeticiones) {
      final mov = rep.movimiento?.trim().toLowerCase();
      if (mov != null && tecnicasValidas.contains(mov)) {
        conteo[mov] = (conteo[mov] ?? 0) + 1;
      }
    }
    if (conteo.isNotEmpty) {
      final ordenada = conteo.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      return ordenada.first.key;
    }
    return 'remate';
  }

  Map<String, dynamic> toJson() => {
    'clienteUuid': clienteUuid,
    'tecnica': tecnica,
    'modeloIa': modeloIa,
    'inicio': inicio.toUtc().toIso8601String(),
    'fin': fin.toUtc().toIso8601String(),
    'repeticiones': repeticiones.map((r) => r.toJson()).toList(),
    if (replay != null) 'replay': replay!.toJson(),
  };
}
