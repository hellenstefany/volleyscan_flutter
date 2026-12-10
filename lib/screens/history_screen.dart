import 'package:flutter/material.dart';
import '../models/historial_sesion_data.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../theme/dash_colors.dart';
import '../utils/bottom_nav_router.dart';
import '../widgets/usuario/drawer/menu_button.dart';
import '../widgets/usuario/historial/historial_detalle_sheet.dart';
import '../widgets/usuario/historial/historial_header_bar.dart';
import '../widgets/usuario/historial/historial_sesion_card.dart';
import '../widgets/usuario/historial/historial_state_views.dart';
import '../widgets/usuario/shared/dashboard_bottom_nav.dart';
import 'analysis_screen.dart';
import 'routines_screen.dart';

/// Pantalla "Historial de Entrenamientos" (`/usuario/historial`)
/// conectada a `GET /api/ia/analisis/sesiones` y `DELETE /api/ia/analisis/sesiones/<id>`.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

enum _ScreenState { loading, error, ready }

class _HistoryScreenState extends State<HistoryScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  _ScreenState _estado = _ScreenState.loading;
  String _error = '';
  List<HistorialSesionResumen> _sesiones = const [];
  String _filter = 'all';
  int? _confirmingDeleteId;
  int? _deletingId;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar({bool silent = false}) async {
    if (!silent && mounted) {
      setState(() {
        _estado = _ScreenState.loading;
        _error = '';
      });
    }

    try {
      final lista = await ApiService().listarTodasSesionesAnalisis();
      if (!mounted) return;
      setState(() {
        _sesiones = lista;
        _error = '';
        _estado = _ScreenState.ready;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode != 401) {
        showAppToast(context, e.message, type: 'error');
      }
      setState(() {
        _error = e.message;
        if (!silent) _estado = _ScreenState.error;
      });
    } catch (_) {
      if (!mounted) return;
      const msg = 'No se pudo conectar con el servidor.';
      showAppToast(context, msg, type: 'error');
      setState(() {
        _error = msg;
        if (!silent) _estado = _ScreenState.error;
      });
    }
  }

  Future<void> _eliminarSesion(int sesionId) async {
    setState(() => _deletingId = sesionId);
    try {
      await ApiService().eliminarSesionAnalisis(sesionId);
      if (!mounted) return;
      setState(() {
        _sesiones = _sesiones.where((s) => s.id != sesionId).toList();
        _confirmingDeleteId = null;
        _deletingId = null;
      });
      showAppToast(context, 'Sesión eliminada.', type: 'success');
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode != 401) {
        showAppToast(context, e.message, type: 'error');
      }
      setState(() {
        _confirmingDeleteId = null;
        _deletingId = null;
      });
    } catch (_) {
      if (!mounted) return;
      showAppToast(context, 'No se pudo eliminar la sesión.', type: 'error');
      setState(() {
        _confirmingDeleteId = null;
        _deletingId = null;
      });
    }
  }

  List<HistorialSesionResumen> get _filtered {
    if (_filter == 'all') return _sesiones;
    return _sesiones.where((s) {
      if (_filter == 'pase') {
        return s.tecnica == 'pase' ||
            s.tecnica == 'voleo' ||
            s.tecnica == 'colocacion';
      }
      return s.tecnica == _filter;
    }).toList();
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
      drawer: const UserDrawer(selectedId: 'historial'),
      bottomNavigationBar: DashboardBottomNav(
        currentIndex: 3,
        onTap: (i) => goToTab(context, i, current: 3),
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppGradients.userPanelBg),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              HistorialTopBar(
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
                        constraints: const BoxConstraints(maxWidth: 1000),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            HistorialHeaderSection(
                              selectedFilter: _filter,
                              onFilterChanged: (v) => setState(() {
                                _filter = v;
                                _confirmingDeleteId = null;
                              }),
                              onNuevaSesion: () => _irA(const AnalysisScreen()),
                              onActualizar: _cargar,
                              loading: _estado == _ScreenState.loading,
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
      return const HistorialLoadingSkeleton();
    }
    if (_estado == _ScreenState.error) {
      return HistorialErrorCard(
        message: _error,
        onRetry: _cargar,
      );
    }
    if (_sesiones.isEmpty) {
      return HistorialEmptyCard(
        isFiltered: false,
        onPrimaryAction: () => _irA(const AnalysisScreen()),
      );
    }

    final filtered = _filtered;
    if (filtered.isEmpty) {
      return HistorialEmptyCard(
        isFiltered: true,
        onPrimaryAction: () => setState(() => _filter = 'all'),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            'Sesiones Recientes (${filtered.length})',
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: DashColors.textPrimary,
            ),
          ),
        ),
        for (final s in filtered)
          HistorialSesionCard(
            key: ValueKey(s.id),
            sesion: s,
            confirmingDelete: _confirmingDeleteId == s.id,
            deleting: _deletingId == s.id,
            onTap: () => showHistorialDetalleSheet(
              context,
              resumen: s,
              onIrARutinas: () => _irA(const RoutinesScreen()),
            ),
            onRequestDelete: () =>
                setState(() => _confirmingDeleteId = s.id),
            onCancelDelete: () =>
                setState(() => _confirmingDeleteId = null),
            onConfirmDelete: () => _eliminarSesion(s.id),
          ),
      ],
    );
  }
}
