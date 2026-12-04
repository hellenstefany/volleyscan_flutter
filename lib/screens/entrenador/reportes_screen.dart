import 'package:flutter/material.dart';

import '../../models/equipo.dart';
import '../../models/reporte_entrenador_data.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../theme/dash_colors.dart';
import '../../utils/exportador_reportes.dart';
import '../../widgets/entrenador/equipos/equipos_common_widgets.dart';
import '../../widgets/entrenador/gestion/gestion_athlete.dart';
import '../../widgets/entrenador/reportes/reportes_comparar_tab.dart';
import '../../widgets/entrenador/reportes/reportes_detalle_deportista_card.dart';
import '../../widgets/entrenador/reportes/reportes_exportar_paso.dart';
import '../../widgets/entrenador/reportes/reportes_filtros_paso.dart';
import '../../widgets/entrenador/reportes/reportes_header_tabs.dart';
import '../../widgets/entrenador/reportes/reportes_stepper_bar.dart';
import '../../widgets/entrenador/reportes/reportes_vista_previa.dart';

/// Pantalla "Reportes" del Panel de Entrenador (`/panel_entrenador/reportes`)
/// con pestañas **Reportes** (incl. detalle individual) y **Comparar**.
class ReportesScreen extends StatefulWidget {
  const ReportesScreen({super.key});

  @override
  State<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends State<ReportesScreen> {
  String _vista = 'reportes'; // 'reportes' | 'comparar'
  int _step = 1;
  String _tipo = 'individual';
  int? _atletaId, _equipoId;
  late DateTime _desde, _hasta;
  final Map<String, bool> _checks = {for (final k in kReportesSecciones) k: true};
  String _formato = 'pdf';
  bool _exportando = false;

  List<EntrenadorDeportista> _deportistas = const [];
  List<Equipo> _equipos = const [];
  bool _cargandoLista = true, _cargandoRep = false;
  String _errorLista = '', _errorRep = '';
  ReporteEntrenadorData? _reporte;
  int _repToken = 0;

  @override
  void initState() {
    super.initState();
    final hoy = _soloFecha(DateTime.now());
    _hasta = hoy;
    _desde = hoy.subtract(const Duration(days: 29));
    _cargarInicial();
  }

  DateTime _soloFecha(DateTime d) => DateTime(d.year, d.month, d.day);
  String _iso(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _cargarInicial() async {
    if (mounted) setState(() { _cargandoLista = true; _errorLista = ''; });
    try {
      final api = ApiService();
      final res = await Future.wait([
        api.listarDeportistasEntrenador(),
        api.listarEquiposEntrenador(),
      ]);
      if (!mounted) return;
      final deps = res[0] as List<EntrenadorDeportista>;
      setState(() {
        _deportistas = deps;
        _equipos = res[1] as List<Equipo>;
        if (deps.isNotEmpty && !deps.any((d) => d.id == _atletaId)) {
          _atletaId = deps.first.id;
        }
        _cargandoLista = false;
      });
    } on ApiException catch (e) {
      if (!mounted || e.isUnauthorized) return;
      setState(() { _cargandoLista = false; _errorLista = e.message; });
      showAppToast(context, e.message, type: 'error');
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _cargandoLista = false;
        _errorLista = 'No se pudieron cargar tus deportistas.';
      });
    }
  }

  Future<void> _cargarReporte() async {
    final token = ++_repToken;
    if (mounted) setState(() { _cargandoRep = true; _errorRep = ''; });
    try {
      final res = await ApiService().obtenerReporteEntrenador(
        tipo: _tipo,
        desde: _iso(_desde),
        hasta: _iso(_hasta),
        atletaId: _tipo == 'individual' ? _atletaId : null,
        equipoId: _tipo != 'individual' ? _equipoId : null,
      );
      if (!mounted || token != _repToken) return;
      setState(() { _reporte = res; _cargandoRep = false; _errorRep = ''; });
    } on ApiException catch (e) {
      if (!mounted || token != _repToken || e.isUnauthorized) return;
      setState(() { _reporte = null; _cargandoRep = false; _errorRep = e.message; });
      showAppToast(context, e.message, type: 'error');
    } catch (_) {
      if (!mounted || token != _repToken) return;
      setState(() {
        _reporte = null;
        _cargandoRep = false;
        _errorRep = 'No se pudo generar el reporte.';
      });
    }
  }

  Future<void> _exportarActual() async {
    if (_exportando || _reporte == null) return;
    setState(() => _exportando = true);
    try {
      await ExportadorReportes.exportarReporte(reporte: _reporte!, checks: _checks, formato: _formato);
    } catch (_) {
      if (mounted) showAppToast(context, 'No se pudo exportar el reporte en ${_formato.toUpperCase()}.', type: 'error');
    } finally {
      if (mounted) setState(() => _exportando = false);
    }
  }

