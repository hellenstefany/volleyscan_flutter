import 'api_service.dart';

/// Métricas públicas devueltas por `GET /api/estadisticas-publicas`.
class PublicStatsData {
  final int atletasRegistrados;
  final int entrenadoresActivos;
  final int sesionesProcesadas;
  final int repeticionesEvaluadas;
  final double puntuacionPromedio;

  const PublicStatsData({
    required this.atletasRegistrados,
    required this.entrenadoresActivos,
    required this.sesionesProcesadas,
    required this.repeticionesEvaluadas,
    required this.puntuacionPromedio,
  });

  factory PublicStatsData.fromJson(Map<String, dynamic> j) => PublicStatsData(
        atletasRegistrados: _toInt(j['atletas_registrados']),
        entrenadoresActivos: _toInt(j['entrenadores_activos']),
        sesionesProcesadas: _toInt(j['sesiones_procesadas']),
        repeticionesEvaluadas: _toInt(j['repeticiones_evaluadas']),
        puntuacionPromedio: _toDouble(j['puntuacion_promedio']),
      );

  static int _toInt(dynamic v) =>
      v is num ? v.toInt() : int.tryParse('${v ?? 0}') ?? 0;

  static double _toDouble(dynamic v) =>
      v is num ? v.toDouble() : double.tryParse('${v ?? 0}') ?? 0.0;
}

/// Endpoints adicionales de usuario y landing:
/// - `POST /api/usuario/soporte/`
/// - `DELETE /api/usuario/perfil/`
/// - `GET /api/estadisticas-publicas`
extension UsuarioExtraApi on ApiService {
  /// `POST /api/usuario/soporte/` (envía correo a `volleyscan@gmail.com`).
  Future<String> enviarSoporte({
    required String tipo,
    required String asunto,
    required String mensaje,
    String modo = 'contacto',
    String? pagina,
    String? navegador,
  }) async {
    final payload = <String, dynamic>{
      'modo': modo,
      'tipo': tipo.trim(),
      'asunto': asunto.trim(),
      'mensaje': mensaje.trim(),
      if (pagina != null && pagina.trim().isNotEmpty) 'pagina': pagina.trim(),
      if (navegador != null && navegador.trim().isNotEmpty)
        'navegador': navegador.trim(),
    };
    final data = await post('/usuario/soporte/', payload);
    if (data is Map && data['mensaje'] != null) {
      return data['mensaje'].toString();
    }
    return 'Tu mensaje fue enviado correctamente a soporte.';
  }

  /// `DELETE /api/usuario/perfil/` (borrado lógico de la cuenta del atleta).
  Future<void> eliminarCuentaUsuario() async {
    await delete('/usuario/perfil/');
    await ApiService.logout();
  }

  /// `GET /api/estadisticas-publicas` (público, sin autenticación).
  Future<PublicStatsData> obtenerEstadisticasPublicas() async {
    final data = await get('/estadisticas-publicas', includeAuth: false);
    if (data is Map) {
      return PublicStatsData.fromJson(Map<String, dynamic>.from(data));
    }
    throw const ApiException(
      statusCode: 500,
      message: 'No se pudieron leer las estadísticas públicas.',
    );
  }
}
