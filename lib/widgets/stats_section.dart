import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/usuario_extra_api.dart';
import '../theme/app_theme.dart';
import 'common/section_title.dart';
import 'common/tag.dart';

/// Sección de métricas públicas en el Landing, conectada a
/// `GET /api/estadisticas-publicas` (equivalente a `Dashboardcomponent.jsx`).
class StatsSection extends StatefulWidget {
  const StatsSection({super.key});

  @override
  State<StatsSection> createState() => _StatsSectionState();
}

class _StatsSectionState extends State<StatsSection> {
  PublicStatsData? _stats;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    try {
      final data = await ApiService().obtenerEstadisticasPublicas();
      if (!mounted) return;
      setState(() {
        _stats = data;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  String _fmtCount(int value) => value >= 1000
      ? '${(value / 1000).toStringAsFixed(1)}k'
      : '$value';

  @override
  Widget build(BuildContext context) {
    final s = _stats;
    final promedio = s != null
        ? '${s.puntuacionPromedio.toStringAsFixed(1)}%'
        : (_loading ? '…' : '—');
    final atletas = s != null
        ? _fmtCount(s.atletasRegistrados)
        : (_loading ? '…' : '—');
    final entrenadores = s != null
        ? _fmtCount(s.entrenadoresActivos)
        : (_loading ? '…' : '—');
    final sesiones = s != null
        ? _fmtCount(s.sesionesProcesadas)
        : (_loading ? '…' : '—');
    final repeticionesSub = s != null && s.repeticionesEvaluadas > 0
        ? '${_fmtCount(s.repeticionesEvaluadas)} repeticiones evaluadas'
        : 'Sesiones analizadas con IA';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(
          'Resultados que Hablan',
          'Métricas reales de la plataforma VolleyScan',
          trailing: Tag('LIVE DATA', AppColors.cyan),
        ),
        const SizedBox(height: 14),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _StatCard(
                  promedio,
                  'Puntuación Promedio',
                  'Calidad técnica evaluada',
                  AppColors.gold,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  atletas,
                  'Atletas Registrados',
                  'Jugadores activos en VolleyScan',
                  AppColors.cyan,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _StatCard(
                  entrenadores,
                  'Entrenadores Activos',
                  'Coaches acompañando equipos',
                  AppColors.gold,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  sesiones,
                  'Sesiones Procesadas',
                  repeticionesSub,
                  AppColors.cyan,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value, label, sub;
  final Color color;

  const _StatCard(this.value, this.label, this.sub, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            style: const TextStyle(color: AppColors.muted, fontSize: 10),
          ),
        ],
      ),
    );
  }
}
