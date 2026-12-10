/// Modelos de la pantalla "Reportes" del Panel de Entrenador
/// (`/panel_entrenador/reportes`), alineados con
/// `Backend_VolleyScan/vinculos/reportes.py` y `VolleyScan_Next`.
library;

const List<({String id, String label})> kReportesTipos = [
  (id: 'individual', label: 'Individual'),
  (id: 'grupal', label: 'Grupal'),
  (id: 'fechas', label: 'Por fechas'),
];

const List<String> kReportesSecciones = [
  'Rendimiento',
  'Asistencia',
  'Ejercicios',
  'Errores',
  'Recomendaciones',
];

const Map<String, String> kReportesTecnicas = {
  'remate': 'Remate',
  'saque': 'Saque',
  'recepcion': 'Recepción',
  'bloqueo': 'Bloqueo',
  'pase': 'Pase',
};

const Map<String, String> kReportesEstados = {
  'activo': 'Activo',
  'inactivo': 'Inactivo',
  'sin_datos': 'Sin datos',
};

const Map<String, String> kReportesSeveridad = {
  'leve': 'Leve',
  'moderado': 'Moderado',
  'grave': 'Grave',
};

class ReportePeriodo {
  final int dias;
  final String desde, hasta, previoDesde;

  const ReportePeriodo({
    this.dias = 30,
    required this.desde,
    required this.hasta,
    this.previoDesde = '',
  });

  factory ReportePeriodo.fromJson(Map<String, dynamic> j) => ReportePeriodo(
        dias: _toInt(j['dias']) ?? 30,
        desde: (j['desde'] ?? '').toString().trim(),
        hasta: (j['hasta'] ?? '').toString().trim(),
        previoDesde: (j['previoDesde'] ?? '').toString().trim(),
      );
}

class ReporteEntrenadorRef {
  final String nombre, apellido;

  const ReporteEntrenadorRef({this.nombre = '', this.apellido = ''});

  factory ReporteEntrenadorRef.fromJson(Map<String, dynamic> j) =>
      ReporteEntrenadorRef(
        nombre: (j['nombre'] ?? '').toString().trim(),
        apellido: (j['apellido'] ?? '').toString().trim(),
      );

  String get nombreCompleto =>
      [nombre, apellido].where((s) => s.isNotEmpty).join(' ');
}

class ReporteEquipoRef {
  final int id;
  final String nombre;

  const ReporteEquipoRef({required this.id, required this.nombre});

  factory ReporteEquipoRef.fromJson(Map<String, dynamic> j) =>
      ReporteEquipoRef(
        id: _toInt(j['id']) ?? 0,
        nombre: (j['nombre'] ?? '').toString().trim(),
      );
}

class ReporteKpis {
  final int deportistas;
  final int? activos, analisis, analisisDelta;
  final int? puntuacionMedia, puntuacionDelta;
  final int? cumplimiento, cumplimientoDelta;
  final int ejerciciosHechos, ejerciciosTotales;
  final int? porRevisar;
  final int? asistencia, asistenciaDelta;
  final int asistenciaPresentes, asistenciaAusencias, asistenciaJustificadas;

  const ReporteKpis({
    this.deportistas = 0,
    this.activos,
    this.analisis,
    this.analisisDelta,
    this.puntuacionMedia,
    this.puntuacionDelta,
    this.cumplimiento,
    this.cumplimientoDelta,
    this.ejerciciosHechos = 0,
    this.ejerciciosTotales = 0,
    this.porRevisar,
    this.asistencia,
    this.asistenciaDelta,
    this.asistenciaPresentes = 0,
    this.asistenciaAusencias = 0,
    this.asistenciaJustificadas = 0,
  });

