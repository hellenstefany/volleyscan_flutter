import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/dash_colors.dart';
import '../shared/dash_card.dart';

class ProgresoLoadingSkeleton extends StatelessWidget {
  const ProgresoLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < 4; i++) ...[
          Container(
            height: 84,
            decoration: BoxDecoration(
              color: DashColors.card2,
              borderRadius: BorderRadius.circular(AppRadii.md),
              border: Border.all(color: DashColors.border),
            ),
          ),
          const SizedBox(height: 12),
        ],
        Container(
          height: 220,
          decoration: BoxDecoration(
            color: DashColors.card2,
            borderRadius: BorderRadius.circular(AppRadii.md),
            border: Border.all(color: DashColors.border),
          ),
        ),
      ],
    );
  }
}

class ProgresoErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ProgresoErrorCard({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return DashCard(
      padding: const EdgeInsets.all(24),
      backgroundColor: DashColors.card2,
      borderColor: DashColors.dangerOutlineBorder,
      child: Column(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 36,
            color: DashColors.errorText,
          ),
          const SizedBox(height: 10),
          const Text(
            'No se pudo cargar tu progreso',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: DashColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: DashColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Reintentar'),
            style: ElevatedButton.styleFrom(
              backgroundColor: DashColors.blueLight,
              foregroundColor: DashColors.textPrimary,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
              textStyle: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProgresoEmptyCard extends StatelessWidget {
  final VoidCallback onStartAnalysis;

  const ProgresoEmptyCard({super.key, required this.onStartAnalysis});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: DashCard(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
          backgroundColor: DashColors.card2,
          borderColor: DashColors.border2,
          borderRadius: AppRadii.authCard,
          child: Column(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: DashColors.cyan.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  border: Border.all(
                    color: DashColors.cyan.withValues(alpha: 0.35),
                  ),
                ),
                child: const Icon(
                  Icons.track_changes_rounded,
                  size: 30,
                  color: DashColors.cyan,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Aún no tienes estadísticas en este periodo',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: DashColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Graba tu primera jugada en Análisis IA para ver tu altura de salto y precisión por cada gesto de voleibol.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13.5,
                  height: 1.5,
                  color: DashColors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: onStartAnalysis,
                icon: const Icon(Icons.photo_camera_rounded, size: 18),
                label: const Text('Comenzar Análisis IA'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: DashColors.cyan,
                  foregroundColor: DashColors.bg,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 13,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                  textStyle: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
