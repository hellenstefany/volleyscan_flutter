/// Modelos para `/api/ia/analisis/sesiones` y `/api/ia/analisis/sesiones/<id>`.
library;

int _asInt(dynamic v, [int fallback = 0]) {
  if (v is int) return v;
  if (v is num) return v.round();
  return int.tryParse('${v ?? ''}') ?? fallback;
}

double _asDouble(dynamic v, [double fallback = 0]) {
  if (v is double) return v;
  if (v is num) return v.toDouble();
  return double.tryParse('${v ?? ''}') ?? fallback;
}

class HistorialSesionResumen {
  final int id;
  final String clienteUuid;
  final String tecnica;
  final int puntuacion;
  final int totalRepeticiones;
  final int repeticionesValidas;
  final int mejorPuntuacion;
  final int duracionSeg;
  final String modeloIa;
  final String nivel;
  final String creadoEn;
  final bool revisadoPorEntrenador;
  final String? fechaRevision;

  const HistorialSesionResumen({
    required this.id,
    this.clienteUuid = '',
    this.tecnica = 'remate',
    this.puntuacion = 0,
    this.totalRepeticiones = 0,
    this.repeticionesValidas = 0,
    this.mejorPuntuacion = 0,
    this.duracionSeg = 0,
    this.modeloIa = '',
    this.nivel = '',
    this.creadoEn = '',
    this.revisadoPorEntrenador = false,
    this.fechaRevision,
  });

  factory HistorialSesionResumen.fromJson(Map<String, dynamic> json) {
    return HistorialSesionResumen(
      id: _asInt(json['id']),
      clienteUuid: (json['clienteUuid'] ?? '').toString(),
      tecnica: (json['tecnica'] ?? 'remate').toString().toLowerCase(),
      puntuacion: _asInt(json['puntuacion']),
      totalRepeticiones: _asInt(json['totalRepeticiones']),
      repeticionesValidas: _asInt(json['repeticionesValidas']),
      mejorPuntuacion: _asInt(json['mejorPuntuacion']),
      duracionSeg: _asInt(json['duracionSeg']),
      modeloIa: (json['modeloIa'] ?? '').toString(),
      nivel: (json['nivel'] ?? '').toString(),
      creadoEn: (json['creadoEn'] ?? '').toString(),
      revisadoPorEntrenador: json['revisadoPorEntrenador'] == true,
      fechaRevision: json['fechaRevision']?.toString(),
    );
  }
}

class HistorialRepeticion {
  final int numero;
  final String registradaEn;
  final bool valida;
  final int puntuacion;
  final String brazo;
  final String? motivo;
  final int duracionVueloMs;
  final double alturaSalto;
  final String diagnosticoPrincipal;
  final List<String> fortalezas;
  final Map<String, int> fasesScores;

  const HistorialRepeticion({
    required this.numero,
    this.registradaEn = '',
    this.valida = true,
    this.puntuacion = 0,
    this.brazo = '',
    this.motivo,
    this.duracionVueloMs = 0,
    this.alturaSalto = 0,
    this.diagnosticoPrincipal = '',
    this.fortalezas = const [],
    this.fasesScores = const {},
  });

  factory HistorialRepeticion.fromJson(Map<String, dynamic> json) {
    final rec = json['recomendaciones'] is Map
        ? Map<String, dynamic>.from(json['recomendaciones'] as Map)
        : const <String, dynamic>{};
    final principal = rec['principal'] is Map
        ? (rec['principal']['mensaje'] ?? '').toString()
        : '';
    final fortRaw = rec['fortalezas'];
    final forts = fortRaw is List
        ? fortRaw.map((e) => e.toString()).where((s) => s.isNotEmpty).toList()
        : const <String>[];

    final fasesScores = <String, int>{};
    final fasesRaw = json['fases4'] ?? json['fases'];
    if (fasesRaw is Map) {
      for (final k in ['fase_1', 'fase_2', 'fase_3', 'fase_4']) {
        final f = fasesRaw[k];
        if (f is Map && f['score'] != null) {
          fasesScores[k] = _asInt(f['score']);
        }
      }
    }

    return HistorialRepeticion(
      numero: _asInt(json['numero'], 1),
      registradaEn: (json['registradaEn'] ?? '').toString(),
      valida: json['valida'] != false,
      puntuacion: _asInt(json['puntuacion']),
      brazo: (json['brazo'] ?? '').toString(),
      motivo: json['motivo']?.toString(),
      duracionVueloMs: _asInt(json['duracionVueloMs']),
      alturaSalto: _asDouble(json['alturaSalto']),
      diagnosticoPrincipal: principal,
      fortalezas: forts,
      fasesScores: fasesScores,
    );
  }
}

