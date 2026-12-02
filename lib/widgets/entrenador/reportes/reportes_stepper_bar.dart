import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../../../theme/dash_colors.dart';

/// Barra de 3 pasos ("Filtros", "Vista previa", "Exportar") de Reportes.
class ReportesStepperBar extends StatelessWidget {
  final int step;
  final ValueChanged<int> onSelectStep;

  const ReportesStepperBar({
    super.key,
    required this.step,
    required this.onSelectStep,
  });

  static const _items = [
    (num: 1, label: 'Filtros'),
    (num: 2, label: 'Vista previa'),
    (num: 3, label: 'Exportar'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: AppGradients.coachCardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: DashColors.coachBorder),
      ),
      child: Row(
        children: [
          for (var i = 0; i < _items.length; i++) ...[
            Expanded(
              child: InkWell(
                onTap: () => onSelectStep(_items[i].num),
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _StepBadge(
                        number: _items[i].num,
                        active: step == _items[i].num,
                        done: step > _items[i].num,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          _items[i].label,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: step == _items[i].num
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: step == _items[i].num
                                ? DashColors.text1
                                : step > _items[i].num
                                    ? DashColors.greenTeal
                                    : DashColors.text3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (i < _items.length - 1)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Icon(
                  Icons.chevron_right,
                  size: 16,
                  color: DashColors.text3,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _StepBadge extends StatelessWidget {
  final int number;
  final bool active;
  final bool done;

  const _StepBadge({
    required this.number,
    required this.active,
    required this.done,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: active ? AppGradients.coachPrimaryBtn : null,
        color: done
            ? DashColors.greenStrong
            : active
                ? null
                : DashColors.hover,
        border: (active || done)
            ? null
            : Border.all(color: DashColors.coachBorder),
      ),
      child: done
          ? const Icon(Icons.check, size: 13, color: DashColors.textPrimary)
          : Text(
              '$number',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: active ? DashColors.textPrimary : DashColors.text3,
              ),
            ),
    );
  }
}
