import 'package:flutter/material.dart';

import '../../../models/equipo.dart';
import '../../../models/reporte_entrenador_data.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/dash_colors.dart';
import '../gestion/gestion_athlete.dart';
import 'reportes_filtros_widgets.dart';

/// Paso 1 de Reportes: selección de tipo, deportista/equipo, rango de fechas y secciones.
class ReportesFiltrosPaso extends StatelessWidget {
  final String tipo;
  final int? atletaId;
  final int? equipoId;
  final DateTime desde;
  final DateTime hasta;
  final Map<String, bool> checks;
  final List<EntrenadorDeportista> deportistas;
  final List<Equipo> equipos;
  final ValueChanged<String> onTipoChanged;
  final ValueChanged<int?> onAtletaChanged;
  final ValueChanged<int?> onEquipoChanged;
  final VoidCallback onPickDesde;
  final VoidCallback onPickHasta;
  final ValueChanged<int> onPresetDias;
  final void Function(String key, bool val) onCheckChanged;
  final VoidCallback onReset;
  final VoidCallback onContinuar;

  const ReportesFiltrosPaso({
    super.key,
    required this.tipo,
    required this.atletaId,
    required this.equipoId,
    required this.desde,
    required this.hasta,
    required this.checks,
    required this.deportistas,
    required this.equipos,
    required this.onTipoChanged,
    required this.onAtletaChanged,
    required this.onEquipoChanged,
    required this.onPickDesde,
    required this.onPickHasta,
    required this.onPresetDias,
    required this.onCheckChanged,
    required this.onReset,
    required this.onContinuar,
  });

  String _fmtIso(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final configCard = _buildConfigCard();
    final tipoLabel =
        kReportesTipos.firstWhere((t) => t.id == tipo, orElse: () => kReportesTipos.first).label;
    String alcance = 'Todos tus deportistas';
    if (tipo == 'individual') {
      alcance = deportistas.where((d) => d.id == atletaId).firstOrNull?.nombreCompleto ??
          'Selecciona un deportista';
    } else if (equipoId != null) {
      alcance = equipos.where((e) => e.id == equipoId).firstOrNull?.nombre ?? 'Equipo';
    }
    final resumenCard = ReportesResumenCard(
      tipoLabel: tipoLabel,
      alcance: alcance,
      rangoTexto: '${formatReporteFecha(_fmtIso(desde))} – ${formatReporteFecha(_fmtIso(hasta))}',
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (_, c) {
            if (c.maxWidth >= 780) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: configCard),
                  const SizedBox(width: 16),
                  Expanded(child: resumenCard),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [configCard, const SizedBox(height: 14), resumenCard],
            );
          },
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            OutlinedButton.icon(
              onPressed: onReset,
              icon: const Icon(Icons.restart_alt, size: 17),
              label: const Text('Restablecer'),
              style: OutlinedButton.styleFrom(
                foregroundColor: DashColors.textMuted,
                side: const BorderSide(color: DashColors.coachBorder),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(width: 10),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: AppGradients.coachPrimaryBtn,
                borderRadius: BorderRadius.circular(10),
              ),
              child: ElevatedButton.icon(
                onPressed: onContinuar,
                icon: const Icon(Icons.visibility_outlined, size: 17),
                label: const Text('Vista previa'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: DashColors.textPrimary,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildConfigCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppGradients.coachCardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DashColors.coachBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ReportesSectionLabel('Tipo de reporte'),
          const SizedBox(height: 8),
          for (final t in kReportesTipos)
            ReportesRadioRow(label: t.label, selected: tipo == t.id, onTap: () => onTipoChanged(t.id)),
          const SizedBox(height: 14),
          if (tipo == 'individual') ...[
            const ReportesSectionLabel('Deportista'),
            const SizedBox(height: 8),
            _dropdown<int>(
              value: deportistas.any((d) => d.id == atletaId) ? atletaId : null,
              items: deportistas
                  .map((d) => DropdownMenuItem<int>(value: d.id, child: Text(d.nombreCompleto, overflow: TextOverflow.ellipsis)))
                  .toList(),
              onChanged: onAtletaChanged,
            ),
          ] else ...[
            const ReportesSectionLabel('Equipo (opcional)'),
            const SizedBox(height: 8),
            _dropdown<int?>(
              value: equipos.any((e) => e.id == equipoId) ? equipoId : null,
              items: [
                const DropdownMenuItem<int?>(value: null, child: Text('Todos mis deportistas')),
                ...equipos.map((eq) => DropdownMenuItem<int?>(value: eq.id, child: Text(eq.nombre, overflow: TextOverflow.ellipsis))),
              ],
              onChanged: onEquipoChanged,
            ),
          ],
          const SizedBox(height: 14),
          const ReportesSectionLabel('Rango de fechas (máx. 366 días)'),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: ReportesDateButton(label: 'Desde', value: formatReporteFecha(_fmtIso(desde)), onTap: onPickDesde)),
              const SizedBox(width: 8),
              Expanded(child: ReportesDateButton(label: 'Hasta', value: formatReporteFecha(_fmtIso(hasta)), onTap: onPickHasta)),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final d in const [7, 30, 90])
                ActionChip(
                  label: Text('Últimos $d días', style: const TextStyle(fontSize: 11.5)),
                  backgroundColor: DashColors.hover,
                  side: const BorderSide(color: DashColors.coachBorder),
                  labelStyle: const TextStyle(color: DashColors.textSecondary),
                  onPressed: () => onPresetDias(d),
                ),
            ],
          ),
          const SizedBox(height: 14),
          const ReportesSectionLabel('Incluir secciones'),
          const SizedBox(height: 8),
          for (final k in kReportesSecciones)
            ReportesCheckRow(label: k, checked: checks[k] ?? true, onChanged: (v) => onCheckChanged(k, v)),
        ],
      ),
    );
  }

  Widget _dropdown<T>({
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: DashColors.hover,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: DashColors.coachBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          dropdownColor: DashColors.cardDark,
          style: const TextStyle(fontSize: 13, color: DashColors.text1),
          iconEnabledColor: DashColors.textMuted,
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
