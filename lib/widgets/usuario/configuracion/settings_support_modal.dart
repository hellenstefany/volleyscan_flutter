import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../services/api_service.dart';
import '../../../services/usuario_extra_api.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/dash_colors.dart';
import 'settings_general_card.dart';

const _reportTypes = <String, String>{
  'error': 'Algo no funciona',
  'analisis': 'Problema con el análisis IA',
  'sugerencia': 'Sugerencia',
  'otro': 'Otro',
};

/// Modal real de contacto / reporte de problema conectado a `POST /api/usuario/soporte/`.
Future<void> showSettingsSupportModal(
  BuildContext context, {
  required bool isReport,
  required Widget Function(
    BuildContext ctx, {
    required String title,
    required double maxWidth,
    required Widget child,
    bool disableClose,
    double? maxHeight,
  }) frameBuilder,
}) async {
  var tipo = isReport ? 'error' : 'consulta';
  var asunto = '';
  var mensaje = '';
  String? error;
  var sending = false;

  await showDialog<void>(
    context: context,
    barrierColor: DashColors.modalOverlay,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModalState) => frameBuilder(
        ctx,
        title: isReport ? 'Reportar un problema' : 'Contactar soporte',
        maxWidth: 500,
        disableClose: sending,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isReport
                    ? 'Cuéntanos qué no funciona para poder corregirlo.'
                    : 'Escríbenos y te responderemos al correo de tu cuenta.',
                style: const TextStyle(
                  color: DashColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 14),
              if (isReport) ...[
                const Text(
                  'Tipo',
                  style: TextStyle(
                    color: DashColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                SettingsDropdown(
                  expand: true,
                  value: tipo,
                  options: _reportTypes,
                  onChanged: (v) => setModalState(() => tipo = v),
                ),
                const SizedBox(height: 12),
              ],
              const Text(
                'Asunto',
                style: TextStyle(
                  color: DashColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                maxLength: 120,
                enabled: !sending,
                onChanged: (v) => setModalState(() => asunto = v),
                style: const TextStyle(
                  color: DashColors.textPrimary,
                  fontSize: 13.5,
                ),
                decoration: const InputDecoration(counterText: ''),
              ),
              const SizedBox(height: 12),
              Text(
                isReport ? '¿Qué pasó?' : 'Mensaje',
                style: const TextStyle(
                  color: DashColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                maxLines: 4,
                maxLength: 1000,
                enabled: !sending,
                onChanged: (v) => setModalState(() => mensaje = v),
                style: const TextStyle(
                  color: DashColors.textPrimary,
                  fontSize: 13.5,
                ),
                decoration: InputDecoration(counterText: '${mensaje.length}/1000'),
              ),
              if (error != null) ...[
                const SizedBox(height: 6),
                Text(
                  error!,
                  style: const TextStyle(color: DashColors.red, fontSize: 12.5),
                ),
              ],
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed:
                        sending ? null : () => Navigator.of(ctx).maybePop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: DashColors.textSecondary,
                      backgroundColor: DashColors.surface,
                      side: const BorderSide(color: DashColors.border2),
                    ),
                    child: const Text('Cancelar'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: sending
                        ? null
                        : () async {
                            if (asunto.trim().length < 3) {
                              setModalState(
                                () => error =
                                    'Escribe un asunto (mínimo 3 caracteres).',
                              );
                              return;
                            }
                            if (mensaje.trim().length < 10) {
                              setModalState(
                                () => error =
                                    'Cuéntanos un poco más (mínimo 10 caracteres).',
                              );
                              return;
                            }
                            setModalState(() {
                              error = null;
                              sending = true;
                            });
                            try {
                              final okMsg = await ApiService().enviarSoporte(
                                modo: isReport ? 'reporte' : 'contacto',
                                tipo: isReport ? tipo : 'consulta',
                                asunto: asunto,
                                mensaje: mensaje,
                                pagina: '/usuario/configuracion',
                                navegador:
                                    'Flutter (${kIsWeb ? "Web" : defaultTargetPlatform.name})',
                              );
                              if (ctx.mounted &&
                                  (ModalRoute.of(ctx)?.isCurrent ?? false)) {
                                Navigator.of(ctx).pop();
                              }
                              if (context.mounted) {
                                showAppToast(context, okMsg, type: 'success');
                              }
                            } on ApiException catch (e) {
                              if (e.isUnauthorized) return;
                              if (ctx.mounted) {
                                setModalState(() {
                                  sending = false;
                                  error = e.message;
                                });
                              }
                            } catch (_) {
                              if (ctx.mounted) {
                                setModalState(() {
                                  sending = false;
                                  error =
                                      'No se pudo enviar el mensaje. Intenta de nuevo.';
                                });
                              }
                            }
                          },
                    icon: const Icon(Icons.send_rounded, size: 16),
                    label: Text(
                      sending
                          ? 'Enviando…'
                          : (isReport ? 'Enviar reporte' : 'Enviar mensaje'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
