/// Modelo compacto del reporte integral individual (`GET /api/ia/reportes/deportista`).
library;

class DeportistaDetalleTecnica {
  final String tecnica;
  final int sesiones;
  final double? promedio;

  const DeportistaDetalleTecnica({
    required this.tecnica,
    this.sesiones = 0,
    this.promedio,
  });

  factory DeportistaDetalleTecnica.fromJson(Map<String, dynamic> j) =>
      DeportistaDetalleTecnica(
        tecnica: (j['tecnica'] ?? '').toString(),
        sesiones: _toInt(j['sesiones']) ?? 0,
        promedio: _toDouble(j['promedio']),
      );
}

class ReporteDeportistaData {
  final String nombreCompleto;
  final String posicion;
  final String nivel;
  final String desde;
  final String hasta;
  final bool analisisRestringido;
  final List<String> seccionesRestringidas;
  final List<String> advertencias;

  final double? puntuacionMedia;
  final int? sesiones;
  final double? cumplimiento;
  final double? asistenciaPct;
  final int eventosAsistencia;
  final int presentes;
  final int tardes;
  final int ausencias;
  final int justificadas;
  final int partidosJugados;
  final int partidosGanados;
  final int partidosPerdidos;
  final double? puntosPorPartido;

  final List<String> fortalezas;
  final List<String> porMejorar;
  final List<String> recomendaciones;
  final List<DeportistaDetalleTecnica> porTecnica;

  const ReporteDeportistaData({
    required this.nombreCompleto,
    this.posicion = '',
    this.nivel = '',
    this.desde = '',
    this.hasta = '',
    this.analisisRestringido = false,
    this.seccionesRestringidas = const [],
    this.advertencias = const [],
    this.puntuacionMedia,
    this.sesiones,
    this.cumplimiento,
    this.asistenciaPct,
    this.eventosAsistencia = 0,
    this.presentes = 0,
    this.tardes = 0,
    this.ausencias = 0,
    this.justificadas = 0,
    this.partidosJugados = 0,
    this.partidosGanados = 0,
    this.partidosPerdidos = 0,
    this.puntosPorPartido,
    this.fortalezas = const [],
    this.porMejorar = const [],
    this.recomendaciones = const [],
    this.porTecnica = const [],
  });

  factory ReporteDeportistaData.fromJson(Map<String, dynamic> j) {
    final dep = _map(j['deportista']);
    final per = _map(j['periodo']);
    final res = _map(j['resumen']);
    final asis = _map(j['asistencia']);
    final comp = _map(_map(j['competencia'])['resumen']);

    final nom = [
      (dep['nombre'] ?? '').toString().trim(),
      (dep['apellido'] ?? '').toString().trim(),
    ].where((s) => s.isNotEmpty).join(' ');

    return ReporteDeportistaData(
      nombreCompleto: nom.isNotEmpty ? nom : 'Deportista',
      posicion: (dep['posicion'] ?? '').toString().trim(),
      nivel: (dep['nivel'] ?? '').toString().trim(),
      desde: (per['desde'] ?? '').toString(),
      hasta: (per['hasta'] ?? '').toString(),
      analisisRestringido:
          (j['analisisRestringido'] ?? j['analisis_restringido']) == true,
      seccionesRestringidas: _strList(
        j['seccionesRestringidas'] ?? j['secciones_restringidas'],
      ),
      advertencias: _strList(j['advertencias']),
      puntuacionMedia: _toDouble(res['puntuacionMedia']),
      sesiones: _toInt(res['sesiones']),
      cumplimiento: _toDouble(res['cumplimiento']),
      asistenciaPct: _toDouble(res['asistencia']),
      eventosAsistencia: _toInt(asis['eventosConLista']) ?? 0,
      presentes: _toInt(asis['presentes']) ?? 0,
      tardes: _toInt(asis['tardes']) ?? 0,
      ausencias: _toInt(asis['ausencias']) ?? 0,
      justificadas: _toInt(asis['justificadas']) ?? 0,
      partidosJugados: _toInt(comp['jugados'] ?? res['partidos']) ?? 0,
      partidosGanados: _toInt(comp['ganados']) ?? 0,
      partidosPerdidos: _toInt(comp['perdidos']) ?? 0,
      puntosPorPartido: _toDouble(res['puntosPorPartido']),
      fortalezas: _extractTexts(j['fortalezas'], 'texto'),
      porMejorar: _extractTexts(j['porMejorar'], 'texto'),
      recomendaciones: _extractTexts(j['recomendaciones'], 'mensaje'),
      porTecnica: j['porTecnica'] is List
          ? (j['porTecnica'] as List)
              .whereType<Map>()
              .map(
                (m) => DeportistaDetalleTecnica.fromJson(
                  Map<String, dynamic>.from(m),
                ),
              )
              .where((t) => t.sesiones > 0)
              .toList()
          : const [],
    );
  }
}

Map<String, dynamic> _map(dynamic v) =>
    v is Map ? Map<String, dynamic>.from(v) : const <String, dynamic>{};

List<String> _strList(dynamic v) =>
    v is List ? v.map((e) => e.toString().trim()).where((s) => s.isNotEmpty).toList() : const [];

List<String> _extractTexts(dynamic raw, String key) {
  if (raw is! List) return const [];
  return raw
      .map((e) => e is Map ? (e[key] ?? '').toString().trim() : e.toString().trim())
      .where((s) => s.isNotEmpty)
      .toList();
}

int? _toInt(dynamic v) =>
    v == null ? null : (v is num ? v.toInt() : int.tryParse(v.toString()));

double? _toDouble(dynamic v) =>
    v == null ? null : (v is num ? v.toDouble() : double.tryParse(v.toString()));