  bool _validarFiltros() {
    if (_desde.isAfter(_hasta)) {
      showAppToast(context, 'La fecha inicio debe ser menor o igual al fin', type: 'error');
      return false;
    }
    if (_hasta.difference(_desde).inDays + 1 > 366) {
      showAppToast(context, 'El rango máximo permitido es de 366 días', type: 'error');
      return false;
    }
    if (_tipo == 'individual' && _atletaId == null) {
      showAppToast(context, 'Selecciona un deportista', type: 'error');
      return false;
    }
    return true;
  }

  void _goStep(int n) {
    if (n > 1 && !_validarFiltros()) return;
    if (n == 3 && _reporte == null) {
      setState(() => _step = 2);
      _cargarReporte();
      return;
    }
    setState(() => _step = n);
    if (n == 2) _cargarReporte();
  }

  void _reset() {
    final hoy = _soloFecha(DateTime.now());
    setState(() {
      _tipo = 'individual';
      _atletaId = _deportistas.isNotEmpty ? _deportistas.first.id : null;
      _equipoId = null;
      _hasta = hoy;
      _desde = hoy.subtract(const Duration(days: 29));
      for (final k in _checks.keys) { _checks[k] = true; }
      _reporte = null;
      _errorRep = '';
    });
    showAppToast(context, 'Filtros restablecidos', type: 'info');
  }

  Future<void> _pickFecha({required bool esDesde}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: esDesde ? _desde : _hasta,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null || !mounted) return;
    setState(() => esDesde ? _desde = _soloFecha(picked) : _hasta = _soloFecha(picked));
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: DashColors.bg,
      child: LayoutBuilder(
        builder: (context, c) {
          final mobile = c.maxWidth < 640;
          return RefreshIndicator(
            color: DashColors.blue,
            backgroundColor: DashColors.cardDark,
            onRefresh: () => (_vista == 'reportes' && _step == 2 && _validarFiltros())
                ? _cargarReporte()
                : _cargarInicial(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(mobile ? 14 : 24, mobile ? 64 : 28, mobile ? 14 : 24, 90),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ReportesHeaderTabs(
                        vista: _vista,
                        onSelectVista: (v) => setState(() => _vista = v),
                      ),
                      const SizedBox(height: 16),
                      if (_vista == 'reportes') ...[
                        ReportesStepperBar(step: _step, onSelectStep: _goStep),
                        const SizedBox(height: 18),
                      ],
                      _buildBody(),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody() {
    if (_cargandoLista) return const ReportesPanelMensaje.cargando();
    if (_errorLista.isNotEmpty) return EquipoAlertBanner(text: _errorLista, isError: true, onRetry: _cargarInicial);
    if (_deportistas.isEmpty) return const ReportesPanelMensaje.sinDeportistas();
    if (_vista == 'comparar') {
      return ReportesCompararTab(deportistas: _deportistas, equipos: _equipos);
    }
    if (_step == 1) {
      return ReportesFiltrosPaso(
        tipo: _tipo,
        atletaId: _atletaId,
        equipoId: _equipoId,
        desde: _desde,
        hasta: _hasta,
        checks: _checks,
        deportistas: _deportistas,
        equipos: _equipos,
        onTipoChanged: (v) => setState(() => _tipo = v),
        onAtletaChanged: (v) => setState(() => _atletaId = v),
        onEquipoChanged: (v) => setState(() => _equipoId = v),
        onPickDesde: () => _pickFecha(esDesde: true),
        onPickHasta: () => _pickFecha(esDesde: false),
        onPresetDias: (dias) {
          final hoy = _soloFecha(DateTime.now());
          setState(() { _hasta = hoy; _desde = hoy.subtract(Duration(days: dias - 1)); });
        },
        onCheckChanged: (k, v) => setState(() => _checks[k] = v),
        onReset: _reset,
        onContinuar: () => _goStep(2),
      );
    }
    if (_step == 2) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ReportesVistaPrevia(
            reporte: _reporte,
            checks: _checks,
            cargando: _cargandoRep,
            error: _errorRep,
            onReintentar: _cargarReporte,
            onVolver: () => _goStep(1),
            onExportar: () => _goStep(3),
          ),
          if (_tipo == 'individual' && _atletaId != null && !_cargandoRep && _errorRep.isEmpty)
            ReportesDetalleDeportistaCard(
              atletaId: _atletaId!,
              desde: _iso(_desde),
              hasta: _iso(_hasta),
            ),
        ],
      );
    }
    return ReportesExportarPaso(
      tipo: _tipo,
      desde: _iso(_desde),
      hasta: _iso(_hasta),
      formato: _formato,
      puedeExportar: _reporte != null && !_exportando,
      onSelectFormato: (f) => setState(() => _formato = f),
      onVolver: () => _goStep(2),
      onExportar: _exportarActual,
    );
  }
}
