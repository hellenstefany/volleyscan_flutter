import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../models/coach_link_data.dart';
import '../models/equipo.dart';
import '../models/estadisticas_entrenador_data.dart';
import '../models/historial_sesion_data.dart';
import '../models/my_level_data.dart';
import '../models/my_matches_data.dart';
import '../models/my_teams_data.dart';
import '../models/notification_data.dart';
import '../models/routine_data.dart';
import '../models/schedule_data.dart';
import '../models/content_data.dart';
import '../models/dashboard_data.dart';
import '../models/device_data.dart';
import '../models/preferences_data.dart';
import '../models/profile_data.dart';
import '../models/progreso_atleta_data.dart';
import '../models/registro_rutina_data.dart';
import '../models/reporte_entrenador_data.dart';
import '../models/rutina_entrenador_data.dart';
import '../models/sesion_analisis_payload.dart';
import '../models/usuario_progreso_data.dart';
import '../widgets/entrenador/dashboard/dashboard_models.dart';
import '../widgets/entrenador/gestion/gestion_athlete.dart';
import '../widgets/entrenador/perfil/perfil_model.dart';
import '../screens/login_screen.dart';
import '../theme/app_theme.dart';

/// Excepción estructurada para errores de la API (equivalente a `ErrorApi` / `ApiError` en Next).
class ApiException implements Exception {
  /// Código HTTP de la respuesta, o `0` cuando no hubo conexión con el servidor.
  final int statusCode;

  /// Mensaje legible (extraído de `detail` del backend o mensaje por defecto).
  final String message;

  /// Cuerpo completo decodificado de la respuesta (por ejemplo errores por campo).
  final dynamic data;

  const ApiException({
    required this.statusCode,
    required this.message,
    this.data,
  });

  bool get isNoConnection => statusCode == 0;
  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isRateLimited => statusCode == 429;
  bool get isInvalidCredentials =>
      statusCode == 400 || statusCode == 401 || statusCode == 403;

  @override
  String toString() => message;
}

class ApiService {
  /// Permite sobreescribir la URL base al compilar/ejecutar:
  /// `flutter run --dart-define=API_URL=http://192.168.1.50:8000/api`
  static const String _envBaseUrl = String.fromEnvironment('API_URL');

  /// Permite sobreescribir la URL del microservicio de Chat IA:
  /// `flutter run --dart-define=AI_API_URL=http://192.168.1.50:8010`
  static const String _envAiBaseUrl = String.fromEnvironment(
    'AI_API_URL',
    defaultValue: '',
  );

