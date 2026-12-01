import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/dash_colors.dart';

class HistorialFiltroTecnica {
  final String value;
  final String label;

  const HistorialFiltroTecnica(this.value, this.label);
}

const kHistorialFiltros = <HistorialFiltroTecnica>[
  HistorialFiltroTecnica('all', 'Todas'),
  HistorialFiltroTecnica('remate', 'Remate'),
  HistorialFiltroTecnica('saque', 'Saque'),
  HistorialFiltroTecnica('pase', 'Voleo'),
  HistorialFiltroTecnica('bloqueo', 'Bloqueo'),
  HistorialFiltroTecnica('recepcion', 'Recepción'),
];

class HistorialTopBar extends StatelessWidget {
  final VoidCallback onOpenDrawer;

  const HistorialTopBar({super.key, required this.onOpenDrawer});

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
              'Historial',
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

class HistorialHeaderSection extends StatelessWidget {
  final String selectedFilter;
  final ValueChanged<String> onFilterChanged;
  final VoidCallback onNuevaSesion;
  final VoidCallback onActualizar;
  final bool loading;

  const HistorialHeaderSection({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
    required this.onNuevaSesion,
    required this.onActualizar,
    required this.loading,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Historial de Entrenamientos',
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
          'Consulta tus sesiones pasadas, puntajes y detalles de tus gestos.',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13.5,
            color: DashColors.textSecondary,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            ElevatedButton.icon(
              onPressed: onNuevaSesion,
              icon: const Icon(Icons.videocam_rounded, size: 17),
              label: const Text('Nueva Sesión IA'),
              style: ElevatedButton.styleFrom(
                backgroundColor: DashColors.cyan,
                foregroundColor: DashColors.bg,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 11,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
                textStyle: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: loading ? null : onActualizar,
              icon: Icon(
                Icons.refresh_rounded,
                size: 16,
                color: loading ? DashColors.textMuted : DashColors.text1,
              ),
              label: const Text('Actualizar'),
              style: OutlinedButton.styleFrom(
                foregroundColor: DashColors.text1,
                side: const BorderSide(color: DashColors.border2),
                backgroundColor: DashColors.card2,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 11,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
                textStyle: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: kHistorialFiltros.map((f) {
              final active = f.value == selectedFilter;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => onFilterChanged(f.value),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: active ? DashColors.cyan : DashColors.card2,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: active ? DashColors.cyan : DashColors.border2,
                      ),
                    ),
                    child: Text(
                      f.label,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12.5,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                        color: active ? DashColors.bg : DashColors.textSecondary,
                      ),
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
