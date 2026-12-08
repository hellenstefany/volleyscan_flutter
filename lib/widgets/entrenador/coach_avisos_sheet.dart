import 'package:flutter/material.dart';

import '../../models/notification_data.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../theme/dash_colors.dart';

/// BottomSheet con la lista de avisos del entrenador (`/api/ia/avisos`).
class CoachAvisosSheet extends StatefulWidget {
  final ValueChanged<String> onNavigate;
  final ValueChanged<int> onCountChanged;

  const CoachAvisosSheet({
    super.key,
    required this.onNavigate,
    required this.onCountChanged,
  });

  @override
  State<CoachAvisosSheet> createState() => _CoachAvisosSheetState();
}

class _CoachAvisosSheetState extends State<CoachAvisosSheet> {
  List<AppNotification> _avisos = const [];
  bool _loading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final res = await ApiService().listarAvisos(limite: 30, todas: false);
      if (!mounted) return;
      setState(() {
        _avisos = res.avisos;
        _loading = false;
      });
      widget.onCountChanged(res.noLeidas);
    } on ApiException catch (e) {
      if (!mounted || e.isUnauthorized) return;
      setState(() {
        _loading = false;
        _error = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'No se pudieron cargar los avisos.';
      });
    }
  }

  Future<void> _leerTodas() async {
    try {
      await ApiService().marcarTodosLosAvisosLeidos(todas: false);
      if (!mounted) return;
      setState(() {
        _avisos = _avisos.map((a) => a.copyWith(unread: false)).toList();
      });
      widget.onCountChanged(0);
    } catch (_) {
      if (mounted) {
        showAppToast(context, 'No se pudieron marcar como leídas.', type: 'error');
      }
    }
  }

  Future<void> _onTapAviso(AppNotification n) async {
    if (n.unread) {
      try {
        final rest = await ApiService().marcarAvisoLeida(n.id, todas: false);
        widget.onCountChanged(rest);
        if (mounted) {
          setState(() {
            _avisos = _avisos
                .map((a) => a.id == n.id ? a.copyWith(unread: false) : a)
                .toList();
          });
        }
      } catch (_) {}
    }
    final destino = _resolverSeccion(n.link);
    if (destino != null && mounted) {
      Navigator.of(context).pop();
      widget.onNavigate(destino);
    }
  }

  Future<void> _eliminar(AppNotification n) async {
    try {
      await ApiService().eliminarAviso(n.id);
      if (!mounted) return;
      final next = _avisos.where((a) => a.id != n.id).toList();
      setState(() => _avisos = next);
      widget.onCountChanged(next.where((a) => a.unread).length);
    } catch (_) {}
  }

  String? _resolverSeccion(String? link) {
    final l = (link ?? '').toLowerCase();
    if (l.contains('gestion')) return 'gestion';
    if (l.contains('equipos')) return 'equipos';
    if (l.contains('registro-rutinas')) return 'registro_rutinas';
    if (l.contains('rutinas')) return 'rutinas';
    if (l.contains('horario')) return 'horario';
    if (l.contains('partidos')) return 'partidos';
    if (l.contains('reportes')) return 'reportes';
    if (l.contains('estadisticas')) return 'estadisticas';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = _avisos.where((a) => a.unread).length;
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.72,
      ),
      decoration: const BoxDecoration(
        color: DashColors.cardDark,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        border: Border(top: BorderSide(color: DashColors.coachBorder)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 10),
            child: Row(
              children: [
                const Icon(
                  Icons.notifications_rounded,
                  color: DashColors.accent2,
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Avisos',
                    style: TextStyle(
                      color: DashColors.text1,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (unreadCount > 0)
                  TextButton(
                    onPressed: _leerTodas,
                    child: const Text(
                      'Marcar todo leído',
                      style: TextStyle(color: DashColors.accent2, fontSize: 12),
                    ),
                  ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: DashColors.textMuted, size: 20),
                ),
              ],
            ),
          ),
          const Divider(color: DashColors.border, height: 1),
          Flexible(
            child: _loading
                ? const Padding(
                    padding: EdgeInsets.fromLTRB(28, 28, 28, 36),
                    child: CircularProgressIndicator(color: DashColors.blueLight),
                  )
                : _error.isNotEmpty
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                        child: Text(_error, style: const TextStyle(color: DashColors.red)),
                      )
                    : _avisos.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.fromLTRB(28, 28, 28, 36),
                            child: Text(
                              'No tienes avisos pendientes.',
                              style: TextStyle(color: DashColors.textMuted),
                            ),
                          )
                        : ListView.separated(
                            shrinkWrap: true,
                            padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
                            itemCount: _avisos.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 8),
                            itemBuilder: (_, i) {
                              final n = _avisos[i];
                              return ListTile(
                                onTap: () => _onTapAviso(n),
                                tileColor: n.unread
                                    ? DashColors.blue.withValues(alpha: 0.14)
                                    : DashColors.card2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(
                                    color: n.unread
                                        ? DashColors.blueLight
                                        : DashColors.coachBorder,
                                  ),
                                ),
                                title: Text(
                                  n.title,
                                  style: const TextStyle(
                                    color: DashColors.text1,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(
                                  '${n.msg}\n${n.time}',
                                  style: const TextStyle(
                                    color: DashColors.textMuted,
                                    fontSize: 12,
                                  ),
                                ),
                                trailing: IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: DashColors.textMuted,
                                    size: 18,
                                  ),
                                  onPressed: () => _eliminar(n),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
      ),
    );
  }
}
