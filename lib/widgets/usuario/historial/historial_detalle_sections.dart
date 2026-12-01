import 'package:flutter/material.dart';
import '../../../models/historial_sesion_data.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/dash_colors.dart';
import '../shared/dash_card.dart';
import 'historial_sesion_card.dart';

class HistorialDiagnosticoCard extends StatelessWidget {
  final int score;
  final String? diagnostico;
  final VoidCallback onIrARutinas;

  const HistorialDiagnosticoCard({
    super.key,
    required this.score,
    this.diagnostico,
    required this.onIrARutinas,
  });

  String _mensaje() {
    if (diagnostico != null && diagnostico!.trim().isNotEmpty) {
      return diagnostico!.trim();
    }
    if (score >= 85) {
      return '¡Gran jugada! Mantuviste buena postura, buen salto y una caída muy segura. Sigue practicando para hacerlo todavía más constante.';
    }
    if (score >= 60) {
      return 'Buen trabajo general. Ajusta la postura de brazos y piernas para ganar mayor alcance y precisión.';
    }
    return 'Flexiona bien las piernas antes de despegar y sube el brazo con calma para lograr un golpe más alto y firme.';
  }

  @override
  Widget build(BuildContext context) {
    return DashCard(
      padding: const EdgeInsets.all(16),
      backgroundColor: DashColors.surface,
      borderColor: DashColors.border2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Lo más importante',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: DashColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _mensaje(),
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              height: 1.45,
              color: DashColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          const Divider(color: DashColors.border, height: 1),
          const SizedBox(height: 10),
          InkWell(
            onTap: onIrARutinas,
            borderRadius: BorderRadius.circular(AppRadii.sm),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.fitness_center_rounded,
                  size: 14,
                  color: DashColors.cyan,
                ),
                SizedBox(width: 6),
                Text(
                  'Ejercicios sugeridos',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: DashColors.cyan,
                  ),
                ),
                SizedBox(width: 4),
                Icon(
                  Icons.arrow_forward_rounded,
                  size: 13,
                  color: DashColors.cyan,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class HistorialFasesGrid extends StatelessWidget {
  final Map<String, int> fasesScores;
  final int fallbackScore;

  const HistorialFasesGrid({
    super.key,
    required this.fasesScores,
    required this.fallbackScore,
  });

  @override
  Widget build(BuildContext context) {
    final fases = [
      ('Fase 1:', 'Preparación', fasesScores['fase_1'] ?? fallbackScore),
      ('Fase 2:', 'Salto y Armado', fasesScores['fase_2'] ?? fallbackScore),
      ('Fase 3:', 'Contacto Crítico', fasesScores['fase_3'] ?? fallbackScore),
      (
        'Fase 4:',
        'Finalización / Caída',
        fasesScores['fase_4'] ?? fallbackScore,
      ),
    ];

    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.85,
      children: fases.map((f) {
        final color = scoreRingColor(f.$3);
        final estado = f.$3 >= 80
            ? 'Óptimo'
            : (f.$3 >= 60 ? 'Bueno' : 'A mejorar');
        return Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppRadii.btn),
            border: Border.all(color: color.withValues(alpha: 0.45)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                f.$1,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: DashColors.textPrimary,
                ),
              ),
              Text(
                f.$2,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: DashColors.textSecondary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '(${f.$3}% $estado)',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class HistorialRepeticionesSection extends StatelessWidget {
  final List<HistorialRepeticion> repeticiones;

  const HistorialRepeticionesSection({super.key, required this.repeticiones});

  @override
  Widget build(BuildContext context) {
    if (repeticiones.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Repeticiones (${repeticiones.length})',
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: DashColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        ...repeticiones.map((r) {
          final color = scoreRingColor(r.puntuacion);
          final salto = r.alturaSalto > 0
              ? ' · Salto ${r.alturaSalto.toStringAsFixed(1)} cm'
              : '';
          final vuelo = r.duracionVueloMs > 0
              ? ' · Vuelo ${r.duracionVueloMs} ms'
              : '';
          final brazo = r.brazo.isNotEmpty ? ' · Brazo ${r.brazo}' : '';
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: DashColors.surface,
              borderRadius: BorderRadius.circular(AppRadii.btn),
              border: Border.all(color: DashColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Repetición #${r.numero}${r.valida ? '' : ' (descartada)'}',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: DashColors.textPrimary,
                        ),
                      ),
                      if (salto.isNotEmpty ||
                          vuelo.isNotEmpty ||
                          brazo.isNotEmpty)
                        Text(
                          '$salto$vuelo$brazo'.replaceFirst(' · ', ''),
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11.5,
                            color: DashColors.textMuted,
                          ),
                        ),
                    ],
                  ),
                ),
                Text(
                  '${r.puntuacion}/100',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class HistorialErroresPuntosSection extends StatelessWidget {
  final List<HistorialErrorDetectado> errores;
  final List<HistorialPuntoClave> puntos;
  final List<String> fortalezas;

  const HistorialErroresPuntosSection({
    super.key,
    required this.errores,
    required this.puntos,
    required this.fortalezas,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (errores.isNotEmpty) ...[
          const Text(
            'Errores detectados',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: DashColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          ...errores.map(
            (e) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: DashColors.amber.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(AppRadii.btn),
                border: Border.all(
                  color: DashColors.amber.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${e.nombre.isNotEmpty ? e.nombre : e.medidaId} (${e.ocurrencias}x)',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: DashColors.amber,
                    ),
                  ),
                  if (e.mensaje.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      e.mensaje,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: DashColors.textSecondary,
                      ),
                    ),
                  ],
                  if (e.ejercicio.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Ejercicio: ${e.ejercicio}',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11.5,
                        color: DashColors.cyan,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (puntos.isNotEmpty) ...[
          const Text(
            'Puntos clave y ángulos',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: DashColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          ...puntos.map((p) {
            final val = p.anguloGrados ?? p.valorPromedio;
            final valTxt = val != null
                ? '${val.toStringAsFixed(1)} ${p.unidad}'.trim()
                : '—';
            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: DashColors.surface,
                borderRadius: BorderRadius.circular(AppRadii.sm),
                border: Border.all(color: DashColors.border),
              ),
              child: Row(
                children: [
                  Icon(
                    p.aprobado
                        ? Icons.check_circle_rounded
                        : Icons.info_outline_rounded,
                    size: 16,
                    color: p.aprobado ? DashColors.green : DashColors.amber,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      p.nombre,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12.5,
                        color: DashColors.text1,
                      ),
                    ),
                  ),
                  Text(
                    valTxt,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: DashColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 12),
        ],
        if (fortalezas.isNotEmpty) ...[
          const Text(
            'Fortalezas',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: DashColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          ...fortalezas.map(
            (f) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_rounded,
                    size: 16,
                    color: DashColors.green,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      f,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12.5,
                        color: DashColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