class HistorialErrorDetectado {
  final String medidaId;
  final String nombre;
  final String fase;
  final String severidad;
  final int ocurrencias;
  final String mensaje;
  final String porQue;
  final String ejercicio;

  const HistorialErrorDetectado({
    this.medidaId = '',
    this.nombre = '',
    this.fase = '',
    this.severidad = 'media',
    this.ocurrencias = 1,
    this.mensaje = '',
    this.porQue = '',
    this.ejercicio = '',
  });

  factory HistorialErrorDetectado.fromJson(Map<String, dynamic> json) {
    return HistorialErrorDetectado(
      medidaId: (json['medidaId'] ?? '').toString(),
      nombre: (json['nombre'] ?? '').toString(),
      fase: (json['fase'] ?? '').toString(),
      severidad: (json['severidad'] ?? 'media').toString(),
      ocurrencias: _asInt(json['ocurrencias'], 1),
      mensaje: (json['mensaje'] ?? '').toString(),
      porQue: (json['porQue'] ?? '').toString(),
      ejercicio: (json['ejercicio'] ?? '').toString(),
    );
  }
}

class HistorialPuntoClave {
  final String nombre;
  final String fase;
  final String unidad;
  final bool aprobado;
  final double? valorPromedio;
  final double? anguloGrados;
  final double? puntajePromedio;

  const HistorialPuntoClave({
    this.nombre = '',
    this.fase = '',
    this.unidad = '',
    this.aprobado = false,
    this.valorPromedio,
    this.anguloGrados,
    this.puntajePromedio,
  });

  factory HistorialPuntoClave.fromJson(Map<String, dynamic> json) {
    double? optDouble(dynamic v) => v is num ? v.toDouble() : null;
    return HistorialPuntoClave(
      nombre: (json['nombre'] ?? '').toString(),
      fase: (json['fase'] ?? '').toString(),
      unidad: (json['unidad'] ?? '').toString(),
      aprobado: json['aprobado'] == true,
      valorPromedio: optDouble(json['valorPromedio']),
      anguloGrados: optDouble(json['anguloGrados']),
      puntajePromedio: optDouble(json['puntajePromedio']),
    );
  }
}

class HistorialSesionDetalle {
  final HistorialSesionResumen resumen;
  final List<HistorialRepeticion> repeticiones;
  final List<HistorialErrorDetectado> errores;
  final List<HistorialPuntoClave> puntos;
  final List<String> fortalezas;
  final Map<String, int> replayFasesScores;

  const HistorialSesionDetalle({
    required this.resumen,
    this.repeticiones = const [],
    this.errores = const [],
    this.puntos = const [],
    this.fortalezas = const [],
    this.replayFasesScores = const {},
  });

  factory HistorialSesionDetalle.fromJson(Map<String, dynamic> json) {
    List<T> parseList<T>(
      dynamic raw,
      T Function(Map<String, dynamic>) builder,
    ) {
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((e) => builder(Map<String, dynamic>.from(e)))
          .toList();
    }

    final replayScores = <String, int>{};
    final replay = json['replay'];
    if (replay is Map && replay['fases4'] is Map) {
      final f4 = replay['fases4'] as Map;
      for (final k in ['fase_1', 'fase_2', 'fase_3', 'fase_4']) {
        final f = f4[k];
        if (f is Map && f['score'] != null) {
          replayScores[k] = _asInt(f['score']);
        }
      }
    }

    final fortRaw = json['fortalezas'];
    final fortalezas = fortRaw is List
        ? fortRaw.map((e) => e.toString()).where((s) => s.isNotEmpty).toList()
        : const <String>[];

    return HistorialSesionDetalle(
      resumen: HistorialSesionResumen.fromJson(json),
      repeticiones: parseList(
        json['repeticiones'],
        HistorialRepeticion.fromJson,
      ),
      errores: parseList(json['errores'], HistorialErrorDetectado.fromJson),
      puntos: parseList(json['puntos'], HistorialPuntoClave.fromJson),
      fortalezas: fortalezas,
      replayFasesScores: replayScores,
    );
  }
}
