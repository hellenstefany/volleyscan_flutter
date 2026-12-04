import 'package:flutter/material.dart';

import '../../../models/equipo.dart';
import '../../../models/partido_entrenador_data.dart';
import '../../../models/reporte_comparativa_data.dart';
import '../../../services/api_service.dart';
import '../../../services/reportes_entrenador_api.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/dash_colors.dart';
import '../equipos/equipos_common_widgets.dart';
import '../gestion/gestion_athlete.dart';
import 'reportes_comparar_resultado.dart';

/// Pestaña "Comparar" en Reportes del Entrenador (`GET /api/ia/reportes/comparar`).
class ReportesCompararTab extends StatefulWidget {
  final List<EntrenadorDeportista> deportistas;
  final List<Equipo> equipos;

  const ReportesCompararTab({
    super.key,
    required this.deportistas,
    required this.equipos,
  });

  @override
  State<ReportesCompararTab> createState() => _ReportesCompararTabState();
}

class _ReportesCompararTabState extends State<ReportesCompararTab> {
  String _modo = 'deportistas';
  final Set<int> _selIds = {};
  int? _atletaPeriodo;
  int? _equipoPeriodo;
  List<CoachMatchListItem> _partidos = const [];
  bool _cargandoPartidos = false;
  bool _comparando = false;
  String _error = '';
  ReporteCompararData? _resultado;

  late DateTime _desde, _hasta, _desde2, _hasta2;

  @override
  void initState() {
    super.initState();
    final hoy = _soloFecha(DateTime.now());
    _hasta = hoy;
    _desde = hoy.subtract(const Duration(days: 29));
    _hasta2 = _desde.subtract(const Duration(days: 1));
    _desde2 = _hasta2.subtract(const Duration(days: 29));
    if (widget.deportistas.isNotEmpty) {
      _atletaPeriodo = widget.deportistas.first.id;
    }
    _cargarPartidos();
  }

