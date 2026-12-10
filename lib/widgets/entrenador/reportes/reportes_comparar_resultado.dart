import 'package:flutter/material.dart';

import '../../../models/reporte_comparativa_data.dart';
import '../../../models/reporte_entrenador_data.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/dash_colors.dart';
import '../../../utils/exportador_reportes.dart';
import '../equipos/equipos_common_widgets.dart';

/// Renderiza el resultado de `GET /api/ia/reportes/comparar` con advertencias,
/// gráfica de barras horizontales, tabla comparativa y exportación CSV/PDF.
class ReportesCompararResultado extends StatefulWidget {
  final ReporteCompararData datos;

  const ReportesCompararResultado({super.key, required this.datos});

  @override
  State<ReportesCompararResultado> createState() =>
      _ReportesCompararResultadoState();
}

class _ReportesCompararResultadoState extends State<ReportesCompararResultado> {
  String? _claveActiva;
  bool _exporting = false;

  static const _barColors = [
    Color(0xFF7C5CFC),
    Color(0xFF38BDF8),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
    Color(0xFFEC4899),
    Color(0xFF6366F1),
  ];

  Future<void> _exportar(String formato) async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      await ExportadorReportes.exportarComparativa(
        data: widget.datos,
        formato: formato,
      );
    } catch (_) {
      if (mounted) {
        showAppToast(
          context,
          'No se pudo exportar en ${formato.toUpperCase()}.',
          type: 'error',
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.datos;
    if (d.tabla.isEmpty) {
      return const Text(
        'No hay métricas suficientes para comparar.',
        style: TextStyle(color: DashColors.textMuted),
      );
    }
    final fila = d.tabla.firstWhere(
      (f) => f.clave == _claveActiva,
      orElse: () => d.tabla.first,
    );
    double maxVal = 1;
    for (final v in fila.valores) {
      if ((v.valor ?? 0) > maxVal) maxVal = v.valor!;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Comparativa de ${d.tipo}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: DashColors.text1,
                  ),
                ),
                Text(
                  d.tipo == 'periodos'
                      ? '${formatReporteFecha(d.anteriorDesde)} – ${formatReporteFecha(d.anteriorHasta)} vs ${formatReporteFecha(d.desde)} – ${formatReporteFecha(d.hasta)}'
                      : '${formatReporteFecha(d.desde)} – ${formatReporteFecha(d.hasta)}',
                  style: const TextStyle(fontSize: 12, color: DashColors.textMuted),
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              children: [
                EquipoSecButton(
                  label: _exporting ? 'Exportando…' : 'Exportar CSV',
                  mini: true,
                  onTap: () => _exportar('csv'),
                ),
                EquipoPrimButton(
                  label: 'Exportar PDF',
                  mini: true,
                  onTap: () => _exportar('pdf'),
                ),
              ],
            ),
          ],
        ),
        for (final adv in d.advertencias) ...[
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
                const Icon(Icons.info_outline, color: DashColors.amber, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    adv,
                    style: const TextStyle(color: DashColors.text1, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: DashColors.cardDark,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: DashColors.coachBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                initialValue: fila.clave,
                dropdownColor: DashColors.cardDark,
                style: const TextStyle(color: DashColors.text1, fontSize: 13),
                decoration: const InputDecoration(
                  labelText: 'Métrica a graficar',
                  isDense: true,
                ),
                items: [
                  for (final f in d.tabla)
                    DropdownMenuItem(value: f.clave, child: Text(f.titulo)),
                ],
                onChanged: (v) => setState(() => _claveActiva = v),
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < d.items.length; i++)
                _buildBarRow(
                  label: d.items[i].titulo(d.tipo),
                  val: i < fila.valores.length ? fila.valores[i] : const CompararValor(),
                  unidad: fila.unidad,
                  maxVal: maxVal,
                  color: _barColors[i % _barColors.length],
                  mejor: fila.mejores.contains(d.items[i].id),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(DashColors.card2),
            dataRowColor: WidgetStateProperty.all(DashColors.cardDark),
            columns: [
              const DataColumn(
                label: Text('Métrica', style: TextStyle(color: DashColors.text1)),
              ),
              for (final it in d.items)
                DataColumn(
                  label: Text(
                    it.titulo(d.tipo),
                    style: const TextStyle(color: DashColors.text1),
                  ),
                ),
              if (d.items.length == 2)
                const DataColumn(
                  label: Text('Dif.', style: TextStyle(color: DashColors.text1)),
                ),
            ],
            rows: [
              for (final f in d.tabla)
                DataRow(
                  cells: [
                    DataCell(
                      Text(f.titulo, style: const TextStyle(color: DashColors.text1, fontSize: 12.5)),
                    ),
                    for (final v in f.valores)
                      DataCell(
                        Text(
                          v.restringido
                              ? 'No comparte'
                              : (v.valor == null ? '—' : '${v.valor}${f.unidad}'),
                          style: TextStyle(
                            color: v.restringido ? DashColors.amber : DashColors.text1,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                    if (d.items.length == 2)
                      DataCell(
                        Text(
                          f.diferencia == null
                              ? '—'
                              : '${f.diferencia! > 0 ? '+' : ''}${f.diferencia}',
                          style: const TextStyle(color: DashColors.accent2, fontSize: 12.5),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBarRow({
    required String label,
    required CompararValor val,
    required String unidad,
    required double maxVal,
    required Color color,
    required bool mejor,
  }) {
    final pct = val.valor == null ? 0.0 : (val.valor! / maxVal).clamp(0.03, 1.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(color: DashColors.text1, fontSize: 12.5),
                ),
              ),
              Text(
                val.restringido
                    ? 'No comparte'
                    : (val.valor == null ? 'sin dato' : '${val.valor}$unidad${mejor ? ' ★' : ''}'),
                style: TextStyle(
                  color: val.restringido
                      ? DashColors.amber
                      : (mejor ? DashColors.green : DashColors.textMuted),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: val.restringido ? 0 : pct,
              minHeight: 8,
              backgroundColor: DashColors.card2,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}
