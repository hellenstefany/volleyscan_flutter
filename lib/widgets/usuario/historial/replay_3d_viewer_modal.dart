import 'dart:async';

import 'package:flutter/material.dart';

import '../../../models/historial_sesion_data.dart';
import '../../../models/replay_3d_data.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/dash_colors.dart';
import 'replay_3d_painter.dart';

/// Abre el visor interactivo de Gemelo Digital 3D para una sesión del historial.
Future<void> showReplay3dViewerModal(
  BuildContext context, {
  required HistorialSesionDetalle detalle,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _Replay3dViewerSheet(detalle: detalle),
  );
}

class _Replay3dViewerSheet extends StatefulWidget {
  final HistorialSesionDetalle detalle;
  const _Replay3dViewerSheet({required this.detalle});

  @override
  State<_Replay3dViewerSheet> createState() => _Replay3dViewerSheetState();
}

class _Replay3dViewerSheetState extends State<_Replay3dViewerSheet> {
  int _frame = 0;
  bool _playing = false;
  double _yaw = 0.45;
  double _pitch = 0.15;
  Timer? _timer;

  Replay3dData? get _replay => widget.detalle.replay;
  int get _totalFrames => _replay?.secuenciaLandmarks3d.length ?? 0;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _togglePlay() {
    if (_totalFrames <= 1) return;
    if (_playing) {
      _timer?.cancel();
      setState(() => _playing = false);
      return;
    }
    setState(() => _playing = true);
    _timer = Timer.periodic(const Duration(milliseconds: 70), (_) {
      if (!mounted) return;
      setState(() => _frame = (_frame + 1) % _totalFrames);
    });
  }

  void _jumpToFrame(int idx) {
    if (_totalFrames == 0) return;
    setState(() => _frame = idx.clamp(0, _totalFrames - 1));
  }

  @override
  Widget build(BuildContext context) {
    final replay = _replay;
    final tieneFrames = replay != null && replay.tieneFrames;
    final currentPoints = tieneFrames
        ? replay.secuenciaLandmarks3d[_frame.clamp(0, _totalFrames - 1)]
        : const <Replay3dPoint>[];

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.86,
      ),
      decoration: const BoxDecoration(
        color: DashColors.cardDark,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        border: Border(top: BorderSide(color: DashColors.border2)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
            child: Row(
              children: [
                const Icon(Icons.view_in_ar_rounded, color: DashColors.cyan, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Replay 3D · ${widget.detalle.resumen.tecnica.toUpperCase()}',
                    style: const TextStyle(
                      color: DashColors.textPrimary,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Centrar cámara',
                  onPressed: () => setState(() {
                    _yaw = 0.45;
                    _pitch = 0.15;
                  }),
                  icon: const Icon(Icons.center_focus_strong_rounded, color: DashColors.textMuted, size: 20),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded, color: DashColors.textMuted),
                ),
              ],
            ),
          ),
          const Divider(color: DashColors.border, height: 1),
          if (!tieneFrames)
            const Padding(
              padding: EdgeInsets.all(28),
              child: Text(
                'Esta sesión no contiene secuencia de landmarks 3D guardada. Realiza un nuevo análisis IA para generar su Gemelo Digital 3D.',
                textAlign: TextAlign.center,
                style: TextStyle(color: DashColors.textSecondary, fontSize: 13.5, height: 1.5),
              ),
            )
          else
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GestureDetector(
                      onPanUpdate: (d) => setState(() {
                        _yaw += d.delta.dx * 0.012;
                        _pitch = (_pitch + d.delta.dy * 0.012).clamp(-1.1, 1.1);
                      }),
                      child: Container(
                        height: 270,
                        decoration: BoxDecoration(
                          color: DashColors.bg,
                          borderRadius: BorderRadius.circular(AppRadii.md),
                          border: Border.all(color: DashColors.border2),
                        ),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: CustomPaint(
                                painter: Replay3dPainter(
                                  landmarks: currentPoints,
                                  yaw: _yaw,
                                  pitch: _pitch,
                                ),
                              ),
                            ),
                            Positioned(
                              left: 10,
                              bottom: 8,
                              child: Text(
                                'Arrastra para rotar · Frame ${_frame + 1}/$_totalFrames',
                                style: const TextStyle(
                                  color: DashColors.textMuted,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        IconButton.filled(
                          onPressed: _togglePlay,
                          style: IconButton.styleFrom(
                            backgroundColor: DashColors.blue,
                            foregroundColor: Colors.white,
                          ),
                          icon: Icon(_playing ? Icons.pause_rounded : Icons.play_arrow_rounded),
                        ),
                        Expanded(
                          child: Slider(
                            value: _frame.toDouble(),
                            min: 0,
                            max: (_totalFrames - 1).clamp(1, _totalFrames).toDouble(),
                            activeColor: DashColors.cyan,
                            onChanged: (v) => _jumpToFrame(v.round()),
                          ),
                        ),
                      ],
                    ),
                    if (replay.indicesFases.isNotEmpty || replay.fases4.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final k in ['fase_1', 'fase_2', 'fase_3', 'fase_4'])
                            if (replay.indicesFases.containsKey(k) || replay.fases4.containsKey(k))
                              ActionChip(
                                backgroundColor: DashColors.card2,
                                side: const BorderSide(color: DashColors.border2),
                                label: Text(
                                  '${k.replaceAll('_', ' ').toUpperCase()}${replay.fases4[k] != null ? ' · ${replay.fases4[k]}%' : ''}',
                                  style: const TextStyle(color: DashColors.textPrimary, fontSize: 11.5),
                                ),
                                onPressed: replay.indicesFases[k] != null
                                    ? () => _jumpToFrame(replay.indicesFases[k]!)
                                    : null,
                              ),
                        ],
                      ),
                    ],
                    if (replay.metricasAngulares.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final e in replay.metricasAngulares.entries.take(6))
                            Chip(
                              backgroundColor: DashColors.surface,
                              label: Text(
                                '${e.key.replaceAll('_', ' ')}: ${e.value}',
                                style: const TextStyle(color: DashColors.textSecondary, fontSize: 11.5),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
      ),
    );
  }
}
