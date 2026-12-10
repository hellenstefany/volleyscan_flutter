import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/dash_colors.dart';

class ProgresoPeriodoOption {
  final String label;
  final String apiValue;

  const ProgresoPeriodoOption({
    required this.label,
    required this.apiValue,
  });
}

const kProgresoPeriodos = <ProgresoPeriodoOption>[
  ProgresoPeriodoOption(label: '7 días', apiValue: 'Últimos 7 días'),
  ProgresoPeriodoOption(label: '30 días', apiValue: 'Últimos 30 días'),
  ProgresoPeriodoOption(label: 'Todo', apiValue: 'Todo el historial'),
];

class ProgresoTopBar extends StatelessWidget {
  final VoidCallback onOpenDrawer;

  const ProgresoTopBar({super.key, required this.onOpenDrawer});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: const BoxDecoration(
        color: DashColors.surface,
        border: Border(bottom: BorderSide(color: DashColors.border)),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.menu_rounded, color: DashColors.text1),
            tooltip: 'Menú',
            onPressed: onOpenDrawer,
          ),
          const SizedBox(width: 4),
          const Expanded(
            child: Text(
              'Progreso',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: DashColors.text1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProgresoHeaderSection extends StatelessWidget {
  final ProgresoPeriodoOption periodo;
  final ValueChanged<ProgresoPeriodoOption> onPeriodoChanged;

  const ProgresoHeaderSection({
    super.key,
    required this.periodo,
    required this.onPeriodoChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Progreso y Estadísticas',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: DashColors.textPrimary,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Analiza tu evolución, precisión de gestos y tiempo de entrenamiento.',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13.5,
            color: DashColors.textSecondary,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: DashColors.card2,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: DashColors.border2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: kProgresoPeriodos.map((opt) {
              final active = opt.apiValue == periodo.apiValue;
              return GestureDetector(
                onTap: () => onPeriodoChanged(opt),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: active ? DashColors.cyan : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: active
                        ? [
                            BoxShadow(
                              color: DashColors.cyan.withValues(alpha: 0.28),
                              blurRadius: 12,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    opt.label,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12.5,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                      color: active
                          ? DashColors.bg
                          : DashColors.textSecondary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: AppSpacing.dashSectionGap),
      ],
    );
  }
}
