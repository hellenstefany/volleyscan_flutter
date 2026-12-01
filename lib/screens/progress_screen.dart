import 'package:flutter/material.dart';
import '../models/usuario_progreso_data.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../theme/dash_colors.dart';
import '../widgets/usuario/drawer/menu_button.dart';
import '../widgets/usuario/progreso/progreso_fortalezas_card.dart';
import '../widgets/usuario/progreso/progreso_header_bar.dart';
import '../widgets/usuario/progreso/progreso_kpi_grid.dart';
import '../widgets/usuario/progreso/progreso_precision_gestos_card.dart';
import '../widgets/usuario/progreso/progreso_salto_chart_card.dart';
import '../widgets/usuario/progreso/progreso_state_views.dart';
import 'analysis_screen.dart';
import 'routines_screen.dart';

/// Pantalla "Progreso y Estadísticas" (`/usuario/progreso`)
/// conectada a `GET /api/usuario/progreso/?periodo=...`.
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

enum _ScreenState { loading, error, ready }

class _ProgressScreenState extends State<ProgressScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  ProgresoPeriodoOption _periodo = kProgresoPeriodos[1]; // 30 días por defecto
  _ScreenState _estado = _ScreenState.loading;
  String _error = '';
  UsuarioProgresoResponse _data = const UsuarioProgresoResponse();

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar({bool silent = false}) async {
    final targetApi = _periodo.apiValue;
    if (!silent && mounted) {
      setState(() {
        _estado = _ScreenState.loading;
        _error = '';
      });
    }

    try {
      final res = await ApiService().usuarioProgreso(periodo: targetApi);
      if (!mounted || _periodo.apiValue != targetApi) return;
      setState(() {
        _data = res;
        _error = '';
        _estado = _ScreenState.ready;
      });
    } on ApiException catch (e) {
      if (!mounted || _periodo.apiValue != targetApi) return;
      if (e.statusCode != 401) {
        showAppToast(context, e.message, type: 'error');
      }
      setState(() {
        _error = e.message;
        if (!silent) _estado = _ScreenState.error;
      });
    } catch (_) {
      if (!mounted || _periodo.apiValue != targetApi) return;
      const msg = 'No se pudo conectar con el servidor.';
      showAppToast(context, msg, type: 'error');
      setState(() {
        _error = msg;
        if (!silent) _estado = _ScreenState.error;
      });
    }
  }

  void _onPeriodoChanged(ProgresoPeriodoOption next) {
    if (next.apiValue == _periodo.apiValue) return;
    setState(() => _periodo = next);
    _cargar();
  }

  void _irA(Widget screen) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: DashColors.bg,
      drawer: const UserDrawer(selectedId: 'progreso'),
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppGradients.userPanelBg),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              ProgresoTopBar(
                onOpenDrawer: () => _scaffoldKey.currentState?.openDrawer(),
              ),
              Expanded(
                child: RefreshIndicator(
                  color: DashColors.cyan,
                  backgroundColor: DashColors.card,
                  onRefresh: () => _cargar(silent: true),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1080),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ProgresoHeaderSection(
                              periodo: _periodo,
                              onPeriodoChanged: _onPeriodoChanged,
                            ),
                            _buildBody(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_estado == _ScreenState.loading) {
      return const ProgresoLoadingSkeleton();
    }
    if (_estado == _ScreenState.error) {
      return ProgresoErrorCard(
        message: _error,
        onRetry: _cargar,
      );
    }
    if (!_data.tieneDatos) {
      return ProgresoEmptyCard(
        onStartAnalysis: () => _irA(const AnalysisScreen()),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProgresoKpiGrid(
          data: _data,
          periodoLabel: _periodo.label,
        ),
        const SizedBox(height: AppSpacing.dashSectionGap),
        LayoutBuilder(
          builder: (context, constraints) {
            final chart = ProgresoSaltoChartCard(
              serieRaw: _data.evolucionSalto,
            );
            final gestos = ProgresoPrecisionGestosCard(
              rendimientoPorTecnica: _data.rendimientoPorTecnica,
            );
            if (constraints.maxWidth >= 860) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: chart),
                  const SizedBox(width: AppSpacing.dashGap),
                  Expanded(child: gestos),
                ],
              );
            }
            return Column(
              children: [
                chart,
                const SizedBox(height: AppSpacing.dashGap),
                gestos,
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.dashSectionGap),
        ProgresoFortalezasCard(
          data: _data,
          onIrARutinas: () => _irA(const RoutinesScreen()),
        ),
      ],
    );
  }
}
