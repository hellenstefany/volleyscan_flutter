import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../../../theme/dash_colors.dart';

const _faqItems = <(String, String)>[
  (
    '¿Cómo hago mi primer análisis con IA?',
    'Entra a Análisis IA, permite el acceso a la cámara, ubícate de cuerpo completo frente a ella y pulsa Iniciar. Al terminar, el resultado queda guardado en tu historial de sesiones.',
  ),
  (
    'La cámara no se activa, ¿qué hago?',
    'Revisa que la app tenga permiso para usar la cámara y que ninguna otra aplicación la esté usando. También puedes revisar tus dispositivos en Configuración → Dispositivos.',
  ),
  (
    '¿Dónde veo mi progreso?',
    'En la sección Progreso encuentras tus estadísticas y la evolución de tus sesiones. Los datos se actualizan cada vez que finalizas un análisis.',
  ),
  (
    '¿Quién puede ver mis datos?',
    'Tú decides en Configuración → Privacidad. Puedes mostrarlos solo a ti, a tu entrenador, a tu equipo o a todos.',
  ),
  (
    'Mi entrenador no ve mis sesiones',
    'Verifica que tu visibilidad esté en “Mi entrenador” o “Mi equipo”. Si el problema continúa, repórtalo desde esta misma sección.',
  ),
  (
    'Olvidé mi contraseña',
    'En la pantalla de inicio de sesión pulsa “¿Olvidaste tu contraseña?”. Te enviaremos un enlace al correo para crear una nueva.',
  ),
];

Widget buildSettingsHelpModalFrame(
  BuildContext ctx, {
  required String title,
  required double maxWidth,
  required Widget child,
  bool disableClose = false,
  double? maxHeight,
}) {
  return Dialog(
    backgroundColor: DashColors.card,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadii.md),
      side: const BorderSide(color: DashColors.border2),
    ),
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: maxWidth,
        maxHeight: maxHeight ?? double.infinity,
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: DashColors.textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: disableClose
                      ? null
                      : () => Navigator.of(ctx).maybePop(),
                  icon: const Icon(
                    Icons.close_rounded,
                    color: DashColors.textMuted,
                    size: 20,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Flexible(child: child),
          ],
        ),
      ),
    ),
  );
}

Future<void> showHelpCenterModal(BuildContext context) async {
  var query = '';
  var openIndex = -1;
  await showDialog<void>(
    context: context,
    barrierColor: DashColors.modalOverlay,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModalState) {
        final t = query.trim().toLowerCase();
        final filtered = t.isEmpty
            ? _faqItems
            : _faqItems
                .where(
                  (f) =>
                      f.$1.toLowerCase().contains(t) ||
                      f.$2.toLowerCase().contains(t),
                )
                .toList();
        return buildSettingsHelpModalFrame(
          ctx,
          title: 'Centro de ayuda',
          maxWidth: 520,
          maxHeight: 560,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                onChanged: (v) => setModalState(() {
                  query = v;
                  openIndex = -1;
                }),
                style: const TextStyle(
                  color: DashColors.textPrimary,
                  fontSize: 13.5,
                ),
                decoration: const InputDecoration(
                  hintText: 'Buscar en preguntas frecuentes…',
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 18,
                    color: DashColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Flexible(
                child: filtered.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Text(
                          'No encontramos resultados. Prueba con otra palabra o contacta a soporte.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: DashColors.textMuted,
                            fontSize: 13,
                          ),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (_, i) {
                          final item = filtered[i];
                          final isOpen = openIndex == i;
                          return GestureDetector(
                            onTap: () => setModalState(
                              () => openIndex = isOpen ? -1 : i,
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: DashColors.surface,
                                borderRadius:
                                    BorderRadius.circular(AppRadii.sm),
                                border: Border.all(
                                  color: isOpen
                                      ? DashColors.border2
                                      : DashColors.border,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item.$1,
                                          style: const TextStyle(
                                            color: DashColors.textPrimary,
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        isOpen ? '–' : '+',
                                        style: const TextStyle(
                                          color: DashColors.blueLight,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (isOpen) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      item.$2,
                                      style: const TextStyle(
                                        color: DashColors.textSecondary,
                                        fontSize: 13,
                                        height: 1.5,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

Future<void> showAppVersionModal(BuildContext context) async {
  const rows = <(String, String)>[
    ('Aplicación', 'VolleyScan'),
    ('Versión', '1.0.0'),
    ('Build', '1'),
    ('Entorno', kReleaseMode ? 'Producción' : 'Desarrollo'),
  ];
  await showDialog<void>(
    context: context,
    barrierColor: DashColors.modalOverlay,
    builder: (ctx) => buildSettingsHelpModalFrame(
      ctx,
      title: 'Versión de la app',
      maxWidth: 380,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < rows.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                border: i < rows.length - 1
                    ? const Border(bottom: BorderSide(color: DashColors.border))
                    : null,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    rows[i].$1,
                    style: const TextStyle(
                      color: DashColors.textMuted,
                      fontSize: 13.5,
                    ),
                  ),
                  Text(
                    rows[i].$2,
                    style: const TextStyle(
                      color: DashColors.textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 18),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: () => Navigator.of(ctx).maybePop(),
              child: const Text('Cerrar'),
            ),
          ),
        ],
      ),
    ),
  );
}