  factory ReporteKpis.fromJson(Map<String, dynamic> j) => ReporteKpis(
        deportistas: _toInt(j['deportistas']) ?? 0,
        activos: _toInt(j['activos']),
        analisis: _toInt(j['analisis']),
        analisisDelta: _toInt(j['analisisDelta']),
        puntuacionMedia: _toInt(j['puntuacionMedia']),
        puntuacionDelta: _toInt(j['puntuacionDelta']),
        cumplimiento: _toInt(j['cumplimiento']),
        cumplimientoDelta: _toInt(j['cumplimientoDelta']),
        ejerciciosHechos: _toInt(j['ejerciciosHechos']) ?? 0,
        ejerciciosTotales: _toInt(j['ejerciciosTotales']) ?? 0,
        porRevisar: _toInt(j['porRevisar']),
        asistencia: _toInt(j['asistencia']),
        asistenciaDelta: _toInt(j['asistenciaDelta']),
        asistenciaPresentes: _toInt(j['asistenciaPresentes']) ?? 0,
        asistenciaAusencias: _toInt(j['asistenciaAusencias']) ?? 0,
        asistenciaJustificadas: _toInt(j['asistenciaJustificadas']) ?? 0,
      );
}

class ReporteEvolucionPoint {
  final String desde, hasta;
  final int? sesiones, promedio, asistencia, cumplimiento;
  final int asistenciaPresentes, asistenciaAusencias, asistenciaJustificadas;
  final int ejerciciosHechos, ejerciciosTotales;

  const ReporteEvolucionPoint({
    required this.desde,
    required this.hasta,
    this.sesiones,
    this.promedio,
    this.asistencia,
    this.asistenciaPresentes = 0,
    this.asistenciaAusencias = 0,
    this.asistenciaJustificadas = 0,
    this.cumplimiento,
    this.ejerciciosHechos = 0,
    this.ejerciciosTotales = 0,
  });

  factory ReporteEvolucionPoint.fromJson(Map<String, dynamic> j) =>
      ReporteEvolucionPoint(
        desde: (j['desde'] ?? '').toString().trim(),
        hasta: (j['hasta'] ?? '').toString().trim(),
        sesiones: _toInt(j['sesiones']),
        promedio: _toInt(j['promedio']),
        asistencia: _toInt(j['asistencia']),
        asistenciaPresentes: _toInt(j['asistenciaPresentes']) ?? 0,
        asistenciaAusencias: _toInt(j['asistenciaAusencias']) ?? 0,
        asistenciaJustificadas: _toInt(j['asistenciaJustificadas']) ?? 0,
        cumplimiento: _toInt(j['cumplimiento']),
        ejerciciosHechos: _toInt(j['ejerciciosHechos']) ?? 0,
        ejerciciosTotales: _toInt(j['ejerciciosTotales']) ?? 0,
      );
}

class ReporteTecnicaItem {
  final String tecnica;
  final int? sesiones, promedio, delta, mejor;

  const ReporteTecnicaItem({
    required this.tecnica,
    this.sesiones,
    this.promedio,
    this.delta,
    this.mejor,
  });

  String get label => kReportesTecnicas[tecnica] ?? tecnica;

  factory ReporteTecnicaItem.fromJson(Map<String, dynamic> j) =>
      ReporteTecnicaItem(
        tecnica: (j['tecnica'] ?? '').toString().trim(),
        sesiones: _toInt(j['sesiones']),
        promedio: _toInt(j['promedio']),
        delta: _toInt(j['delta']),
        mejor: _toInt(j['mejor']),
      );
}

class ReporteDeportistaItem {
  final int id;
  final String nombre, apellido;
  final String? fotoUrl, posicion, nivel, ultimaActividad, estado;
  final int? sesiones, promedio, mejor, delta, diasSinActividad, porRevisar;
  final int? cumplimiento, asistencia;
  final int ejerciciosHechos, ejerciciosTotales;
  final int asistio, falto, justificadas, eventosConLista;
  final bool analisisRestringido;
  final List<String> seccionesRestringidas;

  const ReporteDeportistaItem({
    required this.id,
    required this.nombre,
    required this.apellido,
    this.fotoUrl,
    this.posicion,
    this.nivel,
    this.sesiones,
    this.promedio,
    this.mejor,
    this.delta,
    this.cumplimiento,
    this.ejerciciosHechos = 0,
    this.ejerciciosTotales = 0,
    this.asistencia,
    this.asistio = 0,
    this.falto = 0,
    this.justificadas = 0,
    this.eventosConLista = 0,
    this.ultimaActividad,
    this.diasSinActividad,
    this.estado,
    this.porRevisar,
    this.analisisRestringido = false,
    this.seccionesRestringidas = const <String>[],
  });

