import '../models/reporte_comparativa_data.dart';
import '../models/reporte_deportista_data.dart';
import 'api_service.dart';

/// Endpoints de Reportes avanzados (`/api/ia/reportes/deportista`,
/// `/api/ia/reportes/comparar`) y Solicitud de cuenta entrenador (`/api/solicitudes`).
extension ReportesEntrenadorApi on ApiService {
  static int _tzOffsetMinutes() => -DateTime.now().timeZoneOffset.inMinutes;

  /// `GET /api/ia/reportes/deportista?atleta=...&desde=...&hasta=...&tz=...`
  Future<ReporteDeportistaData> obtenerReporteDeportista({
    required int atletaId,
    required String desde,
    required String hasta,
  }) async {
    final qs = Uri(queryParameters: {
      'atleta': '$atletaId',
      'desde': desde,
      'hasta': hasta,
      'tz': '${_tzOffsetMinutes()}',
    }).query;
    final data = await get('/ia/reportes/deportista?$qs');
    if (data is Map) {
      return ReporteDeportistaData.fromJson(Map<String, dynamic>.from(data));
    }
    throw const ApiException(
      statusCode: 500,
      message: 'No se pudo cargar el reporte completo del deportista.',
    );
  }

  /// `GET /api/ia/reportes/comparar` (modos: `deportistas`, `equipos`, `partidos`, `periodos`).
  Future<ReporteCompararData> compararReportes({
    required String tipo,
    List<int>? ids,
    int? equipoId,
    int? atletaId,
    int? ultimos,
    String? desde,
    String? hasta,
    String? desde2,
    String? hasta2,
  }) async {
    final params = <String, String>{
      'tipo': tipo,
      'tz': '${_tzOffsetMinutes()}',
      if (ids != null && ids.isNotEmpty) 'ids': ids.join(','),
      if (equipoId != null) 'equipo': '$equipoId',
      if (atletaId != null) 'atleta': '$atletaId',
      if (ultimos != null) 'ultimos': '$ultimos',
      if (desde != null && desde.isNotEmpty) 'desde': desde,
      if (hasta != null && hasta.isNotEmpty) 'hasta': hasta,
      if (desde2 != null && desde2.isNotEmpty) 'desde2': desde2,
      if (hasta2 != null && hasta2.isNotEmpty) 'hasta2': hasta2,
    };
    final qs = Uri(queryParameters: params).query;
    final data = await get('/ia/reportes/comparar?$qs');
    if (data is Map) {
      return ReporteCompararData.fromJson(Map<String, dynamic>.from(data));
    }
    throw const ApiException(
      statusCode: 500,
      message: 'No se pudo generar la comparativa.',
    );
  }

  /// `POST /api/solicitudes` (solicitud pública de cuenta de entrenador).
  Future<String> enviarSolicitudEntrenador({
    required String nombre,
    required String apellido,
    required String email,
    String? club,
    String? mensaje,
  }) async {
    final data = await post(
      '/solicitudes',
      {
        'nombre': nombre.trim(),
        'apellido': apellido.trim(),
        'email': email.trim(),
        if (club != null && club.trim().isNotEmpty) 'club': club.trim(),
        if (mensaje != null && mensaje.trim().isNotEmpty)
          'mensaje': mensaje.trim(),
      },
      includeAuth: false,
    );
    if (data is Map && data['mensaje'] != null) {
      return data['mensaje'].toString();
    }
    return 'Solicitud enviada correctamente. Te contactaremos por correo.';
  }
}
