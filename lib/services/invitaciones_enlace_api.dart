import 'api_service.dart';

/// Vista previa de una invitación por enlace (`GET /api/ia/invitaciones/enlace/<token>`).
class InvitacionEnlacePreview {
  final String equipoNombre;
  final String categoria;
  final String entrenadorNombre;
  final String tipo;
  final String estado;

  const InvitacionEnlacePreview({
    required this.equipoNombre,
    this.categoria = '',
    this.entrenadorNombre = '',
    this.tipo = 'deportista',
    this.estado = 'pendiente',
  });

  factory InvitacionEnlacePreview.fromJson(Map<String, dynamic> j) {
    final eq = j['equipo'] is Map
        ? Map<String, dynamic>.from(j['equipo'] as Map)
        : const <String, dynamic>{};
    final ent = j['entrenador'] is Map
        ? Map<String, dynamic>.from(j['entrenador'] as Map)
        : const <String, dynamic>{};
    final entNom = [
      (ent['nombre'] ?? '').toString().trim(),
      (ent['apellido'] ?? '').toString().trim(),
    ].where((s) => s.isNotEmpty).join(' ');

    return InvitacionEnlacePreview(
      equipoNombre: (eq['nombre'] ?? j['equipoNombre'] ?? 'Equipo').toString(),
      categoria: (eq['categoria'] ?? '').toString(),
      entrenadorNombre: entNom,
      tipo: (j['tipo'] ?? 'deportista').toString(),
      estado: (j['estado'] ?? 'pendiente').toString(),
    );
  }
}

/// Endpoints para invitaciones por enlace (`/api/ia/invitaciones/enlace/<token>`).
extension InvitacionesEnlaceApi on ApiService {
  /// Extrae el token limpio aunque el usuario pegue una URL completa
  /// (`https://.../invitacion/<token>`).
  static String extraerToken(String input) {
    final clean = input.trim();
    if (clean.isEmpty) return '';
    final idx = clean.lastIndexOf('/invitacion/');
    if (idx != -1) {
      final tail = clean.substring(idx + '/invitacion/'.length);
      return tail.split(RegExp(r'[/?#]')).first.trim();
    }
    return clean.split(RegExp(r'[/?#\s]')).last.trim();
  }

  /// `GET /api/ia/invitaciones/enlace/<token>`
  Future<InvitacionEnlacePreview> previsualizarInvitacionEnlace(
    String rawInput,
  ) async {
    final token = extraerToken(rawInput);
    final data = await get(
      '/ia/invitaciones/enlace/${Uri.encodeComponent(token)}',
      includeAuth: false,
    );
    if (data is Map) {
      return InvitacionEnlacePreview.fromJson(Map<String, dynamic>.from(data));
    }
    throw const ApiException(
      statusCode: 404,
      message: 'Invitación no encontrada o expirada.',
    );
  }

  /// `POST /api/ia/invitaciones/enlace/<token>/<aceptar|rechazar>`
  Future<void> responderInvitacionEnlace(String rawInput, String accion) async {
    final token = extraerToken(rawInput);
    await post(
      '/ia/invitaciones/enlace/${Uri.encodeComponent(token)}/$accion',
      const <String, dynamic>{},
    );
  }
}
