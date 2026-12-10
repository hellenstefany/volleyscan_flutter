import 'package:flutter/material.dart';

import '../../../theme/dash_colors.dart';
import 'config_nav.dart';

/// Layout responsivo del cuerpo de Configuración del Entrenador.
class ConfigBodyLayout extends StatelessWidget {
  final bool narrow;
  final String section;
  final ValueChanged<String> onSelectSection;
  final Future<void> Function() onRefresh;
  final Widget Function(double width) sectionBuilder;

  const ConfigBodyLayout({
    super.key,
    required this.narrow,
    required this.section,
    required this.onSelectSection,
    required this.onRefresh,
    required this.sectionBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final wideLayout = c.maxWidth >= 760;
        final pad = narrow ? 16.0 : 28.0;
        if (wideLayout) {
          return Padding(
            padding: EdgeInsets.all(pad),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 180,
                  child: ConfigNav(
                    section: section,
                    onSelect: onSelectSection,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: RefreshIndicator(
                    color: DashColors.coachPurple,
                    onRefresh: onRefresh,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: sectionBuilder(c.maxWidth),
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        return RefreshIndicator(
          color: DashColors.coachPurple,
          onRefresh: onRefresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(pad, pad, pad, 110),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ConfigNav(
                  horizontal: true,
                  section: section,
                  onSelect: onSelectSection,
                ),
                const SizedBox(height: 16),
                sectionBuilder(c.maxWidth),
              ],
            ),
          ),
        );
      },
    );
  }
}