  String get nombreCompleto =>
      [nombre.trim(), apellido.trim()].where((s) => s.isNotEmpty).join(' ');

  factory ReporteDeportistaItem.fromJson(Map<String, dynamic> j) =>
      ReporteDeportistaItem(
        id: _toInt(j['id']) ?? 0,
        nombre: (j['nombre'] ?? '').toString().trim(),
        apellido: (j['apellido'] ?? '').toString().trim(),
        fotoUrl: _optText(j['fotoUrl']),
        posicion: _optText(j['posicion']),
        nivel: _optText(j['nivel']),
        sesiones: _toInt(j['sesiones']),
        promedio: _toInt(j['promedio']),
        mejor: _toInt(j['mejor']),
        delta: _toInt(j['delta']),
        cumplimiento: _toInt(j['cumplimiento']),
        ejerciciosHechos: _toInt(j['ejerciciosHechos']) ?? 0,
        ejerciciosTotales: _toInt(j['ejerciciosTotales']) ?? 0,
        asistencia: _toInt(j['asistencia']),
        asistio: _toInt(j['asistio']) ?? 0,
        falto: _toInt(j['falto']) ?? 0,
        justificadas: _toInt(j['justificadas']) ?? 0,
        eventosConLista: _toInt(j['eventosConLista']) ?? 0,
        ultimaActividad: _optText(j['ultimaActividad']),
        diasSinActividad: _toInt(j['diasSinActividad']),
        estado: _optText(j['estado']),
        porRevisar: _toInt(j['porRevisar']),
        analisisRestringido: j['analisisRestringido'] == true,
        seccionesRestringidas: _strList(j['seccionesRestringidas']),
      );
}

class ReporteErrorItem {
  final String nombre, severidad;
  final int sesiones, atletas, ocurrencias;
  final double? impacto;

  const ReporteErrorItem({
    required this.nombre,
    this.severidad = 'leve',
    this.sesiones = 0,
    this.atletas = 0,
    this.ocurrencias = 0,
    this.impacto,
  });

  factory ReporteErrorItem.fromJson(Map<String, dynamic> j) =>
      ReporteErrorItem(
        nombre: (j['nombre'] ?? '').toString().trim(),
        severidad: (j['severidad'] ?? 'leve').toString().trim(),
        sesiones: _toInt(j['sesiones']) ?? 0,
        atletas: _toInt(j['atletas']) ?? 0,
        ocurrencias: _toInt(j['ocurrencias']) ?? 0,
        impacto: j['impacto'] is num ? (j['impacto'] as num).toDouble() : null,
      );
}

class ReporteRecomendacionItem {
  final String error, severidad, mensaje;
  final int sesiones;

  const ReporteRecomendacionItem({
    required this.error,
    this.severidad = 'leve',
    this.sesiones = 0,
    required this.mensaje,
  });

  factory ReporteRecomendacionItem.fromJson(Map<String, dynamic> j) =>
      ReporteRecomendacionItem(
        error: (j['error'] ?? '').toString().trim(),
        severidad: (j['severidad'] ?? 'leve').toString().trim(),
        sesiones: _toInt(j['sesiones']) ?? 0,
        mensaje: (j['mensaje'] ?? '').toString().trim(),
      );
}

class ReporteEntrenadorData {
  final String tipo, generado;
  final ReportePeriodo periodo;
  final ReporteEntrenadorRef? entrenador;
  final ReporteEquipoRef? equipo;
  final List<ReporteEquipoRef> equipos;
  final int excluidos;
  final bool analisisRestringido;
  final List<String> seccionesRestringidas;
  final ReporteDeportistaItem? deportista;
  final ReporteKpis kpis;
  final List<ReporteEvolucionPoint> evolucion;
  final List<ReporteTecnicaItem> porTecnica;
  final List<ReporteDeportistaItem> deportistas;
  final List<ReporteErrorItem> erroresFrecuentes;
  final List<ReporteRecomendacionItem> recomendaciones;

