import 'package:flutter/material.dart';
import '../../../models/usuario_progreso_data.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/dash_colors.dart';
import '../shared/dash_card.dart';

class ProgresoKpiGrid extends StatelessWidget {
  final UsuarioProgresoResponse data;
  final String periodoLabel;

  const ProgresoKpiGrid({
    super.key,
    required this.data,
    required this.periodoLabel,
  });

  String _formatSalto(double v) {
    if (v == v.roundToDouble()) return '${v.toInt()}';
    return v.toStringAsFixed(1);
  }

  String _formatTiempo() {
    if (data.tiempoTotalSeg >= 3600) {
      return '${(data.tiempoTotalSeg / 3600).round()}h';
    }
    return data.tiempoEntrenando.isNotEmpty ? data.tiempoEntrenando : '0m';
  }

  @override
  Widget build(BuildContext context) {
    final mejora = data.mejoraTotalPct;
    final sesionesLabel =
        '${data.totalSesiones} ${data.totalSesiones == 1 ? 'sesión' : 'sesiones'}';

    final cards = <Widget>[
      _KpiCard(
        title: 'Salto Máximo',
        value: '${_formatSalto(data.saltoMaximoCm)} cm',
        badge: data.saltoPromedioCm > 0
            ? 'prom ${_formatSalto(data.saltoPromedioCm)} cm'
            : null,
        badgeBg: DashColors.green.withValues(alpha: 0.16),
        badgeColor: DashColors.successBadgeText,
        icon: Icons.height_rounded,
        iconColor: DashColors.green,
      ),
      _KpiCard(
        title: 'Precisión Técnica',
        value: '${data.puntuacionPromedio}%',
        badge: mejora != 0
            ? (mejora > 0 ? '▲ +$mejora%' : '$mejora%')
            : null,
        badgeBg: (mejora > 0 ? DashColors.green : DashColors.amber)
            .withValues(alpha: 0.16),
        badgeColor:
            mejora > 0 ? DashColors.successBadgeText : DashColors.amber,
        icon: Icons.track_changes_rounded,
        iconColor: DashColors.cyan,
      ),
      _KpiCard(
        title: 'Tiempo Entrenado',
        value: _formatTiempo(),
        badge: sesionesLabel,
        badgeBg: DashColors.surface,
        badgeColor: DashColors.textSecondary,
        icon: Icons.schedule_rounded,
        iconColor: DashColors.textMuted,
      ),
      _KpiCard(
        title: 'Gestos Totales',
        value: '${data.analisisRealizados}',
        badge: periodoLabel,
        badgeBg: DashColors.surface,
        badgeColor: DashColors.textSecondary,
        icon: Icons.sports_volleyball_rounded,
        iconColor: DashColors.cyan,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 640;
        if (isWide) {
          return GridView.count(
            crossAxisCount: constraints.maxWidth >= 920 ? 4 : 2,
            crossAxisSpacing: AppSpacing.dashGap,
            mainAxisSpacing: AppSpacing.dashGap,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 2.1,
            children: cards,
          );
        }
        return Column(
          children: [
            for (var i = 0; i < cards.length; i++) ...[
              cards[i],
              if (i < cards.length - 1) const SizedBox(height: 12),
            ],
          ],
        );
      },
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final String? badge;
  final Color badgeBg;
  final Color badgeColor;
  final IconData icon;
  final Color iconColor;

  const _KpiCard({
    required this.title,
    required this.value,
    this.badge,
    required this.badgeBg,
    required this.badgeColor,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return DashCard(
      padding: const EdgeInsets.all(16),
      backgroundColor: DashColors.card2,
      borderColor: DashColors.border2,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: DashColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      value,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: DashColors.textPrimary,
                      ),
                    ),
                    if (badge != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          badge!,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: badgeColor,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Icon(icon, size: 30, color: iconColor),
        ],
      ),
    );
  }
}
