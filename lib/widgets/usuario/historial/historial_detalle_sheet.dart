import 'package:flutter/material.dart';
import '../../../models/historial_sesion_data.dart';
import '../../../services/api_service.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/dash_colors.dart';
import 'historial_detalle_sections.dart';
import 'historial_sesion_card.dart';
import 'replay_3d_viewer_modal.dart';

Future<void> showHistorialDetalleSheet(
  BuildContext context, {
  required HistorialSesionResumen resumen,
  required VoidCallback onIrARutinas,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: DashColors.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _HistorialDetalleSheetBody(
      resumen: resumen,
      onIrARutinas: () {
        Navigator.of(ctx).pop();
        onIrARutinas();
      },
    ),
  );
}

class _HistorialDetalleSheetBody extends StatefulWidget {
  final HistorialSesionResumen resumen;
  final VoidCallback onIrARutinas;

  const _HistorialDetalleSheetBody({
    required this.resumen,
    required this.onIrARutinas,
  });

  @override
  State<_HistorialDetalleSheetBody> createState() =>
      _HistorialDetalleSheetBodyState();
}

class _HistorialDetalleSheetBodyState
    extends State<_HistorialDetalleSheetBody> {
  bool _loading = true;
  String? _error;
  HistorialSesionDetalle? _detalle;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final det = await ApiService().detalleSesionAnalisis(widget.resumen.id);
      if (!mounted) return;
      setState(() {
        _detalle = det;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode != 401) {
        showAppToast(context, e.message, type: 'error');
      }
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'No se pudo cargar el detalle de la sesión.';
        _loading = false;
      });
    }
  }

  String _nivelLabel(int score) {
    if (score >= 80) return 'Nivel Óptimo';
    if (score >= 60) return 'Nivel Intermedio';
    return 'Nivel Inicial';
  }

  @override
  Widget build(BuildContext context) {
    final det = _detalle;
    final score = det?.resumen.puntuacion ?? widget.resumen.puntuacion;
    final fasesScores = det?.replayFasesScores.isNotEmpty == true
        ? det!.replayFasesScores
        : (det?.repeticiones.isNotEmpty == true
            ? det!.repeticiones.first.fasesScores
            : const <String, int>{});
    final diag = det?.repeticiones.isNotEmpty == true
        ? det!.repeticiones.first.diagnosticoPrincipal
        : null;

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (_, scrollController) {
        return SafeArea(
          top: false,
          child: Column(
            children: [
            const SizedBox(height: 10),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: DashColors.border2,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          formatTecnicaNombre(widget.resumen.tecnica),
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: DashColors.textPrimary,
                          ),
                        ),
                        Text(
                          formatHistorialFecha(widget.resumen.creadoEn),
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            color: DashColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      color: DashColors.textSecondary,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(color: DashColors.border, height: 1),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.all(20),
                children: [
                  Row(
                    children: [
                      HistorialScoreRing(score: score, size: 68),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$score / 100',
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: DashColors.textPrimary,
                              ),
                            ),
                            Text(
                              _nivelLabel(score),
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13,
                                color: DashColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: det == null
                            ? null
                            : () => showReplay3dViewerModal(
                                  context,
                                  detalle: det,
                                ),
                        icon: const Icon(Icons.view_in_ar_rounded, size: 16),
                        label: const Text('Replay 3D'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: DashColors.cyan,
                          side: BorderSide(
                            color: DashColors.cyan.withValues(alpha: 0.45),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                          textStyle: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: DashColors.cyan,
                        ),
                      ),
                    )
                  else if (_error != null)
                    Column(
                      children: [
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            color: DashColors.errorText,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: _cargar,
                          icon: const Icon(Icons.refresh_rounded, size: 16),
                          label: const Text('Reintentar'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: DashColors.blueLight,
                            foregroundColor: DashColors.textPrimary,
                          ),
                        ),
                      ],
                    )
                  else if (det != null) ...[
                    HistorialDiagnosticoCard(
                      score: score,
                      diagnostico: diag,
                      onIrARutinas: widget.onIrARutinas,
                    ),
                    const SizedBox(height: 16),
                    HistorialFasesGrid(
                      fasesScores: fasesScores,
                      fallbackScore: score,
                    ),
                    const SizedBox(height: 18),
                    HistorialRepeticionesSection(
                      repeticiones: det.repeticiones,
                    ),
                    const SizedBox(height: 14),
                    HistorialErroresPuntosSection(
                      errores: det.errores,
                      puntos: det.puntos,
                      fortalezas: det.fortalezas,
                    ),
                  ],
                ],
              ),
            ),
          ],
          ),
        );
      },
    );
  }
}
