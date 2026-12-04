import 'package:flutter/material.dart';

import '../models/analysis_data.dart';
import '../services/api_service.dart';
import '../services/pose_engine/pose_geometry.dart';
import '../services/pose_engine/repetition_detector.dart';
import '../theme/app_theme.dart';
import '../theme/dash_colors.dart';
import '../utils/bottom_nav_router.dart';
import '../widgets/usuario/analisis/analysis_camera_panel.dart';
import '../widgets/usuario/analisis/analysis_controls_bar.dart';
import '../widgets/usuario/analisis/analysis_measure_panel.dart';
import '../widgets/usuario/analisis/guided_routine_overlay.dart';
import '../widgets/usuario/drawer/menu_button.dart';
import '../widgets/usuario/shared/dashboard_bottom_nav.dart';

class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({
    super.key,
    this.rutinaId,
    this.modoGuiado = false,
    this.gestoObjetivo,
  });

  final int? rutinaId;
  final bool modoGuiado;
  final String? gestoObjetivo;

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  final ApiService _api = ApiService();
  final AnalysisData _data = AnalysisData.empty();
  final RepetitionDetector _detector = RepetitionDetector(tecnica: 'auto');

  bool _cameraOn = false;
  bool _isSaving = false;
  bool _guidedActive = false;
  int? _lastScore;

  @override
  void initState() {
    super.initState();
    _guidedActive = widget.modoGuiado && widget.rutinaId != null;
    final gesto = widget.gestoObjetivo?.trim().toLowerCase();
    if (gesto != null && gesto.isNotEmpty) {
      _detector.setTecnica(gesto);
    }
    _loadUserLevel();
  }

  Future<void> _loadUserLevel() async {
    final usuario = await ApiService.getUsuario();
    final nivel = usuario?['nivel']?.toString().trim().toLowerCase();
    if (nivel != null && nivel.isNotEmpty) {
      _detector.setNivel(nivel);
    }
  }

  void _toggleCamera() {
    setState(() => _cameraOn = !_cameraOn);
  }

  void _onTechniqueChanged(String tecnica) {
    setState(() => _detector.setTecnica(tecnica));
  }

  void _resetRanges() => setState(_data.resetRanges);

  void _onPoseFrame(
    List<PosePoint> pts,
    Map<String, double?> angles,
    FramingAssessment framing,
  ) {
    _updateLiveAngles(angles);
    final event = _detector.processFrame(pts: pts, angles: angles);
    if (!mounted) return;
    setState(() {
      if (event != null && event.repeticion.valida) {
        _lastScore = event.repeticion.score;
      }
    });
    if (event != null) {
      final rep = event.repeticion;
      final msg = rep.valida
          ? 'Repetición #${_detector.totalRepeticiones} (${event.tecnicaDetectada}): ${rep.score}%'
          : (rep.motivo ?? 'Repetición descartada por visibilidad.');
      showAppToast(
        context,
        msg,
        type: rep.valida ? 'success' : 'info',
        duration: const Duration(milliseconds: 2200),
      );
    }
  }

  void _updateLiveAngles(Map<String, double?> angles) {
    void apply(int idx, String leftKey, String rightKey) {
      final l = angles[leftKey];
      final r = angles[rightKey];
      if (l != null) _data.joints[idx].left.update(l);
      if (r != null) _data.joints[idx].right.update(r);
    }

    apply(0, 'codoI', 'codoD');
    apply(1, 'hombroI', 'hombroD');
    apply(2, 'caderaI', 'caderaD');
    apply(3, 'rodillaI', 'rodillaD');
    apply(4, 'tobilloI', 'tobilloD');

    final tronco = angles['tronco'];
    if (tronco != null) _data.trunk.update(tronco);
  }

  Future<void> _guardarSesion() async {
    if (_detector.totalRepeticiones == 0 || _isSaving) return;
    setState(() => _isSaving = true);
    try {
      final payload = _detector.buildSessionPayload();
      await _api.guardarSesionAnalisis(payload);
      if (!mounted) return;
      final total = payload.repeticiones.length;
      setState(() {
        _cameraOn = false;
        _lastScore = null;
        _detector.resetSession();
        _data.resetRanges();
      });
      showAppToast(
        context,
        'Sesión guardada ($total repeticiones · ${payload.tecnica}). Revisa tu Historial.',
        type: 'success',
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      showAppToast(context, e.message, type: 'error');
    } catch (_) {
      if (!mounted) return;
      showAppToast(
        context,
        'No se pudo guardar la sesión. Intenta de nuevo.',
        type: 'error',
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DashColors.bg,
      appBar: AppBar(
        backgroundColor: DashColors.bg,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: const MenuButton(),
        iconTheme: const IconThemeData(color: DashColors.textPrimary),
        title: const Text(
          'Análisis IA',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: DashColors.textPrimary,
          ),
        ),
      ),
      drawer: const UserDrawer(selectedId: 'analisis_ia'),
      bottomNavigationBar: DashboardBottomNav(
        currentIndex: 2,
        onTap: (i) => goToTab(context, i, current: 2),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppGradients.userPanelBg),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                if (_guidedActive && widget.rutinaId != null)
                  GuidedRoutineOverlay(
                    rutinaId: widget.rutinaId!,
                    gestoObjetivo: widget.gestoObjetivo,
                    onExit: () => setState(() => _guidedActive = false),
                  ),
                AnalysisControlsBar(
                  selectedTechnique: _detector.tecnica,
                  onTechniqueChanged: _onTechniqueChanged,
                  cameraOn: _cameraOn,
                  onToggleCamera: _toggleCamera,
                  repetitionsCount: _detector.totalRepeticiones,
                  fps: _detector.fpsActual,
                  lastScore: _lastScore,
                  isSaving: _isSaving,
                  onSaveSession: _guardarSesion,
                ),
                const SizedBox(height: 16),
                AnalysisCameraPanel(
                  cameraOn: _cameraOn,
                  onPoseFrame: _onPoseFrame,
                  onCameraError: (msg) {
                    if (mounted) showAppToast(context, msg, type: 'error');
                  },
                ),
                const SizedBox(height: 16),
                AnalysisMeasurePanel(
                  data: _data,
                  onResetRanges: _resetRanges,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
