import 'package:flutter/material.dart';

import '../../theme/dash_colors.dart';

/// Padding estándar para las pantallas del Panel de Entrenador dentro de
/// `EntrenadorShell`.
///
/// En anchos menores a `900px`, el shell superpone los botones flotantes de
/// menú (izquierda) y avisos (derecha) en `top: 12..52`, por lo que se reserva
/// `64px` arriba para que el contenido empiece siempre debajo de ellos.
EdgeInsets coachPagePadding(double maxWidth) {
  final mobile = maxWidth < 640;
  final floatingTopBar = maxWidth < 900;
  return EdgeInsets.fromLTRB(
    mobile ? 14 : 24,
    floatingTopBar ? 64 : 28,
    mobile ? 14 : 24,
    90,
  );
}

/// Encabezado estándar reutilizable (misma jerarquía visual que Estadísticas):
/// título (`30px`, `w800`, `letterSpacing: -0.6`, `DashColors.text1`),
/// subtítulo (`14px`, `DashColors.textMuted`), etiqueta superior opcional y
/// controles opcionales a la derecha o debajo.
class CoachPageHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? eyebrow;
  final Widget? trailing;
  final Widget? bottom;

  const CoachPageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.eyebrow,
    this.trailing,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (eyebrow != null && eyebrow!.isNotEmpty) ...[
          Text(
            eyebrow!,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
              color: DashColors.accent2,
            ),
          ),
          const SizedBox(height: 4),
        ],
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            color: DashColors.text1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 14,
            color: DashColors.textMuted,
          ),
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (trailing != null)
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 16,
            runSpacing: 12,
            children: [titleBlock, trailing!],
          )
        else
          titleBlock,
        if (bottom != null) ...[
          const SizedBox(height: 14),
          bottom!,
        ],
      ],
    );
  }
}
