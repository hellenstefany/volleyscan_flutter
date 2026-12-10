import 'dart:async';

import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../theme/dash_colors.dart';
import 'coach_avisos_sheet.dart';

/// Botón campana flotante con contador en vivo (`/api/ia/avisos/contador`)
/// para el Panel de Entrenador, equivalente a `CampanaAvisos.jsx` en Next.js.
class CoachAvisosBell extends StatefulWidget {
  final ValueChanged<String> onNavigate;

  const CoachAvisosBell({super.key, required this.onNavigate});

  @override
  State<CoachAvisosBell> createState() => _CoachAvisosBellState();
}

class _CoachAvisosBellState extends State<CoachAvisosBell> {
  int _noLeidas = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _refrescarContador();
    _timer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _refrescarContador(),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _refrescarContador() async {
    try {
      final res = await ApiService().contadorAvisos(todas: false);
      if (mounted) setState(() => _noLeidas = res.noLeidas);
    } catch (_) {}
  }

  Future<void> _abrirAvisos() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CoachAvisosSheet(
        onNavigate: widget.onNavigate,
        onCountChanged: (c) {
          if (mounted) setState(() => _noLeidas = c);
        },
      ),
    );
    _refrescarContador();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: DashColors.sidebarBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: DashColors.border2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: _abrirAvisos,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              const Icon(
                Icons.notifications_none_rounded,
                color: DashColors.text1,
                size: 20,
              ),
              if (_noLeidas > 0)
                Positioned(
                  top: 4,
                  right: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    decoration: BoxDecoration(
                      color: DashColors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _noLeidas > 99 ? '99+' : '$_noLeidas',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                      ),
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
