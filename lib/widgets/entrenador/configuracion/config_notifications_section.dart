import 'package:flutter/material.dart';

import 'config_card.dart';
import 'config_data.dart';
import 'config_field_row.dart';
import 'config_section_header.dart';
import 'config_toggle.dart';

/// Sección Notificaciones de Configuración del Entrenador,
/// conectada a `notif_sesion`, `notif_analisis` y `notif_contenido`.
class ConfigNotificationsSection extends StatelessWidget {
  final Map<String, dynamic> values;
  final ConfigSetter onSet;

  const ConfigNotificationsSection({
    super.key,
    required this.values,
    required this.onSet,
  });

  Widget _toggle(String key) =>
      ConfigValueToggle(values: values, id: key, onSet: onSet);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ConfigSectionHeader(
          'Notificaciones',
          'Elige qué avisos deseas recibir en tu panel de entrenador.',
        ),
        ConfigCard(
          title: 'Alertas y recordatorios',
          children: [
            ConfigFieldRow(
              name: 'Recordatorios de sesión',
              desc: 'Avisos sobre entrenamientos, horarios y eventos próximos',
              trailing: _toggle('notif_sesion'),
            ),
            ConfigFieldRow(
              name: 'Análisis completados',
              desc: 'Notificaciones cuando tus deportistas registren análisis IA',
              trailing: _toggle('notif_analisis'),
            ),
            ConfigFieldRow(
              name: 'Nuevo contenido y novedades',
              desc: 'Consejos técnicos y actualizaciones de la plataforma',
              trailing: _toggle('notif_contenido'),
              last: true,
            ),
          ],
        ),
      ],
    );
  }
}
