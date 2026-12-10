import 'package:flutter/material.dart';

/// Función para mostrar un aviso (toast) desde las secciones.
typedef ConfigToast = void Function(String icon, String msg, [Color color]);

/// Callback para modificar un valor de configuración.
typedef ConfigSetter = void Function(String key, dynamic value);

/// Pestañas oficiales de Configuración del Entrenador (alineadas con Next.js).
const configNavItems = [
  ('General', 'General', Icons.tune_rounded),
  ('notificaciones', 'Notificaciones', Icons.notifications_none_rounded),
  ('seguridad', 'Seguridad', Icons.lock_outline_rounded),
];

const configUnidadesLabels = <String, String>{
  'metrico': 'Métrico (kg, cm)',
  'imperial': 'Imperial (lb, in)',
};

const configVideoLabels = <String, String>{
  'baja': 'Baja',
  'media': 'Media',
  'alta': 'Alta',
};

const configVisibilidadLabels = <String, String>{
  'solo': 'Solo yo',
  'entrenador': 'Mi entrenador',
  'equipo': 'Mi equipo',
  'todos': 'Todos',
};

/// Valores por defecto de los 9 campos persistidos en `GET/PATCH /api/panel/configuracion`.
Map<String, dynamic> configDefaults() => {
      'unidad_medida': 'metrico',
      'calidad_video': 'media',
      'guardar_videos': true,
      'notif_sesion': true,
      'notif_analisis': true,
      'notif_contenido': false,
      'compartir_progreso': true,
      'permitir_comentarios': true,
      'visibilidad_analisis': 'solo',
    };

/// Normaliza la respuesta de `/api/panel/configuracion` a los 9 campos editables.
Map<String, dynamic> configFromApi(Map<String, dynamic> raw) {
  final def = configDefaults();
  final unidad = (raw['unidad_medida'] ?? def['unidad_medida']).toString();
  final video = (raw['calidad_video'] ?? def['calidad_video']).toString();
  final vis =
      (raw['visibilidad_analisis'] ?? def['visibilidad_analisis']).toString();

  return {
    'unidad_medida': configUnidadesLabels.containsKey(unidad) ? unidad : 'metrico',
    'calidad_video': configVideoLabels.containsKey(video) ? video : 'media',
    'guardar_videos': raw['guardar_videos'] is bool
        ? raw['guardar_videos']
        : def['guardar_videos'],
    'notif_sesion': raw['notif_sesion'] is bool
        ? raw['notif_sesion']
        : def['notif_sesion'],
    'notif_analisis': raw['notif_analisis'] is bool
        ? raw['notif_analisis']
        : def['notif_analisis'],
    'notif_contenido': raw['notif_contenido'] is bool
        ? raw['notif_contenido']
        : def['notif_contenido'],
    'compartir_progreso': raw['compartir_progreso'] is bool
        ? raw['compartir_progreso']
        : def['compartir_progreso'],
    'permitir_comentarios': raw['permitir_comentarios'] is bool
        ? raw['permitir_comentarios']
        : def['permitir_comentarios'],
    'visibilidad_analisis':
        configVisibilidadLabels.containsKey(vis) ? vis : 'solo',
  };
}

/// Devuelve únicamente los campos modificados respecto al estado guardado.
Map<String, dynamic> configDiff(
  Map<String, dynamic> current,
  Map<String, dynamic> saved,
) {
  final diff = <String, dynamic>{};
  for (final key in configDefaults().keys) {
    if (current[key] != saved[key]) {
      diff[key] = current[key];
    }
  }
  return diff;
}
