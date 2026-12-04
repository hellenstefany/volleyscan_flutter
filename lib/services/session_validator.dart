import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import 'api_service.dart';

/// Valida la sesión almacenada al iniciar la aplicación o abrir `LoginScreen`
/// consultando `GET /api/auth/me` y respetando la preferencia "Recordarme".
class SessionValidator {
  static const _timeout = Duration(seconds: 8);
  static const _storage = FlutterSecureStorage();
  static const _rememberKey = 'vs_remember_session';

  /// Guarda la preferencia del checkbox "Recordarme".
  static Future<void> setRememberSession(bool remember) =>
      _storage.write(key: _rememberKey, value: remember ? '1' : '0');

  /// Devuelve `true` por defecto si no se ha desmarcado explícitamente.
  static Future<bool> isRememberEnabled() async {
    final v = await _storage.read(key: _rememberKey);
    return v != '0';
  }

  /// Si hay token almacenado y la sesión debe recordarse, consulta `GET /api/auth/me`.
  /// - Si es válido y el rol es `atleta` o `entrenador`, actualiza el usuario
  ///   cacheado y devuelve el mapa `usuario`.
  /// - Si devuelve `401`, falla la red/validación o es rol no soportado en
  ///   móvil (`admin`), limpia la sesión local y devuelve `null`.
  static Future<Map<String, dynamic>?> validateStoredSession() async {
    final token = await ApiService.getToken();
    if (token == null || token.trim().isEmpty) return null;

    final remember = await isRememberEnabled();
    if (!remember) {
      await ApiService.logout();
      return null;
    }

    try {
      final response = await http.get(
        Uri.parse('${ApiService.baseUrl}/auth/me'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(_timeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        if (decoded is Map) {
          final usuario = Map<String, dynamic>.from(decoded);
          final rol = (usuario['rol'] ?? '').toString().trim().toLowerCase();
          if (rol == 'atleta' || rol == 'entrenador') {
            await ApiService.saveUsuario(usuario);
            return usuario;
          }
        }
      }

      await ApiService.logout();
      return null;
    } catch (_) {
      await ApiService.logout();
      return null;
    }
  }
}