  /// URL base:
  /// - Si se pasa `--dart-define=API_URL=...`, usa ese valor.
  /// - En Android (emulador): `http://10.0.2.2:8000/api`
  /// - En Web / Windows / iOS Simulator: `http://127.0.0.1:8000/api`
  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) {
      return _envBaseUrl.endsWith('/')
          ? _envBaseUrl.substring(0, _envBaseUrl.length - 1)
          : _envBaseUrl;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }
    return 'http://127.0.0.1:8000/api';
  }

  /// URL base del servicio de Chat IA (`:8010` en Next `src/app/services/api.js`):
  /// - Si se pasa `--dart-define=AI_API_URL=...`, usa ese valor.
  /// - En Android (emulador): `http://10.0.2.2:8010`
  /// - En Web / Windows / iOS Simulator: `http://127.0.0.1:8010`
  static String get aiBaseUrl {
    if (_envAiBaseUrl.isNotEmpty) {
      return _envAiBaseUrl.endsWith('/')
          ? _envAiBaseUrl.substring(0, _envAiBaseUrl.length - 1)
          : _envAiBaseUrl;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8010';
    }
    return 'http://127.0.0.1:8010';
  }

  /// Key global de navegación para redirigir al Login cuando vence el JWT (401).
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'access';
  static const _userKey = 'usuario';
  static const _timeout = Duration(seconds: 15);
  static bool _isHandlingUnauthorized = false;

  // ---------- Sesión segura (JWT + Usuario) ----------

  static Future<String?> getToken() => _storage.read(key: _tokenKey);

  static Future<void> saveToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  static Future<void> saveUsuario(Map<String, dynamic> usuario) =>
      _storage.write(key: _userKey, value: jsonEncode(usuario));

  static Future<Map<String, dynamic>?> getUsuario() async {
    final raw = await _storage.read(key: _userKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map ? Map<String, dynamic>.from(decoded) : null;
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveSession(Map<String, dynamic> data) async {
    final access = data['access']?.toString();
    if (access != null && access.isNotEmpty) {
      await saveToken(access);
    }
    final usuario = data['usuario'];
    if (usuario is Map) {
      await saveUsuario(Map<String, dynamic>.from(usuario));
    }
  }

  /// Actualiza parcialmente el mapa `usuario` guardado en `flutter_secure_storage`
  /// para que el Dashboard y el Drawer reflejen cambios de nombre, email o foto.
  static Future<void> updateStoredUsuario(Map<String, dynamic> partial) async {
    final current = await getUsuario() ?? <String, dynamic>{};
    current.addAll(partial);
    await saveUsuario(current);
  }

  static Future<void> logout() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userKey);
  }

  // ---------- Cabeceras y manejo de respuestas ----------

  static Future<Map<String, String>> _headers({bool includeAuth = true}) async {
    final token = includeAuth ? await getToken() : null;
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json; charset=UTF-8',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  static dynamic _decodeBody(http.Response r) {
    if (r.statusCode == 204 || r.bodyBytes.isEmpty) return null;
    final text = utf8.decode(r.bodyBytes);
    if (text.trim().isEmpty) return null;
    try {
      return jsonDecode(text);
    } catch (_) {
      return text;
    }
  }

  static String _extractErrorMessage(int statusCode, dynamic body) {
    if (body is Map) {
      if (body['detail'] != null && body['detail'].toString().isNotEmpty) {
        return body['detail'].toString();
      }
      if (body['non_field_errors'] is List &&
          (body['non_field_errors'] as List).isNotEmpty) {
        return (body['non_field_errors'] as List).first.toString();
      }
      for (final entry in body.entries) {
        final val = entry.value;
        if (val is List && val.isNotEmpty) {
          return val.first.toString();
        }
        if (val is String && val.isNotEmpty) {
          return val;
        }
      }
    }
    if (body is String && body.isNotEmpty && !body.trimLeft().startsWith('<')) {
      return body;
    }
    if (statusCode == 413) {
      return 'La imagen no puede superar 2 MB.';
    }
    if (statusCode == 429) {
      return 'Demasiados intentos. Espera un minuto.';
    }
    if (statusCode == 401) {
      return 'Sesión expirada o credenciales inválidas.';
    }
    if (statusCode == 403) {
      return 'No tienes permiso para realizar esta acción.';
    }
    return 'Error del servidor (código $statusCode).';
  }

  static Future<dynamic> _handleResponse(
    http.Response r, {
    required bool hadAuthToken,
  }) async {
    final body = _decodeBody(r);
    if (r.statusCode >= 200 && r.statusCode < 300) {
      return body;
    }

    // Si la petición llevaba un JWT y el backend responde 401 (token vencido o sesión cerrada),
    // limpiamos el almacenamiento seguro y redirigimos al Login una sola vez.
    if (r.statusCode == 401 && hadAuthToken && !_isHandlingUnauthorized) {
      final storedToken = await getToken();
      if (storedToken != null && storedToken.isNotEmpty) {
        _isHandlingUnauthorized = true;
        try {
          await logout();
          final navState = navigatorKey.currentState;
          final ctx = navigatorKey.currentContext;
          if (ctx != null && ctx.mounted) {
            showAppToast(
              ctx,
              'Tu sesión ha expirado. Inicia sesión nuevamente.',
              type: 'error',
            );
          }
          navState?.pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const LoginScreen()),
            (route) => false,
          );
        } finally {
          _isHandlingUnauthorized = false;
        }
      }
    }

    throw ApiException(
      statusCode: r.statusCode,
      message: _extractErrorMessage(r.statusCode, body),
      data: body,
    );
  }

  Future<dynamic> _sendRequest(
    Future<http.Response> Function(Map<String, String> headers) requestFn, {
    bool includeAuth = true,
  }) async {
    final headers = await _headers(includeAuth: includeAuth);
    final hadAuthToken = headers.containsKey('Authorization');

    try {
      final response = await requestFn(headers).timeout(_timeout);
      return await _handleResponse(response, hadAuthToken: hadAuthToken);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        statusCode: 0,
        message:
            'Tiempo de espera agotado al conectar con el servidor. Verifica que esté encendido.',
      );
    } on SocketException {
      throw const ApiException(
        statusCode: 0,
        message:
            'No se pudo conectar con el servidor. Revisa tu conexión y que el servidor esté encendido.',
      );
    } on http.ClientException {
      throw const ApiException(
        statusCode: 0,
        message:
            'No se pudo conectar con el servidor. Revisa que esté encendido y accesible.',
      );
    } catch (_) {
      throw const ApiException(
        statusCode: 0,
        message: 'No se pudo conectar con el servidor.',
      );
    }
  }

  // ---------- Métodos HTTP genéricos (con o sin "/" según el endpoint) ----------

  Future<dynamic> get(String path, {bool includeAuth = true}) => _sendRequest(
        (headers) => http.get(Uri.parse('$baseUrl$path'), headers: headers),
        includeAuth: includeAuth,
      );

  Future<dynamic> post(
    String path,
    Map<String, dynamic> body, {
    bool includeAuth = true,
  }) =>
      _sendRequest(
        (headers) => http.post(
          Uri.parse('$baseUrl$path'),
          headers: headers,
          body: jsonEncode(body),
        ),
        includeAuth: includeAuth,
      );

  Future<dynamic> put(
    String path,
    Map<String, dynamic> body, {
    bool includeAuth = true,
  }) =>
      _sendRequest(
        (headers) => http.put(
          Uri.parse('$baseUrl$path'),
          headers: headers,
          body: jsonEncode(body),
        ),
        includeAuth: includeAuth,
      );

  Future<dynamic> patch(
    String path,
    Map<String, dynamic> body, {
    bool includeAuth = true,
  }) =>
      _sendRequest(
        (headers) => http.patch(
          Uri.parse('$baseUrl$path'),
          headers: headers,
          body: jsonEncode(body),
        ),
        includeAuth: includeAuth,
      );

  Future<dynamic> delete(String path, {bool includeAuth = true}) =>
      _sendRequest(
        (headers) => http.delete(Uri.parse('$baseUrl$path'), headers: headers),
        includeAuth: includeAuth,
      );

  // ---------- Compatibilidad con métodos anteriores ----------

  Future<List<dynamic>> obtenerRegistros(String endpoint) async =>
      (await get('/$endpoint/')) as List<dynamic>;

  Future<bool> crearRegistro(
    String endpoint,
    Map<String, dynamic> datos,
  ) async {
    await post('/$endpoint/', datos);
    return true;
  }

  // ---------- Auth ----------

  /// Inicia sesión contra `POST /api/auth/login` (sin barra final),
  /// guarda `access` y `usuario` en `flutter_secure_storage` y devuelve el mapa `usuario`.
  Future<Map<String, dynamic>> login(String email, String password) async {
    final data = await post(
      '/auth/login',
      {
        'email': email.trim(),
        'password': password,
      },
      includeAuth: false,
    );
    final map = Map<String, dynamic>.from(data as Map);
    await saveSession(map);
    return Map<String, dynamic>.from((map['usuario'] as Map?) ?? const {});
  }

  /// Obtiene el resumen del usuario actual desde `GET /api/auth/me`.
  Future<Map<String, dynamic>> me() async {
    final data = await get('/auth/me');
    final usuario = Map<String, dynamic>.from(data as Map);
    await saveUsuario(usuario);
    return usuario;
  }

  /// Registra un nuevo atleta contra `POST /api/auth/registro`,
  /// guarda la sesión y devuelve el mapa `usuario`.
  Future<Map<String, dynamic>> registro(
    String nombre,
    String apellido,
    String email,
    String password,
  ) async {
    final data = await post(
      '/auth/registro',
      {
        'nombre': nombre.trim(),
        'apellido': apellido.trim(),
        'email': email.trim(),
        'password': password,
      },
      includeAuth: false,
    );
    final map = Map<String, dynamic>.from(data as Map);
    await saveSession(map);
    return Map<String, dynamic>.from((map['usuario'] as Map?) ?? const {});
  }

  /// Preparado para inicio de sesión con Google (`POST /api/auth/google`).
  Future<Map<String, dynamic>> loginWithGoogle(String credential) async {
    final data = await post(
      '/auth/google',
      {'credential': credential},
      includeAuth: false,
    );
    final map = Map<String, dynamic>.from(data as Map);
    await saveSession(map);
    return Map<String, dynamic>.from((map['usuario'] as Map?) ?? const {});
  }

  /// Solicita el enlace de recuperación de contraseña (`POST /api/auth/recuperar`).
  /// El backend responde siempre 200 con `{ "mensaje": "..." }` exista o no la cuenta.
  Future<String> recuperarPassword(String email) async {
    final data = await post(
      '/auth/recuperar',
      {'email': email.trim().toLowerCase()},
      includeAuth: false,
    );
    if (data is Map && data['mensaje'] != null) {
      return data['mensaje'].toString();
    }
    return 'Si el correo está registrado, te enviamos un enlace para restablecer tu contraseña.';
  }

  /// Restablece la contraseña usando el token enviado por correo (`POST /api/auth/restablecer`).
  Future<String> restablecerPassword({
    required String token,
    required String passwordNueva,
  }) async {
    final data = await post(
      '/auth/restablecer',
      {
        'token': token.trim(),
        'password_nueva': passwordNueva,
      },
      includeAuth: false,
    );
    if (data is Map && data['mensaje'] != null) {
      return data['mensaje'].toString();
    }
    return 'Contraseña actualizada. Ya puedes iniciar sesión.';
  }

  /// Cierra la sesión en el servidor (`/api/usuario/dispositivos/cerrar-actual/`)
  /// y limpia el almacenamiento seguro local.
  Future<void> cerrarSesionCompleta() async {
    final token = await getToken();
    await logout();
    if (token != null && token.isNotEmpty) {
      try {
        await http
            .post(
              Uri.parse('$baseUrl/usuario/dispositivos/cerrar-actual/'),
              headers: {
                'Accept': 'application/json',
                'Content-Type': 'application/json; charset=UTF-8',
                'Authorization': 'Bearer $token',
              },
              body: '{}',
            )
            .timeout(_timeout);
      } catch (_) {
        // Si el token ya venció o no hay red, ya se limpió localmente.
      }
    }
  }

  // ---------- Perfil y Dashboard de Usuario ----------

  Future<Map<String, dynamic>> perfil() async =>
      Map<String, dynamic>.from(await get('/usuario/perfil/') as Map);

  /// Obtiene los datos del perfil (`GET /api/usuario/perfil/`) y sincroniza la sesión local.
  Future<ProfileData> obtenerPerfil() async {
    final raw = Map<String, dynamic>.from(await get('/usuario/perfil/') as Map);
    final data = ProfileData.fromJson(raw);
    await updateStoredUsuario({
      'nombre': data.nombre,
      'apellido': data.apellido,
      'email': data.email,
      'nivel': data.nivel,
      'foto_url': data.fotoUrl,
    });
    return data;
  }

  /// Actualiza el perfil (`PUT /api/usuario/perfil/`) enviando solo los campos modificados.
  Future<ProfileData> actualizarPerfil(Map<String, dynamic> cambios) async {
    final raw = Map<String, dynamic>.from(
      await put('/usuario/perfil/', cambios) as Map,
    );
    final data = ProfileData.fromJson(raw);
    await updateStoredUsuario({
      'nombre': data.nombre,
      'apellido': data.apellido,
      'email': data.email,
      'nivel': data.nivel,
      'foto_url': data.fotoUrl,
    });
    return data;
  }

  /// Cambia la contraseña (`PUT /api/usuario/perfil/password/`).
  Future<String> cambiarPasswordPerfil({
    required String passwordActual,
    required String passwordNueva,
  }) async {
    final data = await put('/usuario/perfil/password/', {
      'password_actual': passwordActual,
      'password_nueva': passwordNueva,
    });
    if (data is Map && data['mensaje'] != null) {
      return data['mensaje'].toString();
    }
    return 'Contraseña actualizada.';
  }

  /// Sube la foto de perfil (`POST /api/usuario/perfil/foto/`) vía `multipart/form-data` (campo `"foto"`).
  Future<String?> subirFotoPerfil({
    required Uint8List bytes,
    required String filename,
  }) async {
    return _sendRequest((headers) async {
      final uri = Uri.parse('$baseUrl/usuario/perfil/foto/');
      final req = http.MultipartRequest('POST', uri);
      if (headers['Authorization'] != null) {
        req.headers['Authorization'] = headers['Authorization']!;
      }
      req.headers['Accept'] = 'application/json';
      req.files.add(
        http.MultipartFile.fromBytes('foto', bytes, filename: filename),
      );
      final streamed = await req.send();
      return http.Response.fromStream(streamed);
    }).then((body) async {
      final fotoUrl = (body is Map) ? body['foto_url']?.toString() : null;
      await updateStoredUsuario({'foto_url': fotoUrl});
      return fotoUrl;
    });
  }

  /// Quita la foto de perfil (`DELETE /api/usuario/perfil/foto/`).
  Future<void> eliminarFotoPerfil() async {
    await delete('/usuario/perfil/foto/');
    await updateStoredUsuario({'foto_url': null});
  }

  /// Obtiene las preferencias del usuario (`GET /api/usuario/configuracion/`).
  Future<PreferencesData> obtenerConfiguracion() async {
    final raw = Map<String, dynamic>.from(
      await get('/usuario/configuracion/') as Map,
    );
    return PreferencesData.fromJson(raw);
  }

  /// Guarda las preferencias del usuario (`PUT /api/usuario/configuracion/`).
  Future<PreferencesData> actualizarConfiguracion(PreferencesData prefs) async {
    final raw = Map<String, dynamic>.from(
      await put('/usuario/configuracion/', prefs.toJson()) as Map,
    );
    return PreferencesData.fromJson(raw);
  }

  // ---------- Dispositivos conectados (/api/usuario/dispositivos/) ----------

  /// Lista los dispositivos con sesión activa (`GET /api/usuario/dispositivos/`).
  Future<List<ConnectedDevice>> listarDispositivos() async {
    final raw = await get('/usuario/dispositivos/');
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((m) => ConnectedDevice.fromJson(Map<String, dynamic>.from(m)))
        .toList();
  }

  /// Cierra la sesión de otro dispositivo (`DELETE /api/usuario/dispositivos/<id>/`).
  Future<void> cerrarDispositivo(int id) async {
    await delete('/usuario/dispositivos/$id/');
  }

  /// Cierra todas las sesiones excepto la del dispositivo actual
  /// (`POST /api/usuario/dispositivos/cerrar-otros/`) y devuelve la cantidad `cerrados`.
  Future<int> cerrarOtrosDispositivos() async {
    final raw = await post('/usuario/dispositivos/cerrar-otros/', const {});
    if (raw is Map && raw['cerrados'] is num) {
      return (raw['cerrados'] as num).toInt();
    }
    return 0;
  }

  /// Obtiene los datos principales del dashboard del atleta (`GET /api/usuario/dashboard/`).
  Future<DashboardResponse> dashboardUsuario() async {
    final data = await get('/usuario/dashboard/');
    return DashboardResponse.fromJson(Map<String, dynamic>.from(data as Map));
  }

  /// Obtiene el progreso completo del deportista (`GET /api/ia/progreso?tz=...`).
  /// `tz` equivale a `new Date().getTimezoneOffset()` en JS (minutos de desfase UTC -> local).
  Future<ProgresoAtletaResponse> progresoAtleta({int? tzOffsetMinutes}) async {
    final tz = tzOffsetMinutes ?? -DateTime.now().timeZoneOffset.inMinutes;
    final data = await get('/ia/progreso?tz=$tz');
    return ProgresoAtletaResponse.fromJson(
      Map<String, dynamic>.from(data as Map),
    );
  }

  /// Obtiene el progreso y estadísticas del atleta (`GET /api/usuario/progreso/?periodo=...`).
  Future<UsuarioProgresoResponse> usuarioProgreso({
    String periodo = 'Últimos 30 días',
  }) async {
    final encoded = Uri.encodeQueryComponent(periodo);
    final data = await get('/usuario/progreso/?periodo=$encoded');
    return UsuarioProgresoResponse.fromJson(
      Map<String, dynamic>.from(data as Map),
    );
  }

  /// Lista sesiones de análisis IA por técnica (`GET /api/ia/analisis/sesiones`).
  Future<List<HistorialSesionResumen>> listarSesionesAnalisis({
    required String tecnica,
    int limite = 50,
    int desplazamiento = 0,
  }) async {
    final t = Uri.encodeQueryComponent(tecnica);
    final raw = await get(
      '/ia/analisis/sesiones?tecnica=$t&limite=$limite&desplazamiento=$desplazamiento',
    );
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map(
          (m) =>
              HistorialSesionResumen.fromJson(Map<String, dynamic>.from(m)),
        )
        .toList();
  }

  /// Lista todas las sesiones de análisis del atleta en todas las técnicas
  /// (`remate`, `saque`, `recepcion`, `bloqueo`, `pase`) ordenadas por fecha descendente.
  Future<List<HistorialSesionResumen>> listarTodasSesionesAnalisis({
    int limitePorTecnica = 50,
  }) async {
    const tecnicas = ['remate', 'saque', 'recepcion', 'bloqueo', 'pase'];
    final listas = await Future.wait(
      tecnicas.map(
        (t) => listarSesionesAnalisis(tecnica: t, limite: limitePorTecnica),
      ),
    );
    final todas = listas.expand((l) => l).toList()
      ..sort((a, b) => b.creadoEn.compareTo(a.creadoEn));
    return todas;
  }

  /// Obtiene el detalle completo de una sesión (`GET /api/ia/analisis/sesiones/<id>`).
  Future<HistorialSesionDetalle> detalleSesionAnalisis(int sesionId) async {
    final raw = await get('/ia/analisis/sesiones/$sesionId');
    return HistorialSesionDetalle.fromJson(
      Map<String, dynamic>.from(raw as Map),
    );
  }

  /// Guarda una sesión de análisis IA (`POST /api/ia/analisis/sesiones`).
  /// Si el JWT expiró (401), redirige a `LoginScreen` automáticamente.
  /// En 400/403/404/429 propaga `ApiException` con el `detail` exacto del backend.
  Future<Map<String, dynamic>> guardarSesionAnalisis(
    SesionAnalisisPayload payload,
  ) async {
    final raw = await post('/ia/analisis/sesiones', payload.toJson());
    if (raw is Map) {
      return Map<String, dynamic>.from(raw);
    }
    return const <String, dynamic>{};
  }

  /// Elimina una sesión de análisis (`DELETE /api/ia/analisis/sesiones/<id>`).
  Future<void> eliminarSesionAnalisis(int sesionId) async {
    await delete('/ia/analisis/sesiones/$sesionId');
  }

  /// Obtiene el contador de avisos/notificaciones sin leer (`GET /api/ia/avisos/contador`).
  Future<AvisosContadorResponse> contadorAvisos({bool todas = true}) async {
    final query = todas ? '?todas=1' : '';
    final data = await get('/ia/avisos/contador$query');
    if (data is Map) {
      return AvisosContadorResponse.fromJson(Map<String, dynamic>.from(data));
    }
    return const AvisosContadorResponse(noLeidas: 0);
  }

  /// Lista las notificaciones/avisos del usuario (`GET /api/ia/avisos`).
  Future<AvisosListResponse> listarAvisos({
    int limite = 100,
    bool todas = true,
    bool soloNoLeidas = false,
  }) async {
    final params = <String>[
      'limite=$limite',
      if (soloNoLeidas) 'soloNoLeidas=1',
      if (todas) 'todas=1',
    ];
    final data = await get('/ia/avisos?${params.join('&')}');
    if (data is Map) {
      return AvisosListResponse.fromJson(Map<String, dynamic>.from(data));
    }
    return const AvisosListResponse();
  }

  /// Marca un aviso como leído (`POST /api/ia/avisos/<id>/leida`).
  Future<int> marcarAvisoLeida(int id, {bool todas = true}) async {
    final query = todas ? '?todas=1' : '';
    final data = await post('/ia/avisos/$id/leida$query', const <String, dynamic>{});
    if (data is Map && data['noLeidas'] != null) {
      return int.tryParse(data['noLeidas'].toString()) ?? 0;
    }
    return 0;
  }

  /// Marca todos los avisos como leídos (`POST /api/ia/avisos/leer-todas`).
  Future<void> marcarTodosLosAvisosLeidos({bool todas = true}) async {
    final query = todas ? '?todas=1' : '';
    await post('/ia/avisos/leer-todas$query', const <String, dynamic>{});
  }

  /// Elimina un aviso (`DELETE /api/ia/avisos/<id>`).
  Future<void> eliminarAviso(int id) async {
    await delete('/ia/avisos/$id');
  }

  /// Elimina todos los avisos del usuario (`DELETE /api/ia/avisos`).
  Future<void> eliminarTodosLosAvisos({bool todas = true}) async {
    final query = todas ? '?todas=1' : '';
    await delete('/ia/avisos$query');
  }

  // ---------- Contenido Educativo ----------

  /// Obtiene el catálogo de videos educativos (`GET /api/usuario/contenido/`).
  /// Acepta opcionalmente `categoria` (`saque`, `recepcion`, `bloqueo`, `pose`, `preparacion`).
  Future<List<ContentVideo>> obtenerContenidos({String? categoria}) async {
    final cat = categoria?.trim();
    final query = (cat != null && cat.isNotEmpty && cat != 'all')
        ? '?categoria=${Uri.encodeQueryComponent(cat)}'
        : '';
    final data = await get('/usuario/contenido/$query');
    final List<dynamic> rawList;
    if (data is List) {
      rawList = data;
    } else if (data is Map) {
      rawList = (data['results'] ??
              data['items'] ??
              data['contenido'] ??
              const <dynamic>[])
          as List<dynamic>;
    } else {
      rawList = const <dynamic>[];
    }
    return rawList
        .whereType<Map>()
        .map((item) => ContentVideo.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  /// Obtiene el detalle de un video educativo (`GET /api/usuario/contenido/<id>/`).
  Future<ContentVideo> obtenerContenidoDetalle(int id) async {
    final data = await get('/usuario/contenido/$id/');
    return ContentVideo.fromJson(Map<String, dynamic>.from(data as Map));
  }

  // ---------- Mi Entrenador (Vínculos Atleta-Entrenador) ----------

  /// Obtiene el vínculo vigente del atleta o su último rechazo (`GET /api/ia/vinculos/mi-entrenador`).
  Future<MyCoachResponse> miEntrenador() async {
    final data = await get('/ia/vinculos/mi-entrenador');
    if (data is Map) {
      return MyCoachResponse.fromJson(Map<String, dynamic>.from(data));
    }
    return const MyCoachResponse();
  }

  /// Lista los entrenadores activos disponibles (`GET /api/ia/vinculos/entrenadores`).
  Future<List<CoachPerson>> listarEntrenadores({String? q}) async {
    final query = (q != null && q.trim().isNotEmpty)
        ? '?q=${Uri.encodeQueryComponent(q.trim())}'
        : '';
    final data = await get('/ia/vinculos/entrenadores$query');
    if (data is List) {
      return data
          .whereType<Map>()
          .map((item) => CoachPerson.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }
    return const <CoachPerson>[];
  }

  /// Envía una solicitud de vinculación a un entrenador (`POST /api/ia/vinculos/solicitudes`).
  Future<int?> solicitarEntrenador(int entrenadorId) async {
    final data = await post(
      '/ia/vinculos/solicitudes',
      {'entrenadorId': entrenadorId},
    );
    if (data is Map && data['id'] != null) {
      return int.tryParse(data['id'].toString());
    }
    return null;
  }

  /// Cancela una solicitud pendiente o finaliza el vínculo activo (`DELETE /api/ia/vinculos/mi-entrenador`).
  Future<void> cancelarOSalirEntrenador() async {
    await delete('/ia/vinculos/mi-entrenador');
  }

  // ---------- Mis Equipos (Deportista) ----------

  /// Lista los equipos activos del deportista (`GET /api/ia/mis-equipos`).
  Future<List<MyTeam>> misEquipos() async {
    final data = await get('/ia/mis-equipos');
    if (data is List) {
      return data
          .whereType<Map>()
          .map((item) => MyTeam.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }
    return const <MyTeam>[];
  }

  /// Lista las invitaciones pendientes dirigidas al correo del usuario (`GET /api/ia/invitaciones/mias`).
  Future<List<TeamInvitation>> misInvitaciones() async {
    final data = await get('/ia/invitaciones/mias');
    if (data is List) {
      return data
          .whereType<Map>()
          .map((item) =>
              TeamInvitation.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }
    return const <TeamInvitation>[];
  }

  /// Acepta o rechaza una invitación pendiente (`POST /api/ia/invitaciones/<id>/<accion>`).
  Future<InvitationActionResult> responderInvitacion(
    int invitacionId,
    String accion,
  ) async {
    final data = await post(
      '/ia/invitaciones/$invitacionId/$accion',
      const <String, dynamic>{},
    );
    if (data is Map) {
      return InvitationActionResult.fromJson(Map<String, dynamic>.from(data));
    }
    return InvitationActionResult(
      estado: accion == 'aceptar' ? 'aceptada' : 'rechazada',
      equipoId: 0,
      equipo: '',
      tipo: 'deportista',
    );
  }

  // ---------- Horario (Agenda del deportista) ----------

  /// Obtiene la agenda del deportista en un rango de fechas (`GET /api/ia/mi-horario`).
  Future<List<ScheduleEvent>> miHorario({
    required String desde,
    required String hasta,
  }) async {
    final query =
        '?desde=${Uri.encodeQueryComponent(desde)}&hasta=${Uri.encodeQueryComponent(hasta)}';
    final data = await get('/ia/mi-horario$query');
    if (data is List) {
      return data
          .whereType<Map>()
          .map((item) => ScheduleEvent.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }
    return const <ScheduleEvent>[];
  }

  // ---------- Mis Partidos (Deportista) ----------

  /// Obtiene los partidos jugados del atleta y su acumulado (`GET /api/ia/mis-partidos`).
  Future<MyMatchesResponse> misPartidos() async {
    final data = await get('/ia/mis-partidos');
    if (data is Map) {
      return MyMatchesResponse.fromJson(Map<String, dynamic>.from(data));
    }
    return const MyMatchesResponse();
  }

  // ---------- Mis Rutinas (Deportista) ----------

  /// Lista las rutinas asignadas al atleta (`GET /api/usuario/rutinas/`).
  Future<List<RoutineSummary>> listarRutinas() async {
    final data = await get('/usuario/rutinas/');
    if (data is List) {
      return data
          .whereType<Map>()
          .map(
            (item) => RoutineSummary.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    }
    return const <RoutineSummary>[];
  }

  /// Obtiene el detalle de una rutina con sus ejercicios (`GET /api/usuario/rutinas/<id>/`).
  Future<RoutineDetail> detalleRutina(int rutinaId) async {
    final data = await get('/usuario/rutinas/$rutinaId/');
    if (data is Map) {
      return RoutineDetail.fromJson(Map<String, dynamic>.from(data));
    }
    throw ApiException(
      statusCode: 0,
      message: 'No se pudo leer el detalle de la rutina.',
    );
  }

  /// Marca o desmarca un ejercicio como completado (`PUT /api/usuario/rutinas/<id>/ejercicios/<eid>/completar/`).
  Future<ToggleExerciseResult> completarEjercicio({
    required int rutinaId,
    required int ejercicioId,
    required bool completado,
  }) async {
    final data = await put(
      '/usuario/rutinas/$rutinaId/ejercicios/$ejercicioId/completar/',
      {'completado': completado},
    );
    if (data is Map) {
      return ToggleExerciseResult.fromJson(Map<String, dynamic>.from(data));
    }
    throw ApiException(
      statusCode: 0,
      message: 'Respuesta inesperada al actualizar el ejercicio.',
    );
  }

  // ---------- Mi Nivel (Deportista) ----------

  /// Obtiene el nivel actual, criterios de avance, revisiones e historial (`GET /api/ia/mi-nivel`).
  Future<MyLevelResponse> miNivel() async {
    final tzOffset = -DateTime.now().timeZoneOffset.inMinutes;
    final data = await get('/ia/mi-nivel?tz=$tzOffset');
    if (data is Map) {
      return MyLevelResponse.fromJson(Map<String, dynamic>.from(data));
    }
    return const MyLevelResponse();
  }

  // ---------- Panel de Entrenador ----------

  /// Obtiene el resumen del dashboard del entrenador (`GET /api/panel/dashboard`, sin barra final).
  Future<EntrenadorDashboardData> dashboardEntrenador() async {
    final data = await get('/panel/dashboard');
    if (data is Map) {
      return EntrenadorDashboardData.fromJson(Map<String, dynamic>.from(data));
    }
    throw const ApiException(
      statusCode: 0,
      message: 'No se pudo cargar el resumen del dashboard.',
    );
  }

  /// Crea una nueva sesión en el horario del entrenador (`POST /api/panel/horarios`, sin barra final).
  Future<Map<String, dynamic>> crearHorarioEntrenador({
    required String titulo,
    required String tipoEvento,
    required String fecha,
    required String horaInicio,
    required String horaFin,
    String? ubicacion,
    String? notas,
    String estado = 'programado',
  }) async {
    final data = await post('/panel/horarios', {
      'titulo': titulo.trim(),
      'tipo_evento': tipoEvento,
      'fecha': fecha,
      'hora_inicio': horaInicio,
      'hora_fin': horaFin,
      'ubicacion': (ubicacion != null && ubicacion.trim().isNotEmpty)
          ? ubicacion.trim()
          : null,
      'notas': (notas != null && notas.trim().isNotEmpty) ? notas.trim() : null,
      'estado': estado,
    });
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    return const <String, dynamic>{};
  }

  /// Obtiene el perfil del entrenador (`GET /api/panel/perfil`, sin barra final)
  /// y sincroniza `usuario` en `flutter_secure_storage`.
  Future<EntrenadorPerfilData> obtenerPerfilEntrenador() async {
    final data = await get('/panel/perfil');
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      final perfil = EntrenadorPerfilData.fromJson(map);
      await updateStoredUsuario({
        'nombre': perfil.nombre,
        'apellido': perfil.apellido,
        'email': perfil.email,
        'nivel': perfil.nivel,
        'foto_url': perfil.fotoUrl,
      });
      return perfil;
    }
    throw const ApiException(
      statusCode: 0,
      message: 'No se pudo cargar la información del perfil',
    );
  }

  /// Actualiza el perfil del entrenador (`PATCH /api/panel/perfil`, sin barra final)
  /// y sincroniza `usuario` en `flutter_secure_storage`.
  Future<EntrenadorPerfilData> actualizarPerfilEntrenador(
    Map<String, dynamic> cambios,
  ) async {
    final data = await patch('/panel/perfil', cambios);
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      final perfil = EntrenadorPerfilData.fromJson(map);
      await updateStoredUsuario({
        'nombre': perfil.nombre,
        'apellido': perfil.apellido,
        'email': perfil.email,
        'nivel': perfil.nivel,
        'foto_url': perfil.fotoUrl,
      });
      return perfil;
    }
    throw const ApiException(
      statusCode: 0,
      message: 'Error al actualizar el perfil',
    );
  }

  // ---------- Deportistas del Entrenador (/api/ia/vinculos/...) ----------

  /// Lista los deportistas con vínculo aceptado (`GET /api/ia/vinculos/deportistas`).
  Future<List<EntrenadorDeportista>> listarDeportistasEntrenador({
    String? q,
  }) async {
    final query = (q != null && q.trim().isNotEmpty)
        ? '?q=${Uri.encodeQueryComponent(q.trim())}'
        : '';
    final data = await get('/ia/vinculos/deportistas$query');
    if (data is List) {
      return data
          .whereType<Map>()
          .map(
            (m) => EntrenadorDeportista.fromJson(
              Map<String, dynamic>.from(m),
            ),
          )
          .toList();
    }
    return const <EntrenadorDeportista>[];
  }

  /// Lista las solicitudes pendientes recibidas por el entrenador
  /// (`GET /api/ia/vinculos/solicitudes-recibidas`).
  Future<List<EntrenadorDeportista>> listarSolicitudesEntrenador() async {
    final data = await get('/ia/vinculos/solicitudes-recibidas');
    if (data is List) {
      return data
          .whereType<Map>()
          .map(
            (m) => EntrenadorDeportista.fromJson(
              Map<String, dynamic>.from(m),
            ),
          )
          .toList();
    }
    return const <EntrenadorDeportista>[];
  }

  /// Acepta o rechaza una solicitud pendiente (`POST /api/ia/vinculos/solicitudes/<id>/responder`).
  Future<String> responderSolicitudEntrenador(
    int vinculoId,
    String accion,
  ) async {
    final data = await post(
      '/ia/vinculos/solicitudes/$vinculoId/responder',
      {'accion': accion},
    );
    if (data is Map && data['estado'] != null) {
      return data['estado'].toString();
    }
    return accion == 'aceptar' ? 'aceptado' : 'rechazado';
  }

  /// Retira a un deportista de la lista del entrenador (`DELETE /api/ia/vinculos/deportistas/<atletaId>`).
  Future<void> retirarDeportistaEntrenador(int atletaId) async {
    await delete('/ia/vinculos/deportistas/$atletaId');
  }

  /// Obtiene la ficha de un deportista vinculado (`GET /api/ia/vinculos/deportistas/<atletaId>`).
  Future<EntrenadorDeportista> fichaDeportistaEntrenador(int atletaId) async {
    final data = await get('/ia/vinculos/deportistas/$atletaId');
    if (data is Map) {
      return EntrenadorDeportista.fromJson(Map<String, dynamic>.from(data));
    }
    throw const ApiException(
      statusCode: 0,
      message: 'No se pudo cargar la ficha del deportista.',
    );
  }

  /// Lista las sesiones de análisis de IA de un deportista vinculado
  /// (`GET /api/ia/vinculos/deportistas/<atletaId>/sesiones`).
  Future<List<DeportistaSesionResumen>> sesionesDeDeportistaEntrenador(
    int atletaId,
  ) async {
    final data = await get('/ia/vinculos/deportistas/$atletaId/sesiones');
    if (data is List) {
      return data
          .whereType<Map>()
          .map(
            (m) => DeportistaSesionResumen.fromJson(
              Map<String, dynamic>.from(m),
            ),
          )
          .toList();
    }
    return const <DeportistaSesionResumen>[];
  }

  /// Obtiene el detalle de una sesión de IA de un deportista vinculado
  /// (`GET /api/ia/vinculos/deportistas/<atletaId>/sesiones/<sesionId>`).
  Future<DeportistaSesionDetalle> sesionDeDeportistaEntrenador(
    int atletaId,
    int sesionId,
  ) async {
    final data =
        await get('/ia/vinculos/deportistas/$atletaId/sesiones/$sesionId');
    if (data is Map) {
      return DeportistaSesionDetalle.fromJson(Map<String, dynamic>.from(data));
    }
    throw const ApiException(
      statusCode: 0,
      message: 'No se pudo cargar el detalle de la sesión.',
    );
  }

  /// Marca o quita la revisión del entrenador sobre una sesión de IA
  /// (`POST /api/ia/vinculos/deportistas/<atletaId>/sesiones/<sesionId>/revision`).
  Future<DeportistaSesionDetalle> revisarSesionDeportistaEntrenador(
    int atletaId,
    int sesionId,
    bool revisada,
  ) async {
    final data = await post(
      '/ia/vinculos/deportistas/$atletaId/sesiones/$sesionId/revision',
      {'revisada': revisada},
    );
    if (data is Map) {
      return DeportistaSesionDetalle.fromJson(Map<String, dynamic>.from(data));
    }
    throw const ApiException(
      statusCode: 0,
      message: 'No se pudo actualizar la revisión.',
    );
  }

  // ---------- Equipos del Entrenador (/api/ia/equipos/...) ----------

  /// Lista los equipos activos del entrenador (`GET /api/ia/equipos`).
  Future<List<Equipo>> listarEquiposEntrenador() async {
    final data = await get('/ia/equipos');
    final raw = data is List
        ? data
        : (data is Map && data['equipos'] is List ? data['equipos'] as List : null);
    if (raw != null) {
      return raw
          .whereType<Map>()
          .map((m) => Equipo.fromJson(Map<String, dynamic>.from(m)))
          .toList();
    }
    return const <Equipo>[];
  }

  /// Crea un equipo nuevo (`POST /api/ia/equipos`) y devuelve su `id`.
  Future<int> crearEquipoEntrenador({
    required String nombre,
    String? categoria,
    String? temporada,
  }) async {
    final data = await post('/ia/equipos', {
      'nombre': nombre.trim(),
      'categoria': categoria?.trim() ?? '',
      'temporada': temporada?.trim() ?? '',
    });
    if (data is Map && data['id'] != null) {
      return int.tryParse(data['id'].toString()) ?? 0;
    }
    return 0;
  }

  /// Obtiene el detalle completo de un equipo (`GET /api/ia/equipos/<id>`).
  Future<EquipoDetalle> detalleEquipoEntrenador(int equipoId) async {
    final data = await get('/ia/equipos/$equipoId');
    if (data is Map) {
      return EquipoDetalle.fromJson(Map<String, dynamic>.from(data));
    }
    throw const ApiException(
      statusCode: 0,
      message: 'No se pudo cargar el detalle del equipo.',
    );
  }

  /// Edita los datos de un equipo (`PUT /api/ia/equipos/<id>`).
  Future<void> editarEquipoEntrenador(
    int equipoId, {
    required String nombre,
    String? categoria,
    String? temporada,
  }) async {
    await put('/ia/equipos/$equipoId', {
      'nombre': nombre.trim(),
      'categoria': categoria?.trim() ?? '',
      'temporada': temporada?.trim() ?? '',
    });
  }

  /// Archiva un equipo (`DELETE /api/ia/equipos/<id>`, solo propietario).
  Future<void> archivarEquipoEntrenador(int equipoId) async {
    await delete('/ia/equipos/$equipoId');
  }

  /// Envía una invitación por correo para unirse al equipo
  /// (`POST /api/ia/equipos/<id>/invitaciones`, `tipo`: `'deportista'` | `'entrenador'`).
  Future<EquipoInvitacionCreada> invitarMiembroEquipo(
    int equipoId, {
    required String tipo,
    required String email,
  }) async {
    final data = await post('/ia/equipos/$equipoId/invitaciones', {
      'tipo': tipo,
      'email': email.trim(),
    });
    if (data is Map) {
      return EquipoInvitacionCreada.fromJson(Map<String, dynamic>.from(data));
    }
    throw const ApiException(
      statusCode: 0,
      message: 'Respuesta inesperada al crear la invitación.',
    );
  }

  /// Reenvía una invitación pendiente generando un nuevo enlace
  /// (`POST /api/ia/equipos/<id>/invitaciones/<invId>/reenviar`).
  Future<EquipoInvitacionCreada> reenviarInvitacionEquipo(
    int equipoId,
    int invitacionId,
  ) async {
    final data = await post(
      '/ia/equipos/$equipoId/invitaciones/$invitacionId/reenviar',
      const <String, dynamic>{},
    );
    if (data is Map) {
      return EquipoInvitacionCreada.fromJson(Map<String, dynamic>.from(data));
    }
    throw const ApiException(
      statusCode: 0,
      message: 'Respuesta inesperada al reenviar la invitación.',
    );
  }

  /// Revoca (cancela) una invitación pendiente
  /// (`DELETE /api/ia/equipos/<id>/invitaciones/<invId>`).
  Future<void> revocarInvitacionEquipo(int equipoId, int invitacionId) async {
    await delete('/ia/equipos/$equipoId/invitaciones/$invitacionId');
  }

  /// Edita la posición y número de camiseta de un deportista en el equipo
  /// (`PUT /api/ia/equipos/<id>/deportistas/<atletaId>`).
  Future<void> editarDeportistaEquipo(
    int equipoId,
    int atletaId, {
    String? posicion,
    int? numeroCamiseta,
  }) async {
    await put('/ia/equipos/$equipoId/deportistas/$atletaId', {
      'posicion': posicion?.trim() ?? '',
      'numeroCamiseta': numeroCamiseta,
    });
  }

  /// Saca a un deportista del equipo (`DELETE /api/ia/equipos/<id>/deportistas/<atletaId>`).
  Future<void> quitarDeportistaEquipo(int equipoId, int atletaId) async {
    await delete('/ia/equipos/$equipoId/deportistas/$atletaId');
  }

  /// Quita a un co-entrenador del equipo o permite salir si `soyYo`
  /// (`DELETE /api/ia/equipos/<id>/entrenadores/<entrenadorId>`).
  Future<void> quitarEntrenadorEquipo(int equipoId, int entrenadorId) async {
    await delete('/ia/equipos/$equipoId/entrenadores/$entrenadorId');
  }

  // ---------- Horario y Asistencia del Entrenador (/api/ia/horario...) ----------

  /// Lista los eventos del horario del entrenador en un rango `[desde, hasta]` (`AAAA-MM-DD`)
  /// (`GET /api/ia/horario?desde=...&hasta=...`).
  Future<List<CoachScheduleEvent>> listarEventosHorarioEntrenador({
    required String desde,
    required String hasta,
  }) async {
    final q =
        '?desde=${Uri.encodeQueryComponent(desde)}&hasta=${Uri.encodeQueryComponent(hasta)}';
    final data = await get('/ia/horario$q');
    if (data is List) {
      return data
          .whereType<Map>()
          .map((m) => CoachScheduleEvent.fromJson(Map<String, dynamic>.from(m)))
          .toList();
    }
    return const <CoachScheduleEvent>[];
  }

  /// Crea un evento en el horario del entrenador (`POST /api/ia/horario`) y devuelve su `id`.
  Future<int> crearEventoHorarioEntrenador(Map<String, dynamic> datos) async {
    final data = await post('/ia/horario', datos);
    if (data is Map && data['id'] != null) {
      return int.tryParse(data['id'].toString()) ?? 0;
    }
    return 0;
  }

  /// Edita un evento del horario del entrenador (`PUT /api/ia/horario/<id>`).
  Future<void> editarEventoHorarioEntrenador(
    int eventoId,
    Map<String, dynamic> datos,
  ) async {
    await put('/ia/horario/$eventoId', datos);
  }

  /// Elimina un evento del horario del entrenador (`DELETE /api/ia/horario/<id>`).
  Future<void> eliminarEventoHorarioEntrenador(int eventoId) async {
    await delete('/ia/horario/$eventoId');
  }

  /// Obtiene la lista de asistencia de un evento (`GET /api/ia/horario/<id>/asistencia`).
  Future<CoachAttendanceResponse> obtenerAsistenciaHorario(int eventoId) async {
    final data = await get('/ia/horario/$eventoId/asistencia');
    if (data is Map) {
      return CoachAttendanceResponse.fromJson(Map<String, dynamic>.from(data));
    }
    throw const ApiException(
      statusCode: 0,
      message: 'No se pudo cargar la lista de asistencia.',
    );
  }

  /// Guarda los cambios en la lista de asistencia de un evento
  /// (`PUT /api/ia/horario/<id>/asistencia`).
  Future<CoachAttendanceResponse> guardarAsistenciaHorario(
    int eventoId,
    List<Map<String, dynamic>> registros,
  ) async {
    final data = await put(
      '/ia/horario/$eventoId/asistencia',
      {'registros': registros},
    );
    if (data is Map) {
      return CoachAttendanceResponse.fromJson(Map<String, dynamic>.from(data));
    }
    throw const ApiException(
      statusCode: 0,
      message: 'No se pudo guardar la asistencia.',
    );
  }

  // ---------- Partidos del Entrenador (/api/ia/partidos...) ----------

  /// Lista los partidos registrados de los equipos del entrenador y su resumen
  /// (`GET /api/ia/partidos` o `GET /api/ia/partidos?equipo=<id>`).
  Future<CoachMatchesListResponse> listarPartidosEntrenador({
    int? equipoId,
  }) async {
    final suffix = equipoId != null ? '?equipo=$equipoId' : '';
    final data = await get('/ia/partidos$suffix');
    if (data is Map) {
      return CoachMatchesListResponse.fromJson(Map<String, dynamic>.from(data));
    }
    return const CoachMatchesListResponse();
  }

  /// Obtiene el detalle de un partido con estadísticas por jugador y totales
  /// (`GET /api/ia/partidos/<id>`).
  Future<CoachMatchDetail> detallePartidoEntrenador(int partidoId) async {
    final data = await get('/ia/partidos/$partidoId');
    if (data is Map) {
      return CoachMatchDetail.fromJson(Map<String, dynamic>.from(data));
    }
    throw const ApiException(
      statusCode: 0,
      message: 'No se pudo cargar el detalle del partido.',
    );
  }

  /// Obtiene la plantilla de un equipo para el formulario de partido:
  /// deportistas activos y eventos de tipo Competencia sin partido ligado
  /// (`GET /api/ia/partidos/equipo/<equipoId>/plantilla`).
  Future<CoachMatchTemplate> plantillaPartidoEntrenador(int equipoId) async {
    final data = await get('/ia/partidos/equipo/$equipoId/plantilla');
    if (data is Map) {
      return CoachMatchTemplate.fromJson(Map<String, dynamic>.from(data));
    }
    throw const ApiException(
      statusCode: 0,
      message: 'No se pudo cargar la plantilla del equipo.',
    );
  }

  /// Registra un partido nuevo (`POST /api/ia/partidos`) y devuelve su `id`.
  Future<int> crearPartidoEntrenador(Map<String, dynamic> datos) async {
    final data = await post('/ia/partidos', datos);
    if (data is Map && data['id'] != null) {
      return int.tryParse(data['id'].toString()) ?? 0;
    }
    return 0;
  }

  /// Edita un partido existente (`PUT /api/ia/partidos/<id>`).
  Future<CoachMatchDetail> editarPartidoEntrenador(
    int partidoId,
    Map<String, dynamic> datos,
  ) async {
    final data = await put('/ia/partidos/$partidoId', datos);
    if (data is Map) {
      return CoachMatchDetail.fromJson(Map<String, dynamic>.from(data));
    }
    throw const ApiException(
      statusCode: 0,
      message: 'No se pudo actualizar el partido.',
    );
  }

  /// Elimina un partido y sus estadísticas (`DELETE /api/ia/partidos/<id>`).
  Future<void> borrarPartidoEntrenador(int partidoId) async {
    await delete('/ia/partidos/$partidoId');
  }

  // ---------- Estadísticas del Entrenador (/api/ia/estadisticas/entrenador) ----------

  /// Obtiene las estadísticas reales del entrenador para el periodo (`7 | 30 | 90 | 180` días)
  /// y opcionalmente filtradas por un equipo (`GET /api/ia/estadisticas/entrenador`).
  Future<CoachStatsResponse> estadisticasEntrenador({
    int dias = 30,
    int? equipoId,
  }) async {
    final tz = -DateTime.now().timeZoneOffset.inMinutes;
    final eqParam = equipoId != null ? '&equipo=$equipoId' : '';
    final data = await get(
      '/ia/estadisticas/entrenador?dias=$dias&tz=$tz$eqParam',
    );
    if (data is Map) {
      return CoachStatsResponse.fromJson(Map<String, dynamic>.from(data));
    }
    throw const ApiException(
      statusCode: 0,
      message: 'No se pudieron cargar las estadísticas.',
    );
  }

  // ---------- Reportes del Entrenador (/api/ia/reportes/entrenador) ----------

  /// Genera el reporte del entrenador (`GET /api/ia/reportes/entrenador`)
  /// para `tipo` (`individual`, `grupal`, `fechas`), rango `desde`..`hasta` (`YYYY-MM-DD`),
  /// y opcionalmente `atletaId` (obligatorio si `tipo == 'individual'`) o `equipoId`.
  Future<ReporteEntrenadorData> obtenerReporteEntrenador({
    required String tipo,
    required String desde,
    required String hasta,
    int? atletaId,
    int? equipoId,
  }) async {
    final tz = -DateTime.now().timeZoneOffset.inMinutes;
    final params = <String, String>{
      'tipo': tipo,
      'desde': desde,
      'hasta': hasta,
      'tz': '$tz',
      if (atletaId != null) 'atleta': '$atletaId',
      if (equipoId != null) 'equipo': '$equipoId',
    };
    final query = Uri(queryParameters: params).query;
    final data = await get('/ia/reportes/entrenador?$query');
    if (data is Map) {
      return ReporteEntrenadorData.fromJson(Map<String, dynamic>.from(data));
    }
    throw const ApiException(
      statusCode: 0,
      message: 'No se pudo generar el reporte.',
    );
  }

  // ---------- Chat IA (Microservicio :8010) ----------

  // ---------- Rutinas del Entrenador (/api/ia/rutinas/entrenador) ----------

  /// Lista las rutinas asignadas por el entrenador (`GET /api/ia/rutinas/entrenador`).
  Future<List<RutinaEntrenador>> listarRutinasEntrenador() async {
    final data = await get('/ia/rutinas/entrenador');
    if (data is List) {
      return data
          .whereType<Map>()
          .map((m) => RutinaEntrenador.fromJson(Map<String, dynamic>.from(m)))
          .toList();
    }
    return const <RutinaEntrenador>[];
  }

  /// Crea una rutina para uno o varios deportistas (`POST /api/ia/rutinas/entrenador`).
  /// Devuelve la lista de IDs creados (`data['ids']`).
  Future<List<int>> crearRutinasEntrenador(Map<String, dynamic> datos) async {
    final data = await post('/ia/rutinas/entrenador', datos);
    if (data is Map && data['ids'] is List) {
      return (data['ids'] as List)
          .map((e) => e is num ? e.toInt() : int.tryParse(e.toString()) ?? 0)
          .where((id) => id > 0)
          .toList();
    }
    return const <int>[];
  }

  /// Edita una rutina asignada sin avance (`PUT /api/ia/rutinas/entrenador/<id>`).
  Future<void> editarRutinaEntrenador(
    int rutinaId,
    Map<String, dynamic> datos,
  ) async {
    await put('/ia/rutinas/entrenador/$rutinaId', datos);
  }

  /// Elimina una rutina asignada (`DELETE /api/ia/rutinas/entrenador/<id>`).
  Future<void> eliminarRutinaEntrenador(int rutinaId) async {
    await delete('/ia/rutinas/entrenador/$rutinaId');
  }

  // ---------- Registro de Rutinas y Niveles (/api/ia/registro-rutinas, /niveles) ----------

  /// Lista el registro de rutinas completadas por los deportistas del entrenador
  /// (`GET /api/ia/registro-rutinas`).
  Future<RegistroRutinasResponse> registroRutinasEntrenador({
    String estado = 'todas',
    int? atletaId,
    int? equipoId,
    String? desde,
    String? hasta,
  }) async {
    final tz = -DateTime.now().timeZoneOffset.inMinutes;
    final params = <String, String>{
      'estado': estado,
      'tz': '$tz',
      if (atletaId != null) 'atleta': '$atletaId',
      if (equipoId != null) 'equipo': '$equipoId',
      if (desde != null && desde.isNotEmpty) 'desde': desde,
      if (hasta != null && hasta.isNotEmpty) 'hasta': hasta,
    };
    final qs = Uri(queryParameters: params).query;
    final data = await get('/ia/registro-rutinas?$qs');
    if (data is Map) {
      return RegistroRutinasResponse.fromJson(Map<String, dynamic>.from(data));
    }
    return const RegistroRutinasResponse();
  }

  /// Obtiene el detalle de una rutina completada (`GET /api/ia/registro-rutinas/<id>`).
  Future<RegistroRutinaItem> detalleRegistroRutinaEntrenador(
    int rutinaId,
  ) async {
    final tz = -DateTime.now().timeZoneOffset.inMinutes;
    final data = await get('/ia/registro-rutinas/$rutinaId?tz=$tz');
    if (data is Map) {
      return RegistroRutinaItem.fromJson(Map<String, dynamic>.from(data));
    }
    throw const ApiException(
      statusCode: 0,
      message: 'No se pudo cargar el detalle de la rutina.',
    );
  }

  /// Crea o actualiza la revisión de una rutina completada
  /// (`PUT /api/ia/registro-rutinas/<id>/revision`).
  Future<RegistroRutinaItem> revisarRutinaEntrenador(
    int rutinaId, {
    required int calificacion,
    String? comentario,
    String? notaPrivada,
  }) async {
    final tz = -DateTime.now().timeZoneOffset.inMinutes;
    final data = await put('/ia/registro-rutinas/$rutinaId/revision?tz=$tz', {
      'calificacion': calificacion,
      'comentario': comentario,
      'notaPrivada': notaPrivada,
    });
    if (data is Map) {
      return RegistroRutinaItem.fromJson(Map<String, dynamic>.from(data));
    }
    throw const ApiException(
      statusCode: 0,
      message: 'No se pudo guardar la revisión.',
    );
  }

  /// Lista los deportistas con su nivel y avance hacia el siguiente
  /// (`GET /api/ia/niveles/deportistas`).
  Future<List<DeportistaNivelResumen>> nivelesDeportistasEntrenador({
    int? equipoId,
  }) async {
    final tz = -DateTime.now().timeZoneOffset.inMinutes;
    final eq = equipoId != null ? '&equipo=$equipoId' : '';
    final data = await get('/ia/niveles/deportistas?tz=$tz$eq');
    if (data is List) {
      return data
          .whereType<Map>()
          .map(
            (m) => DeportistaNivelResumen.fromJson(
              Map<String, dynamic>.from(m),
            ),
          )
          .toList();
    }
    return const <DeportistaNivelResumen>[];
  }

  /// Obtiene el detalle e historial de niveles de un deportista
  /// (`GET /api/ia/niveles/deportistas/<atletaId>`).
  Future<DeportistaNivelDetalle> nivelDeDeportistaEntrenador(
    int atletaId,
  ) async {
    final tz = -DateTime.now().timeZoneOffset.inMinutes;
    final data = await get('/ia/niveles/deportistas/$atletaId?tz=$tz');
    if (data is Map) {
      return DeportistaNivelDetalle.fromJson(Map<String, dynamic>.from(data));
    }
    throw const ApiException(
      statusCode: 0,
      message: 'No se pudo cargar el nivel del deportista.',
    );
  }

  /// Cambia el nivel de un deportista (`PUT /api/ia/niveles/deportistas/<atletaId>`).
  Future<DeportistaNivelDetalle> cambiarNivelDeportistaEntrenador(
    int atletaId, {
    required String nivel,
    String? motivo,
  }) async {
    final tz = -DateTime.now().timeZoneOffset.inMinutes;
    final data = await put('/ia/niveles/deportistas/$atletaId?tz=$tz', {
      'nivel': nivel,
      'motivo': motivo,
    });
    if (data is Map) {
      return DeportistaNivelDetalle.fromJson(Map<String, dynamic>.from(data));
    }
    throw const ApiException(
      statusCode: 0,
      message: 'No se pudo actualizar el nivel.',
    );
  }

  /// Envía una consulta al entrenador virtual (`POST $aiBaseUrl/chat`).
  Future<String> enviarMensajeChatIA(String mensaje) async {
    const aiTimeout = Duration(seconds: 30);
    try {
      final response = await http
          .post(
            Uri.parse('$aiBaseUrl/chat'),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'mensaje': mensaje}),
          )
          .timeout(aiTimeout);

      final body = _decodeBody(response);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (body is Map && body['respuesta'] != null) {
          return body['respuesta'].toString();
        }
        throw const ApiException(
          statusCode: 0,
          message: 'Respuesta inesperada de VolleyScan AI.',
        );
      }

      throw ApiException(
        statusCode: response.statusCode,
        message: _extractErrorMessage(response.statusCode, body),
        data: body,
      );
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        statusCode: 0,
        message:
            'Tiempo de espera agotado al conectar con VolleyScan AI (:8010).',
      );
    } on SocketException {
      throw const ApiException(
        statusCode: 0,
        message:
            'No se pudo conectar con VolleyScan AI. Verifica que el servicio (:8010) esté encendido.',
      );
    } on http.ClientException {
      throw const ApiException(
        statusCode: 0,
        message:
            'No se pudo conectar con VolleyScan AI. Verifica que el servicio (:8010) esté encendido.',
      );
    } catch (_) {
      throw const ApiException(
        statusCode: 0,
        message: 'No se pudo conectar con VolleyScan AI.',
      );
    }
  }

  /// Convierte URL relativa `/media/...` en absoluta respecto al host del backend.
  static String? resolveMediaUrl(String? rawUrl) {
    if (rawUrl == null) return null;
    final url = rawUrl.trim();
    if (url.isEmpty) return null;
    if (url.startsWith('http://') || url.startsWith('https://')) return url;
    final apiBase = baseUrl;
    final hostBase = apiBase.endsWith('/api')
        ? apiBase.substring(0, apiBase.length - 4)
        : apiBase;
    return url.startsWith('/') ? '$hostBase$url' : '$hostBase/$url';
  }
}

