import 'package:flutter/material.dart';
import '../../../models/usuario_progreso_data.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/dash_colors.dart';
import '../shared/dash_card.dart';

class ProgresoFortalezasCard extends StatelessWidget {
  final UsuarioProgresoResponse data;
  final VoidCallback onIrARutinas;

  const ProgresoFortalezasCard({
    super.key,
    required this.data,
    required this.onIrARutinas,
  });

  String _traducirTipJuvenil(String raw, String fallback) {
    final txt = raw.trim();
    if (txt.isEmpty) return fallback;
    final clinico = RegExp(
      r'escápulo|escapulo|balística|balistica|cápsula|capsula|lca|valgo|excéntric|cinética|desviaciones críticas',
      caseSensitive: false,
    );
    if (clinico.hasMatch(txt)) {
      final low = txt.toLowerCase();
      if (low.contains('codo') || low.contains('armado')) {
        return 'Intenta subir un poco más el codo al armar el brazo antes del remate para ganar mayor potencia.';
      }
      if (low.contains('rodilla') || low.contains('caída')) {
        return 'Dobla suave ambas rodillas al aterrizar para caer con equilibrio y cuidar tus piernas.';
      }
      return 'Practica con calma la postura de tus brazos y piernas en tus rutinas recomendadas para subir tu puntaje.';
    }
    return txt;
  }

  String _textoFortaleza() {
    if (data.fortalezas.isNotEmpty) {
      final parts = data.fortalezas
          .take(2)
          .map(
            (f) => _traducirTipJuvenil(
              f.detalle.isNotEmpty ? f.detalle : f.titulo,
              '',
            ),
          )
          .where((t) => t.isNotEmpty)
          .toList();
      if (parts.isNotEmpty) return parts.join(' ');
    }
    if (data.saltoMaximoCm > 0) {
      final saltoTxt = data.saltoMaximoCm == data.saltoMaximoCm.roundToDouble()
          ? '${data.saltoMaximoCm.toInt()}'
          : data.saltoMaximoCm.toStringAsFixed(1);
      return '¡Buen trabajo! Ya alcanzaste $saltoTxt cm de salto máximo. Sigue entrenando para subir aún más.';
    }
    return 'A medida que practiques tus gestos con la cámara verás aquí lo que mejor haces.';
  }

  String _textoMejora() {
    if (data.areasMejora.isNotEmpty) {
      final first = data.areasMejora.first;
      return _traducirTipJuvenil(
        first.detalle.isNotEmpty ? first.detalle : first.titulo,
        'Prueba nuestras rutinas recomendadas para pulir tu brazo y ganar más altura en el salto.',
      );
    }
    return '¡Vas muy parejo en todos tus gestos! Sigue practicando rutinas de agilidad y salto para mantener el ritmo.';
  }

  @override
  Widget build(BuildContext context) {
    final fortalezaBlock = _InsightBlock(
      icon: Icons.check_rounded,
      iconColor: DashColors.green,
      iconBg: DashColors.green.withValues(alpha: 0.16),
      iconBorder: DashColors.green.withValues(alpha: 0.35),
      title: 'Tus Fortalezas',
      body: _textoFortaleza(),
    );

    final mejoraBlock = _InsightBlock(
      icon: Icons.warning_amber_rounded,
      iconColor: DashColors.amber,
      iconBg: DashColors.amber.withValues(alpha: 0.16),
      iconBorder: DashColors.amber.withValues(alpha: 0.35),
      title: 'Qué Mejorar',
      body: _textoMejora(),
      action: InkWell(
        onTap: onIrARutinas,
        borderRadius: BorderRadius.circular(AppRadii.sm),
        child: const Padding(
          padding: EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Practicar en Rutinas',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: DashColors.cyan,
                ),
              ),
              SizedBox(width: 6),
              Icon(
                Icons.arrow_forward_rounded,
                size: 14,
                color: DashColors.cyan,
              ),
            ],
          ),
        ),
      ),
    );

    return DashCard(
      padding: const EdgeInsets.all(18),
      backgroundColor: DashColors.card2,
      borderColor: DashColors.border2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tus Fortalezas y Qué Mejorar',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: DashColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= 680) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: fortalezaBlock),
                    const SizedBox(width: 20),
                    Expanded(child: mejoraBlock),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  fortalezaBlock,
                  const SizedBox(height: 18),
                  mejoraBlock,
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _InsightBlock extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final Color iconBorder;
  final String title;
  final String body;
  final Widget? action;

  const _InsightBlock({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.iconBorder,
    required this.title,
    required this.body,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          margin: const EdgeInsets.only(top: 2),
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(AppRadii.sm),
            border: Border.all(color: iconBorder),
          ),
          child: Icon(icon, size: 18, color: iconColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: DashColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                body,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  height: 1.5,
                  color: DashColors.textSecondary,
                ),
              ),
              if (action != null) ...[
                const SizedBox(height: 8),
                action!,
              ],
            ],
          ),
        ),
      ],
    );
  }
}
