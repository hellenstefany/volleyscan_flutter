import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'api_service.dart';

/// Servicio de autenticación con Google OAuth conectado a `POST /api/auth/google`.
///
/// Configurar en compilación/ejecución:
/// `flutter run --dart-define=GOOGLE_CLIENT_ID=<tu-web-client-id>.apps.googleusercontent.com`
class GoogleAuthService {
  static const String serverClientId = String.fromEnvironment(
    'GOOGLE_CLIENT_ID',
    defaultValue: '',
  );

  static GoogleSignIn _buildClient() {
    return GoogleSignIn(
      scopes: const ['email', 'profile'],
      clientId: kIsWeb && serverClientId.isNotEmpty ? serverClientId : null,
      serverClientId:
          !kIsWeb && serverClientId.isNotEmpty ? serverClientId : null,
    );
  }

  /// Inicia sesión con Google, obtiene el `idToken` (credential) y lo valida
  /// contra `POST /api/auth/google` en Django.
  /// Devuelve `null` si el usuario canceló el diálogo de Google.
  static Future<Map<String, dynamic>?> signInWithGoogle() async {
    final googleSignIn = _buildClient();
    final account = await googleSignIn.signIn();
    if (account == null) return null;

    final auth = await account.authentication;
    final idToken = auth.idToken;
    if (idToken == null || idToken.trim().isEmpty) {
      throw const ApiException(
        statusCode: 400,
        message:
            'No se obtuvo el token de Google. Verifica GOOGLE_CLIENT_ID (Web Client ID) y la configuración SHA-1 en Android.',
      );
    }

    return ApiService().loginWithGoogle(idToken);
  }
}
