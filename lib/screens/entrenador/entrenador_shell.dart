import 'package:flutter/material.dart';

import 'package:volleyscan_mobile/screens/home_screen.dart';
import 'package:volleyscan_mobile/services/api_service.dart';
import 'package:volleyscan_mobile/theme/dash_colors.dart';
import 'package:volleyscan_mobile/widgets/entrenador/coach_avisos_bell.dart';
import 'package:volleyscan_mobile/widgets/entrenador/coach_exit_dialog.dart';
import 'package:volleyscan_mobile/widgets/entrenador/sidebar_entrenador.dart';
import 'dashboard_screen.dart' as entrenador;
import 'perfil_screen.dart';
import 'equipos_screen.dart';
import 'gestion_screen.dart';
import 'horario_screen.dart';
import 'partidos_screen.dart';
import 'estadisticas_screen.dart';
import 'rutinas_screen.dart';
import 'registro_rutinas_screen.dart';
import 'reportes_screen.dart';
import 'analisis_screen.dart';
import 'configuracion_screen.dart';

class EntrenadorShell extends StatefulWidget {
  const EntrenadorShell({super.key, this.initialId = 'dashboard'});

  final String initialId;

  @override
  State<EntrenadorShell> createState() => _EntrenadorShellState();
}

class _EntrenadorShellState extends State<EntrenadorShell> {
  static const List<String> _tabIds = [
    'dashboard',
    'perfil',
    'gestion',
    'equipos',
    'horario',
    'partidos',
    'estadisticas',
    'rutinas',
    'registro_rutinas',
    'reportes',
    'analisis',
    'configuracion',
  ];

  final _scaffoldKey = GlobalKey<ScaffoldState>();
  late String _selectedId = widget.initialId;
  late final List<int> _tabHistory = [_indexOf(widget.initialId)];

  int _indexOf(String id) {
    final i = _tabIds.indexOf(id);
    return i >= 0 ? i : 0;
  }

  Widget _page() {
    switch (_selectedId) {
      case 'perfil':
        return const PerfilScreen();
      case 'gestion':
        return const GestionScreen();
      case 'equipos':
        return const EquiposScreen();
      case 'horario':
        return const HorarioScreen();
      case 'partidos':
        return const PartidosScreen();
      case 'estadisticas':
        return const EstadisticasScreen();
      case 'rutinas':
        return const RutinasScreen();
      case 'registro_rutinas':
        return const RegistroRutinasScreen();
      case 'reportes':
        return const ReportesScreen();
      case 'analisis':
        return const AnalisisScreen();
      case 'configuracion':
        return const ConfiguracionScreen();
      default:
        return const entrenador.DashboardScreen();
    }
  }

  void _go(String id) {
    _scaffoldKey.currentState?.closeDrawer();
    if (id == _selectedId) return;
    final idx = _indexOf(id);
    setState(() {
      _selectedId = _tabIds[idx];
      if (_tabHistory.isEmpty || _tabHistory.last != idx) {
        _tabHistory.add(idx);
      }
    });
  }

  Future<void> _handleBack(bool didPop) async {
    if (didPop) return;
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      _scaffoldKey.currentState?.closeDrawer();
      return;
    }
    if (_tabHistory.length > 1) {
      setState(() {
        _tabHistory.removeLast();
        _selectedId = _tabIds[_tabHistory.last];
      });
      return;
    }
    final action = await showPanelExitConfirmDialog(context);
    if (!mounted || action == PanelExitAction.cancel) return;
    if (action == PanelExitAction.logout) {
      await ApiService().cerrarSesionCompleta();
    }
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) => _handleBack(didPop),
      child: LayoutBuilder(
        builder: (context, c) {
          final wide = c.maxWidth >= 900;
          if (wide) {
            return Scaffold(
              body: Row(
                children: [
                  EntrenadorSidebar(selectedId: _selectedId, onSelect: _go),
                  Expanded(
                    child: Stack(
                      children: [
                        _page(),
                        Positioned(
                          top: 14,
                          right: 18,
                          child: SafeArea(child: CoachAvisosBell(onNavigate: _go)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }

          return Scaffold(
            key: _scaffoldKey,
            backgroundColor: DashColors.bg,
            drawer: Drawer(
              width: 260,
              backgroundColor: DashColors.sidebarBg,
              child: EntrenadorSidebar(selectedId: _selectedId, onSelect: _go),
            ),
            body: Stack(
              children: [
                SafeArea(bottom: false, child: _page()),
                Positioned(
                  top: 12,
                  left: 12,
                  child: SafeArea(
                    child: Material(
                      color: DashColors.sidebarBg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: const BorderSide(color: DashColors.border2),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => _scaffoldKey.currentState?.openDrawer(),
                        child: const SizedBox(
                          width: 40,
                          height: 40,
                          child: Icon(Icons.menu, color: DashColors.text1, size: 20),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: SafeArea(child: CoachAvisosBell(onNavigate: _go)),
                ),
              ],
            ),
            floatingActionButtonLocation:
                FloatingActionButtonLocation.centerDocked,
            floatingActionButton: SizedBox(
              width: 60,
              height: 60,
              child: FloatingActionButton(
                elevation: 6,
                backgroundColor: DashColors.blue,
                shape: const CircleBorder(
                  side: BorderSide(color: DashColors.blueGlow, width: 4),
                ),
                onPressed: () => _go('analisis'),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
            ),
            bottomNavigationBar: BottomAppBar(
              color: DashColors.sidebarBg,
              height: 66,
              padding: EdgeInsets.zero,
              shape: const CircularNotchedRectangle(),
              notchMargin: 8,
              child: Container(
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: DashColors.borderSubtle)),
                ),
                child: Row(
                  children: [
                    _BarItem(
                      icon: Icons.home_rounded,
                      label: 'Inicio',
                      active: _selectedId == 'dashboard',
                      onTap: () => _go('dashboard'),
                    ),
                    _BarItem(
                      icon: Icons.groups_rounded,
                      label: 'Deportistas',
                      active: _selectedId == 'gestion',
                      onTap: () => _go('gestion'),
                    ),
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            'chat IA',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: _selectedId == 'analisis'
                                  ? DashColors.blueLight
                                  : DashColors.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                    _BarItem(
                      icon: Icons.bar_chart_rounded,
                      label: 'Estadísticas',
                      active: _selectedId == 'estadisticas',
                      onTap: () => _go('estadisticas'),
                    ),
                    _BarItem(
                      icon: Icons.person_rounded,
                      label: 'Perfil',
                      active: _selectedId == 'perfil',
                      onTap: () => _go('perfil'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _BarItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? DashColors.blueLight : DashColors.textMuted;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24, color: color),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
