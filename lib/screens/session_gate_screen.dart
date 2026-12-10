import 'package:flutter/material.dart';

import '../services/session_validator.dart';
import '../theme/app_theme.dart';
import '../widgets/auth/auth_logo.dart';
import 'dashboard_screen.dart';
import 'entrenador/entrenador_shell.dart';
import 'home_screen.dart';

/// Pantalla de arranque silenciosa que valida el JWT almacenado mediante
/// `GET /api/auth/me` y redirige automáticamente según el rol.
class SessionGateScreen extends StatefulWidget {
  const SessionGateScreen({super.key});

  @override
  State<SessionGateScreen> createState() => _SessionGateScreenState();
}

class _SessionGateScreenState extends State<SessionGateScreen> {
  @override
  void initState() {
    super.initState();
    _resolverDestino();
  }

  Future<void> _resolverDestino() async {
    final usuario = await SessionValidator.validateStoredSession();
    if (!mounted) return;

    final Widget destino;
    if (usuario == null) {
      destino = const HomeScreen();
    } else {
      final rol = (usuario['rol'] ?? '').toString().trim().toLowerCase();
      if (rol == 'entrenador') {
        destino = const EntrenadorShell();
      } else {
        final nombre = (usuario['nombre'] ?? '').toString().trim();
        destino = DashboardScreen(userName: nombre);
      }
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => destino),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            AuthLogo(),
            SizedBox(height: 20),
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppColors.cyan,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
