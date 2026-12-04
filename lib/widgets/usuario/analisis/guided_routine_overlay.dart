import 'package:flutter/material.dart';

import '../../../models/routine_data.dart';
import '../../../services/api_service.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/dash_colors.dart';

/// Overlay paso a paso de Modo Rutina Guiada en `AnalysisScreen`.
class GuidedRoutineOverlay extends StatefulWidget {
  final int rutinaId;
  final String? gestoObjetivo;
  final VoidCallback onExit;

  const GuidedRoutineOverlay({
    super.key,
    required this.rutinaId,
    this.gestoObjetivo,
    required this.onExit,
  });

  @override
  State<GuidedRoutineOverlay> createState() => _GuidedRoutineOverlayState();
}

class _GuidedRoutineOverlayState extends State<GuidedRoutineOverlay> {
  RoutineDetail? _detail;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    try {
      final d = await ApiService().detalleRutina(widget.rutinaId);
      if (!mounted) return;
      setState(() {
        _detail = d;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  RoutineExerciseItem? get _actual {
    final d = _detail;
    if (d == null) return null;
    for (final e in d.ejercicios) {
      if (!e.completado) return e;
    }
    return null;
  }

  Future<void> _completarActual() async {
    final d = _detail;
    final ej = _actual;
    if (d == null || ej == null || _saving) return;
    setState(() => _saving = true);
    try {
      final res = await ApiService().completarEjercicio(
        rutinaId: d.id,
        ejercicioId: ej.id,
        completado: true,
      );
      if (!mounted) return;
      final nuevos = d.ejercicios
          .map((e) => e.id == ej.id ? res.ejercicio : e)
          .toList();
      setState(() {
        _detail = d.copyWith(progreso: res.progreso, ejercicios: nuevos);
        _saving = false;
      });
      showAppToast(context, '✓ "${ej.nombre}" completado', type: 'success');
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showAppToast(context, e.message, type: 'error');
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      showAppToast(context, 'No se pudo marcar el ejercicio.', type: 'error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = _detail;
    final ej = _actual;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: DashColors.card,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: DashColors.cyan.withValues(alpha: 0.5)),
      ),
      child: _loading
          ? const Row(
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: DashColors.cyan,
                  ),
                ),
                SizedBox(width: 10),
                Text(
                  'Cargando rutina guiada…',
                  style: TextStyle(color: DashColors.textSecondary, fontSize: 13),
                ),
              ],
            )
          : d == null
              ? Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'No se pudo cargar la rutina guiada.',
                        style: TextStyle(color: DashColors.red, fontSize: 13),
                      ),
                    ),
                    TextButton(
                      onPressed: widget.onExit,
                      child: const Text('Salir'),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.flag_rounded, color: DashColors.cyan, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Modo guiado · ${d.nombre} (${d.progreso.completados}/${d.progreso.total})',
                            style: const TextStyle(
                              color: DashColors.textPrimary,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Salir de modo guiado',
                          visualDensity: VisualDensity.compact,
                          onPressed: widget.onExit,
                          icon: const Icon(Icons.close, color: DashColors.textMuted, size: 18),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (ej == null)
                      const Text(
                        '🎉 ¡Has completado todos los ejercicios de esta rutina!',
                        style: TextStyle(
                          color: DashColors.green,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    else ...[
                      Text(
                        'Ejercicio actual: ${ej.nombre} (${ej.series}×${ej.repeticiones})',
                        style: const TextStyle(color: DashColors.textSecondary, fontSize: 12.5),
                      ),
                      if (widget.gestoObjetivo != null &&
                          widget.gestoObjetivo!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Gesto objetivo: ${widget.gestoObjetivo!.toUpperCase()}',
                          style: const TextStyle(
                            color: DashColors.cyan,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _saving ? null : _completarActual,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: DashColors.green,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                          icon: const Icon(Icons.check_circle_outline, size: 18),
                          label: Text(
                            _saving ? 'Guardando…' : 'Marcar ejercicio completado',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
    );
  }
}
