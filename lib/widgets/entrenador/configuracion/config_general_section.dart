import 'package:flutter/material.dart';

import 'config_btn.dart';
import 'config_card.dart';
import 'config_data.dart';
import 'config_field_row.dart';
import 'config_section_header.dart';
import 'config_select.dart';
import 'config_theme.dart';
import 'config_toggle.dart';

class ConfigGeneralSection extends StatelessWidget {
  final double width;
  final Map<String, dynamic> values;
  final ConfigSetter onSet;
  final VoidCallback onLogout;
  final bool loggingOut;

  const ConfigGeneralSection({
    super.key,
    required this.width,
    required this.values,
    required this.onSet,
    required this.onLogout,
    this.loggingOut = false,
  });

  Widget _mappedSelect(
    String key,
    Map<String, String> labels, {
    double w = 170,
  }) {
    final code = (values[key] ?? labels.keys.first).toString();
    final currentLabel = labels[code] ?? labels.values.first;
    return ConfigSelect(
      value: currentLabel,
      options: labels.values.toList(),
      width: w,
      onChanged: (selectedLabel) {
        final entry = labels.entries.firstWhere(
          (e) => e.value == selectedLabel,
          orElse: () => labels.entries.first,
        );
        onSet(key, entry.key);
      },
    );
  }

  Widget _toggle(String key) =>
      ConfigValueToggle(values: values, id: key, onSet: onSet);

  @override
  Widget build(BuildContext context) {
    final main = ConfigCard(
      children: [
        ConfigFieldRow(
          name: 'Unidad de medida',
          trailing: _mappedSelect('unidad_medida', configUnidadesLabels),
        ),
        ConfigFieldRow(
          name: 'Calidad de video para análisis',
          trailing: _mappedSelect('calidad_video', configVideoLabels),
        ),
        ConfigFieldRow(
          name: 'Guardar videos automáticamente',
          desc: 'Los videos de análisis se guardan en tu historial',
          trailing: _toggle('guardar_videos'),
          last: true,
        ),
      ],
    );

    final side = ConfigCard(
      title: 'Privacidad rápida',
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: Text(
            'Quién puede ver mis análisis',
            style: TextStyle(fontSize: 12, color: ConfigTheme.muted),
          ),
        ),
        _mappedSelect(
          'visibilidad_analisis',
          configVisibilidadLabels,
          w: double.infinity,
        ),
        const SizedBox(height: 14),
        ConfigFieldRow(
          name: 'Permitir comentarios',
          small: true,
          trailing: _toggle('permitir_comentarios'),
        ),
        ConfigFieldRow(
          name: 'Compartir progreso',
          small: true,
          trailing: _toggle('compartir_progreso'),
          last: true,
        ),
        const SizedBox(height: 16),
        ConfigBtn(
          label: loggingOut ? 'Cerrando sesión…' : 'Cerrar sesión',
          style: ConfigBtnStyle.danger,
          expand: true,
          onTap: loggingOut ? () {} : onLogout,
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ConfigSectionHeader(
          'General',
          'Ajusta las preferencias generales de tu cuenta.',
        ),
        if (width >= 900)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: main),
              const SizedBox(width: 16),
              SizedBox(width: 220, child: side),
            ],
          )
        else ...[
          main,
          side,
        ],
      ],
    );
  }
}
