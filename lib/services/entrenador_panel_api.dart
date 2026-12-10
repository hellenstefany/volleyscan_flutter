import '../widgets/entrenador/perfil/perfil_model.dart';
import 'api_service.dart';

/// Endpoints del Panel de Entrenador (`/api/panel/configuracion`,
/// `/api/panel/perfil/password` y `/api/panel/perfil/logros`).
extension EntrenadorPanelApi on ApiService {
  /// `GET /api/panel/configuracion`
  Future<Map<String, dynamic>> obtenerConfiguracionEntrenador() async {
    final data = await get('/panel/configuracion');
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    return <String, dynamic>{};
  }

  /// `PATCH /api/panel/configuracion`
  Future<Map<String, dynamic>> actualizarConfiguracionEntrenador(
    Map<String, dynamic> cambios,
  ) async {
    final data = await patch('/panel/configuracion', cambios);
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    return cambios;
  }

  /// `PUT /api/panel/perfil/password`
  Future<String> cambiarPasswordEntrenador({
    required String passwordActual,
    required String passwordNueva,
  }) async {
    final data = await put('/panel/perfil/password', {
      'password_actual': passwordActual,
      'password_nueva': passwordNueva,
    });
    if (data is Map && data['mensaje'] != null) {
      return data['mensaje'].toString();
    }
    return 'Contraseña actualizada correctamente.';
  }

  /// `GET /api/panel/perfil/logros`
  Future<List<Achievement>> obtenerLogrosEntrenador() async {
    final data = await get('/panel/perfil/logros');
    if (data is List) {
      return data
          .whereType<Map>()
          .map((e) => Achievement.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    return const <Achievement>[];
  }

  /// `POST /api/panel/perfil/logros`
  Future<Achievement> crearLogroEntrenador({
    required String titulo,
    required String descripcion,
    String icono = '🏆',
  }) async {
    final data = await post('/panel/perfil/logros', {
      'titulo': titulo.trim(),
      'descripcion': descripcion.trim(),
      'icono': icono.trim().isEmpty ? '🏆' : icono.trim(),
    });
    if (data is Map) {
      return Achievement.fromJson(Map<String, dynamic>.from(data));
    }
    throw const ApiException(
      statusCode: 500,
      message: 'Respuesta inválida al crear el logro.',
    );
  }

  /// `DELETE /api/panel/perfil/logros/<id>`
  Future<void> eliminarLogroEntrenador(String logroId) async {
    await delete('/panel/perfil/logros/${Uri.encodeComponent(logroId)}');
  }
}
