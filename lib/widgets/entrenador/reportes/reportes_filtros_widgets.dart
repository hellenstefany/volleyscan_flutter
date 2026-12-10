import 'package:flutter/material.dart';

import '../../../theme/dash_colors.dart';

class ReportesSectionLabel extends StatelessWidget {
  final String text;
  const ReportesSectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
        color: DashColors.textMuted,
      ),
    );
  }
}

class ReportesRadioRow extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const ReportesRadioRow({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              size: 18,
              color: selected ? DashColors.coachPurple : DashColors.text3,
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: selected ? DashColors.text1 : DashColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReportesCheckRow extends StatelessWidget {
  final String label;
  final bool checked;
  final ValueChanged<bool> onChanged;
  const ReportesCheckRow({
    super.key,
    required this.label,
    required this.checked,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!checked),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              width: 19,
              height: 19,
              decoration: BoxDecoration(
                color: checked ? DashColors.greenStrong : Colors.transparent,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(
                  color: checked ? DashColors.greenStrong : DashColors.text3,
                  width: 1.8,
                ),
              ),
              child: checked
                  ? const Icon(Icons.check, size: 13, color: DashColors.textPrimary)
                  : null,
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: checked ? DashColors.text1 : DashColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReportesDateButton extends StatelessWidget {
  final String label, value;
  final VoidCallback onTap;
  const ReportesDateButton({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
        decoration: BoxDecoration(
          color: DashColors.hover,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: DashColors.coachBorder),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontSize: 10.5, color: DashColors.textMuted)),
                  const SizedBox(height: 2),
                  Text(value, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: DashColors.text1)),
                ],
              ),
            ),
            const Icon(Icons.calendar_today_outlined, size: 15, color: DashColors.textMuted),
          ],
        ),
      ),
    );
  }
}

class ReportesResumenCard extends StatelessWidget {
  final String tipoLabel, alcance, rangoTexto;
  const ReportesResumenCard({
    super.key,
    required this.tipoLabel,
    required this.alcance,
    required this.rangoTexto,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: DashColors.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DashColors.coachBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Resumen de configuración',
            style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: DashColors.text1),
          ),
          const SizedBox(height: 6),
          Text('$tipoLabel · $alcance', style: const TextStyle(fontSize: 12.5, color: DashColors.textMuted)),
          const SizedBox(height: 4),
          Text(rangoTexto, style: const TextStyle(fontSize: 12, color: DashColors.text3)),
          const SizedBox(height: 14),
          const Text(
            'Al pasar a Vista previa se consultarán los datos reales respetando la privacidad de cada deportista.',
            style: TextStyle(fontSize: 12.5, color: DashColors.textMuted, height: 1.4),
          ),
        ],
      ),
    );
  }
}
