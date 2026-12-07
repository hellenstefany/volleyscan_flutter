import 'package:flutter/material.dart';
import '../screens/analysis_screen.dart';
import '../screens/coach_screen.dart';
import '../screens/content_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/history_screen.dart';
import '../screens/matches_screen.dart';
import '../screens/my_level_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/progress_screen.dart';
import '../screens/routines_screen.dart';
import '../screens/schedule_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/teams_screen.dart';

void goToMenuItem(
  BuildContext context,
  String id, {
  required String current,
  String userName = '',
}) {
  final isCurrent = (id == current) ||
      (id == 'dashboard' && current == 'panel') ||
      (id == 'panel' && current == 'dashboard') ||
      (id == 'analisis' && current == 'analisis_ia') ||
      (id == 'analisis_ia' && current == 'analisis') ||
      (id == 'histtrial' && (current == 'historial_ia' || current == 'historial')) ||
      (id == 'historial_ia' && (current == 'histtrial' || current == 'historial')) ||
      (id == 'historial' && (current == 'histtrial' || current == 'historial_ia'));

  if (isCurrent) return;

  final nav = Navigator.of(context);
  final fromDashboard = current == 'dashboard' || current == 'panel';

  void open(Widget screen) {
    final route = MaterialPageRoute(builder: (_) => screen);
    if (fromDashboard) {
      nav.push(route);
    } else {
      nav.pushReplacement(route);
    }
  }

  switch (id) {
    case 'dashboard':
    case 'panel':
      nav.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => DashboardScreen(userName: userName)),
        (route) => false,
      );
      break;
    case 'perfil':
      open(ProfileScreen(userName: userName));
      break;
    case 'entrenador':
      open(const CoachScreen());
      break;
    case 'equipos':
      open(const TeamsScreen());
      break;
    case 'horario':
      open(const ScheduleScreen());
      break;
    case 'partidos':
      open(const MatchesScreen());
      break;
    case 'rutinas':
      open(const RoutinesScreen());
      break;
    case 'mi_nivel':
      open(const MyLevelScreen());
      break;
    case 'historial':
      open(const HistoryScreen());
      break;
    case 'contenido':
      open(const ContentScreen());
      break;
    case 'progreso':
      open(const ProgressScreen());
      break;
    case 'analisis':
    case 'analisis_ia':
      open(const AnalysisScreen());
      break;
    case 'histtrial':
    case 'historial_ia':
      open(const HistoryScreen());
      break;
    case 'notificaciones':
      open(const NotificationsScreen());
      break;
    case 'configuracion':
      open(const SettingsScreen());
      break;
  }
}