  const ReporteEntrenadorData({
    required this.tipo,
    required this.periodo,
    this.entrenador,
    this.equipo,
    this.equipos = const <ReporteEquipoRef>[],
    this.generado = '',
    this.excluidos = 0,
    this.analisisRestringido = false,
    this.seccionesRestringidas = const <String>[],
    this.deportista,
    this.kpis = const ReporteKpis(),
    this.evolucion = const <ReporteEvolucionPoint>[],
    this.porTecnica = const <ReporteTecnicaItem>[],
    this.deportistas = const <ReporteDeportistaItem>[],
    this.erroresFrecuentes = const <ReporteErrorItem>[],
    this.recomendaciones = const <ReporteRecomendacionItem>[],
  });

  factory ReporteEntrenadorData.fromJson(Map<String, dynamic> j) =>
      ReporteEntrenadorData(
        tipo: (j['tipo'] ?? 'individual').toString().trim(),
        periodo: j['periodo'] is Map
            ? ReportePeriodo.fromJson(
                Map<String, dynamic>.from(j['periodo'] as Map),
              )
            : const ReportePeriodo(desde: '', hasta: ''),
        entrenador: j['entrenador'] is Map
            ? ReporteEntrenadorRef.fromJson(
                Map<String, dynamic>.from(j['entrenador'] as Map),
              )
            : null,
        equipo: j['equipo'] is Map
            ? ReporteEquipoRef.fromJson(
                Map<String, dynamic>.from(j['equipo'] as Map),
              )
            : null,
        equipos: _mapList(j['equipos'], ReporteEquipoRef.fromJson),
        generado: (j['generado'] ?? '').toString().trim(),
        excluidos: _toInt(j['excluidos']) ?? 0,
        analisisRestringido:
            (j['analisis_restringido'] ?? j['analisisRestringido']) == true,
        seccionesRestringidas: _strList(
          j['secciones_restringidas'] ?? j['seccionesRestringidas'],
        ),
        deportista: j['deportista'] is Map
            ? ReporteDeportistaItem.fromJson(
                Map<String, dynamic>.from(j['deportista'] as Map),
              )
            : null,
        kpis: j['kpis'] is Map
            ? ReporteKpis.fromJson(
                Map<String, dynamic>.from(j['kpis'] as Map),
              )
            : const ReporteKpis(),
        evolucion: _mapList(j['evolucion'], ReporteEvolucionPoint.fromJson),
        porTecnica: _mapList(j['porTecnica'], ReporteTecnicaItem.fromJson),
        deportistas: _mapList(j['deportistas'], ReporteDeportistaItem.fromJson),
        erroresFrecuentes:
            _mapList(j['erroresFrecuentes'], ReporteErrorItem.fromJson),
        recomendaciones:
            _mapList(j['recomendaciones'], ReporteRecomendacionItem.fromJson),
      );
}

List<T> _mapList<T>(dynamic raw, T Function(Map<String, dynamic>) fn) =>
    raw is List
        ? raw
            .whereType<Map>()
            .map((m) => fn(Map<String, dynamic>.from(m)))
            .toList()
        : <T>[];

List<String> _strList(dynamic raw) =>
    raw is List ? raw.map((e) => e.toString().trim()).toList() : <String>[];

int? _toInt(dynamic v) =>
    v == null ? null : (v is num ? v.toInt() : int.tryParse(v.toString()));

String? _optText(dynamic v) {
  final s = v?.toString().trim();
  return (s == null || s.isEmpty) ? null : s;
}

String limpiarErrorNombre(String? nombre) {
  if (nombre == null || nombre.trim().isEmpty) return '—';
  final limpio = nombre.replaceAll('_', ' ').trim();
  if (limpio.isEmpty) return '—';
  return limpio[0].toUpperCase() + limpio.substring(1);
}

String formatReporteFecha(String? iso) {
  if (iso == null || iso.trim().isEmpty) return '—';
  final p = iso.trim().split('-');
  if (p.length != 3) return iso;
  return '${p[2].padLeft(2, '0')}/${p[1].padLeft(2, '0')}/${p[0]}';
}

String formatReportePct(int? valor, {int? total}) {
  if (total == 0 || valor == null) return '—';
  return '$valor%';
}

String formatReporteEstado(String? estado, {bool restringido = false}) {
  if (restringido) return 'No comparte su análisis';
  if (estado == null || estado.isEmpty) return '—';
  return kReportesEstados[estado] ?? estado;
}
