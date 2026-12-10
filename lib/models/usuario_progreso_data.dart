/// Modelos para `GET /api/usuario/progreso/?periodo=...`
/// replicando la estructura consumida por `VolleyScan_Next/src/app/usuario/progreso/page.jsx`.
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

class SaltoEvolucionPoint {
  final String etiqueta;
  final String fechaIso;
  final double saltoMaximoCm;
  final double saltoPromedioCm;

  const SaltoEvolucionPoint({
    this.etiqueta = '',
    this.fechaIso = '',
    this.saltoMaximoCm = 0,
    this.saltoPromedioCm = 0,
  });

  factory SaltoEvolucionPoint.fromJson(Map<String, dynamic> json) {
    return SaltoEvolucionPoint(
      etiqueta: (json['etiqueta'] ?? '').toString(),
      fechaIso: (json['fecha_iso'] ?? '').toString(),
      saltoMaximoCm: _asDouble(json['salto_maximo_cm']),
      saltoPromedioCm: _asDouble(json['salto_promedio_cm']),
    );
  }
}

class TecnicaRendimiento {
  final String tecnica;
  final String name;
  final int valor;
  final int total;

  const TecnicaRendimiento({
    this.tecnica = '',
    this.name = '',
    this.valor = 0,
    this.total = 0,
  });

  factory TecnicaRendimiento.fromJson(Map<String, dynamic> json) {
    return TecnicaRendimiento(
      tecnica: (json['tecnica'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      valor: _asInt(json['valor']),
      total: _asInt(json['total']),
    );
  }
}

class ProgresoInsight {
  final String titulo;
  final String detalle;

  const ProgresoInsight({
    this.titulo = '',
    this.detalle = '',
  });

  factory ProgresoInsight.fromJson(Map<String, dynamic> json) {
    return ProgresoInsight(
      titulo: (json['titulo'] ?? '').toString(),
      detalle: (json['detalle'] ?? '').toString(),
    );
  }
}

class UsuarioProgresoResponse {
  final bool tieneDatos;
  final int totalSesiones;
  final int analisisRealizados;
  final int tiempoTotalSeg;
  final String tiempoEntrenando;
  final int puntuacionPromedio;
  final int mejoraTotalPct;
  final double saltoMaximoCm;
  final double saltoPromedioCm;
  final List<SaltoEvolucionPoint> evolucionSalto;
  final List<TecnicaRendimiento> rendimientoPorTecnica;
  final List<ProgresoInsight> fortalezas;
  final List<ProgresoInsight> areasMejora;

  const UsuarioProgresoResponse({
    this.tieneDatos = false,
    this.totalSesiones = 0,
    this.analisisRealizados = 0,
    this.tiempoTotalSeg = 0,
    this.tiempoEntrenando = '0m',
    this.puntuacionPromedio = 0,
    this.mejoraTotalPct = 0,
    this.saltoMaximoCm = 0,
    this.saltoPromedioCm = 0,
    this.evolucionSalto = const [],
    this.rendimientoPorTecnica = const [],
    this.fortalezas = const [],
    this.areasMejora = const [],
  });

  factory UsuarioProgresoResponse.fromJson(Map<String, dynamic> json) {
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

    return UsuarioProgresoResponse(
      tieneDatos: json['tiene_datos'] == true,
      totalSesiones: _asInt(json['total_sesiones']),
      analisisRealizados: _asInt(json['analisis_realizados']),
      tiempoTotalSeg: _asInt(json['tiempo_total_seg']),
      tiempoEntrenando: (json['tiempo_entrenando'] ?? '0m').toString(),
      puntuacionPromedio: _asInt(json['puntuacion_promedio']),
      mejoraTotalPct: _asInt(json['mejora_total_pct']),
      saltoMaximoCm: _asDouble(json['salto_maximo_cm']),
      saltoPromedioCm: _asDouble(json['salto_promedio_cm']),
      evolucionSalto: parseList(
        json['evolucion_salto'],
        SaltoEvolucionPoint.fromJson,
      ),
      rendimientoPorTecnica: parseList(
        json['rendimiento_por_tecnica'],
        TecnicaRendimiento.fromJson,
      ),
      fortalezas: parseList(json['fortalezas'], ProgresoInsight.fromJson),
      areasMejora: parseList(json['areas_mejora'], ProgresoInsight.fromJson),
    );
  }
}
