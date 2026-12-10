import 'package:flutter/material.dart';
import '../../../models/usuario_progreso_data.dart';
import '../../../theme/dash_colors.dart';
import '../shared/dash_card.dart';

class _GestoDef {
  final String key;
  final String label;
  const _GestoDef(this.key, this.label);
}

const _ordenGestos = <_GestoDef>[
  _GestoDef('remate', 'Remate'),
  _GestoDef('saque', 'Saque'),
  _GestoDef('voleo', 'Voleo'),
  _GestoDef('bloqueo', 'Bloqueo'),
  _GestoDef('recepcion', 'Recepción'),
];

class ProgresoPrecisionGestosCard extends StatelessWidget {
  final List<TecnicaRendimiento> rendimientoPorTecnica;

  const ProgresoPrecisionGestosCard({
    super.key,
    required this.rendimientoPorTecnica,
  });

  List<Color> _barGradient(int valor) {
    if (valor >= 85) return const [DashColors.green, DashColors.teal];
    if (valor >= 80) return const [DashColors.sky, DashColors.cyan];
    return const [DashColors.orange, DashColors.amber];
  }

  @override
  Widget build(BuildContext context) {
    final byKey = {
      for (final item in rendimientoPorTecnica)
        item.tecnica.trim().toLowerCase(): item,
    };

    return DashCard(
      padding: const EdgeInsets.all(18),
      backgroundColor: DashColors.card2,
      borderColor: DashColors.border2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Precisión por Gesto',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: DashColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          ..._ordenGestos.asMap().entries.map((entry) {
            final idx = entry.key;
            final g = entry.value;
            final match = byKey[g.key];
            final valor = (match?.valor ?? 0).clamp(0, 100);
            final widthFactor = valor > 0 ? (valor / 100.0).clamp(0.18, 1.0) : 0.0;

            return Padding(
              padding: EdgeInsets.only(
                bottom: idx < _ordenGestos.length - 1 ? 14 : 0,
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 86,
                    child: Text(
                      g.label,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: DashColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      height: 22,
                      decoration: BoxDecoration(
                        color: DashColors.surface,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        alignment: Alignment.centerLeft,
                        children: [
                          if (valor > 0)
                            FractionallySizedBox(
                              widthFactor: widthFactor,
                              child: Container(
                                height: 22,
                                padding: const EdgeInsets.only(right: 10),
                                alignment: Alignment.centerRight,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: _barGradient(valor),
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '$valor%',
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: DashColors.bg,
                                  ),
                                ),
                              ),
                            )
                          else
                            const Padding(
                              padding: EdgeInsets.only(left: 12),
                              child: Text(
                                'Sin datos aún',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 11,
                                  color: DashColors.textMuted,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