  DateTime _soloFecha(DateTime d) => DateTime(d.year, d.month, d.day);
  String _iso(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _cargarPartidos() async {
    setState(() => _cargandoPartidos = true);
    try {
      final res = await ApiService().listarPartidosEntrenador();
      if (!mounted) return;
      setState(() {
        _partidos = res.partidos;
        _cargandoPartidos = false;
      });
    } catch (_) {
      if (mounted) setState(() => _cargandoPartidos = false);
    }
  }

  void _cambiarModo(String m) {
    if (m == _modo) return;
    setState(() {
      _modo = m;
      _selIds.clear();
      _resultado = null;
      _error = '';
    });
  }

  void _toggleId(int id) {
    final max = kCompararLimites[_modo] ?? 6;
    setState(() {
      if (_selIds.contains(id)) {
        _selIds.remove(id);
      } else if (_selIds.length < max) {
        _selIds.add(id);
      }
    });
  }

  Future<void> _ejecutarComparacion() async {
    if (_modo != 'periodos' && _selIds.length < 2) {
      showAppToast(context, 'Selecciona al menos 2 elementos para comparar.', type: 'error');
      return;
    }
    if (_modo == 'periodos' && _atletaPeriodo == null && _equipoPeriodo == null) {
      showAppToast(context, 'Selecciona un deportista o equipo.', type: 'error');
      return;
    }

    setState(() {
      _comparando = true;
      _error = '';
    });
    try {
      final data = await ApiService().compararReportes(
        tipo: _modo,
        ids: _modo != 'periodos' ? _selIds.toList() : null,
        atletaId: _modo == 'periodos' ? _atletaPeriodo : null,
        equipoId: _modo == 'periodos' ? _equipoPeriodo : null,
        desde: _iso(_desde),
        hasta: _iso(_hasta),
        desde2: _modo == 'periodos' ? _iso(_desde2) : null,
        hasta2: _modo == 'periodos' ? _iso(_hasta2) : null,
      );
      if (!mounted) return;
      setState(() {
        _resultado = data;
        _comparando = false;
      });
    } on ApiException catch (e) {
      if (!mounted || e.isUnauthorized) return;
      setState(() {
        _comparando = false;
        _error = e.message;
      });
      showAppToast(context, e.message, type: 'error');
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _comparando = false;
        _error = 'No se pudo generar la comparativa.';
      });
    }
  }

  Future<void> _pickDate(DateTime current, ValueChanged<DateTime> onPick) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) setState(() => onPick(_soloFecha(picked)));
  }

  @override
  Widget build(BuildContext context) {
    final modoObj = kCompararModos.firstWhere((m) => m.id == _modo);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: DashColors.cardDark,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: DashColors.coachBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final m in kCompararModos)
                    ChoiceChip(
                      label: Text(m.label),
                      selected: _modo == m.id,
                      onSelected: (_) => _cambiarModo(m.id),
                      selectedColor: DashColors.blue.withValues(alpha: 0.3),
                      backgroundColor: DashColors.card2,
                      labelStyle: TextStyle(
                        color: _modo == m.id ? DashColors.accent2 : DashColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                modoObj.ayuda,
                style: const TextStyle(color: DashColors.textMuted, fontSize: 12.5),
              ),
              const SizedBox(height: 12),
              _buildSelector(),
              const SizedBox(height: 12),
              _buildFechas(),
              const SizedBox(height: 14),
              EquipoPrimButton(
                label: _comparando ? 'Comparando…' : 'Comparar ahora',
                onTap: _comparando ? () {} : _ejecutarComparacion,
              ),
            ],
          ),
        ),
        if (_error.isNotEmpty) ...[
          const SizedBox(height: 12),
          EquipoAlertBanner(text: _error, isError: true, onRetry: _ejecutarComparacion),
        ],
        if (_resultado != null) ...[
          const SizedBox(height: 16),
          ReportesCompararResultado(datos: _resultado!),
        ],
      ],
    );
  }

  Widget _buildSelector() {
    if (_modo == 'deportistas') {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final d in widget.deportistas)
            FilterChip(
              label: Text(d.nombreCompleto),
              selected: _selIds.contains(d.id),
              onSelected: (_) => _toggleId(d.id),
            ),
        ],
      );
    }
    if (_modo == 'equipos') {
      if (widget.equipos.isEmpty) {
        return const Text('No tienes equipos registrados.', style: TextStyle(color: DashColors.textMuted));
      }
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final e in widget.equipos)
            FilterChip(
              label: Text(e.nombre),
              selected: _selIds.contains(e.id),
              onSelected: (_) => _toggleId(e.id),
            ),
        ],
      );
    }
    if (_modo == 'partidos') {
      if (_cargandoPartidos) {
        return const Text('Cargando partidos…', style: TextStyle(color: DashColors.textMuted));
      }
      if (_partidos.isEmpty) {
        return const Text('No tienes partidos registrados.', style: TextStyle(color: DashColors.textMuted));
      }
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final p in _partidos.take(16))
            FilterChip(
              label: Text('vs ${p.rival} (${p.fecha})'),
              selected: _selIds.contains(p.id),
              onSelected: (_) => _toggleId(p.id),
            ),
        ],
      );
    }
    // periodos
    return DropdownButtonFormField<int?>(
      initialValue: _atletaPeriodo,
      dropdownColor: DashColors.cardDark,
      style: const TextStyle(color: DashColors.text1, fontSize: 13),
      decoration: const InputDecoration(labelText: 'Deportista a comparar', isDense: true),
      items: [
        for (final d in widget.deportistas)
          DropdownMenuItem<int?>(value: d.id, child: Text(d.nombreCompleto)),
      ],
      onChanged: (v) => setState(() {
        _atletaPeriodo = v;
        _equipoPeriodo = null;
      }),
    );
  }

  Widget _buildFechas() {
    Widget btn(String lbl, DateTime d, ValueChanged<DateTime> onPick) => OutlinedButton(
          onPressed: () => _pickDate(d, onPick),
          style: OutlinedButton.styleFrom(
            foregroundColor: DashColors.text1,
            side: const BorderSide(color: DashColors.coachBorder),
          ),
          child: Text('$lbl: ${_iso(d)}', style: const TextStyle(fontSize: 12)),
        );
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        btn(_modo == 'periodos' ? 'Actual desde' : 'Desde', _desde, (d) => _desde = d),
        btn(_modo == 'periodos' ? 'Actual hasta' : 'Hasta', _hasta, (d) => _hasta = d),
        if (_modo == 'periodos') ...[
          btn('Anterior desde', _desde2, (d) => _desde2 = d),
          btn('Anterior hasta', _hasta2, (d) => _hasta2 = d),
        ],
      ],
    );
  }
}
