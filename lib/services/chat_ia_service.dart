import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_service.dart';

/// Cliente para el microservicio de Chat IA (`C:\volleyscan\chat_bot\VolleyIA\ia-fastapi`,
/// puerto `8010`, endpoint `POST /chat`).
class ChatIaService {
  static const _timeout = Duration(seconds: 120);

  static const String _envChatUrl = String.fromEnvironment(
    'CHAT_API_URL',
    defaultValue: 'https://volleyscan-chat-ia.onrender.com',
  );

  /// URL base del servicio FastAPI de Chat IA (default `https://volleyscan-chat-ia.onrender.com`).
  static String get baseUrl => _envChatUrl.endsWith('/')
      ? _envChatUrl.substring(0, _envChatUrl.length - 1)
      : _envChatUrl;

  /// Envía un mensaje a `POST $baseUrl/chat` respetando el esquema Pydantic
  /// `Mensaje(mensaje: str, usuario_id: str = "coach_demo")` y parsea `{"respuesta": "..."}`.
  static Future<String> enviarMensaje(String mensaje) async {
    final limpio = mensaje.trim();
    if (limpio.isEmpty) {
      throw const ApiException(
        statusCode: 400,
        message: 'Escribe un mensaje antes de enviar.',
      );
    }

    final token = await ApiService.getToken();
    final usuario = await ApiService.getUsuario();
    final rawId = usuario?['id']?.toString().trim();

    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json; charset=UTF-8',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    final body = <String, dynamic>{
      'mensaje': limpio,
      if (rawId != null && rawId.isNotEmpty) 'usuario_id': rawId,
    };

    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/chat'),
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(_timeout);

      dynamic decoded;
      if (response.bodyBytes.isNotEmpty) {
        try {
          decoded = jsonDecode(utf8.decode(response.bodyBytes));
        } catch (_) {
          decoded = utf8.decode(response.bodyBytes);
        }
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        final msg = response.statusCode == 503
            ? 'El asistente está ocupado, intenta de nuevo en unos segundos.'
            : (decoded is Map && decoded['detail'] != null)
                ? decoded['detail'].toString()
                : 'Error del asistente IA (código ${response.statusCode}).';
        throw ApiException(
          statusCode: response.statusCode,
          message: msg,
          data: decoded,
        );
      }

      if (decoded is Map && decoded['respuesta'] != null) {
        final texto = decoded['respuesta'].toString().trim();
        if (texto.isNotEmpty) return texto;
      }
      return 'No recibí una respuesta del asistente.';
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        statusCode: 0,
        message: 'El asistente está ocupado, intenta de nuevo en unos segundos.',
      );
    } on SocketException {
      throw const ApiException(
        statusCode: 0,
        message: 'No fue posible conectar con VolleyScan AI.',
      );
    } on http.ClientException {
      throw const ApiException(
        statusCode: 0,
        message: 'No fue posible conectar con VolleyScan AI.',
      );
    } catch (_) {
      throw const ApiException(
        statusCode: 0,
        message: 'No fue posible conectar con VolleyScan AI.',
      );
    }
  }
}
