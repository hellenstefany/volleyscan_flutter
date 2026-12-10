import 'package:flutter/material.dart';

import '../../../models/reporte_deportista_data.dart';
import '../../../models/reporte_entrenador_data.dart';
import '../../../services/api_service.dart';
import '../../../services/reportes_entrenador_api.dart';
import '../../../theme/dash_colors.dart';

/// Tarjeta de detalle integral de un deportista (`GET /api/ia/reportes/deportista`),
/// respetando `analisisRestringido` y `seccionesRestringidas`.
class ReportesDetalleDeportistaCard extends StatefulWidget {
  final int atletaId;
  final String desde;
  final String hasta;

  const ReportesDetalleDeportistaCard({
    super.key,
    required this.atletaId,
    required this.desde,
    required this.hasta,
  });

  @override
  State<ReportesDetalleDeportistaCard> createState() =>
      _ReportesDetalleDeportistaCardState();
}

class _ReportesDetalleDeportistaCardState
    extends State<ReportesDetalleDeportistaCard> {
  ReporteDeportistaData? _data;
  bool _loading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void didUpdateWidget(covariant ReportesDetalleDeportistaCard old) {
    super.didUpdateWidget(old);
    if (old.atletaId != widget.atletaId ||
        old.desde != widget.desde ||
        old.hasta != widget.hasta) {
      _cargar();
    }
  }

  Future<void> _cargar() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _error = '';
      });
    }
    try {
      final res = await ApiService().obtenerReporteDeportista(
        atletaId: widget.atletaId,
        desde: widget.desde,
        hasta: widget.hasta,
      );
      if (!mounted) return;
      setState(() {
        _data = res;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted || e.isUnauthorized) return;
      setState(() {
        _loading = false;
        _error = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'No se pudo cargar el detalle integral del deportista.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: DashColors.cardDark,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: DashColors.coachBorder),
      ),
      child: _loading
          ? const Row(
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: DashColors.blueLight,
                  ),
                ),
                SizedBox(width: 10),
                Text(
                  'Cargando detalle integral del deportista…',
                  style: TextStyle(color: DashColors.textMuted, fontSize: 13),
                ),
              ],
            )
          : _error.isNotEmpty || _data == null
              ? Text(
                  _error.isNotEmpty ? _error : 'Sin datos adicionales.',
                  style: const TextStyle(color: DashColors.red, fontSize: 13),
                )
              : _buildBody(_data!),
    );
  }

  Widget _buildBody(ReporteDeportistaData d) {
    final rest = d.analisisRestringido;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.person_search_rounded, color: DashColors.accent2, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Detalle integral · ${d.nombreCompleto}',
                style: const TextStyle(
                  color: DashColors.text1,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        if (rest || d.seccionesRestringidas.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: DashColors.amber.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: DashColors.amber.withValues(alpha: 0.4)),
            ),
            child: Row(
              children: [
                const Icon(Icons.lock_outline, color: DashColors.amber, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    d.seccionesRestringidas.isNotEmpty
                        ? 'Análisis IA restringido (${d.seccionesRestringidas.join(', ')}). Se muestran asistencia, rutinas y partidos.'
                        : 'El deportista no comparte su análisis de IA. Se muestran asistencia, rutinas y partidos.',
                    style: const TextStyle(color: DashColors.text1, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _miniStat(
              'Media IA',
              rest
                  ? 'No comparte'
                  : (d.puntuacionMedia != null ? '${d.puntuacionMedia!.round()}%' : '—'),
            ),
            _miniStat(
              'Rutinas',
              d.cumplimiento != null ? '${d.cumplimiento!.round()}%' : '—',
            ),
            _miniStat(
              'Asistencia',
              d.asistenciaPct != null
                  ? '${d.asistenciaPct!.round()}% (${d.presentes}P/${d.ausencias}A)'
                  : '—',
            ),
            _miniStat(
              'Partidos',
              '${d.partidosJugados} (${d.partidosGanados}G-${d.partidosPerdidos}P)',
            ),
          ],
        ),
        if (d.fortalezas.isNotEmpty) ...[
          const SizedBox(height: 12),
          const Text(
            'FORTALEZAS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: DashColors.green,
            ),
          ),
          const SizedBox(height: 4),
          for (final f in d.fortalezas.take(4))
            Text('• $f', style: const TextStyle(color: DashColors.text1, fontSize: 12.5)),
        ],
        if (d.porMejorar.isNotEmpty) ...[
          const SizedBox(height: 10),
          const Text(
            'POR MEJORAR',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: DashColors.amber,
            ),
          ),
          const SizedBox(height: 4),
          for (final f in d.porMejorar.take(4))
            Text('• $f', style: const TextStyle(color: DashColors.text1, fontSize: 12.5)),
        ],
        if (!rest && d.porTecnica.isNotEmpty) ...[
          const SizedBox(height: 10),
          const Text(
            'POR TÉCNICA',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: DashColors.textMuted,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final t in d.porTecnica)
                Chip(
                  backgroundColor: DashColors.card2,
                  side: const BorderSide(color: DashColors.coachBorder),
                  label: Text(
                    '${kReportesTecnicas[t.tecnica] ?? t.tecnica}: ${t.promedio != null ? '${t.promedio!.round()}%' : '—'}',
                    style: const TextStyle(color: DashColors.text1, fontSize: 12),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _miniStat(String label, String val) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: DashColors.card2,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: DashColors.coachBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 11, color: DashColors.textMuted)),
            const SizedBox(height: 2),
            Text(
              val,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: DashColors.text1,
              ),
            ),
          ],
        ),
      );
}
