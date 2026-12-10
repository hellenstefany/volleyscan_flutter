import 'package:flutter/material.dart';

import '../../../services/api_service.dart';
import '../../../services/invitaciones_enlace_api.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/dash_colors.dart';

/// Diálogo para pegar un enlace o código de invitación (`/invitacion/<token>`),
/// previsualizarlo y aceptar/rechazar contra `/api/ia/invitaciones/enlace/<token>`.
Future<bool> showJoinByLinkDialog(BuildContext context) async {
  final res = await showDialog<bool>(
    context: context,
    barrierColor: DashColors.modalOverlay,
    builder: (_) => const _JoinByLinkDialog(),
  );
  return res == true;
}

class _JoinByLinkDialog extends StatefulWidget {
  const _JoinByLinkDialog();

  @override
  State<_JoinByLinkDialog> createState() => _JoinByLinkDialogState();
}

class _JoinByLinkDialogState extends State<_JoinByLinkDialog> {
  final _ctrl = TextEditingController();
  InvitacionEnlacePreview? _preview;
  bool _loading = false;
  bool _responding = false;
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _buscar() async {
    final token = InvitacionesEnlaceApi.extraerToken(_ctrl.text);
    if (token.isEmpty) {
      setState(() => _error = 'Pega un enlace o código de invitación.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
      _preview = null;
    });
    try {
      final p = await ApiService().previsualizarInvitacionEnlace(token);
      if (!mounted) return;
      setState(() {
        _preview = p;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'No se pudo verificar la invitación.';
      });
    }
  }

  Future<void> _responder(String accion) async {
    if (_responding) return;
    setState(() {
      _responding = true;
      _error = null;
    });
    try {
      await ApiService().responderInvitacionEnlace(_ctrl.text, accion);
      if (!mounted) return;
      showAppToast(
        context,
        accion == 'aceptar'
            ? '✓ Te uniste al equipo correctamente.'
            : 'Invitación rechazada.',
        type: accion == 'aceptar' ? 'success' : 'info',
      );
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _responding = false;
        _error = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _responding = false;
        _error = 'No se pudo procesar la invitación.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = _preview;
    return AlertDialog(
      backgroundColor: DashColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        side: const BorderSide(color: DashColors.border2),
      ),
      title: const Text(
        'Unirse por enlace o código',
        style: TextStyle(color: DashColors.textPrimary, fontSize: 16.5, fontWeight: FontWeight.w700),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Pega el enlace compartido por tu entrenador o el código de invitación.',
              style: TextStyle(color: DashColors.textSecondary, fontSize: 12.5),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _ctrl,
              enabled: !_loading && !_responding,
              style: const TextStyle(color: DashColors.textPrimary, fontSize: 13),
              decoration: const InputDecoration(
                hintText: 'https://.../invitacion/abc123 o código',
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: DashColors.red, fontSize: 12)),
            ],
            if (p != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: DashColors.card2,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: DashColors.border2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.equipoNombre,
                      style: const TextStyle(
                        color: DashColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    if (p.categoria.isNotEmpty)
                      Text(
                        'Categoría: ${p.categoria}',
                        style: const TextStyle(color: DashColors.textSecondary, fontSize: 12),
                      ),
                    if (p.entrenadorNombre.isNotEmpty)
                      Text(
                        'Entrenador: ${p.entrenadorNombre}',
                        style: const TextStyle(color: DashColors.textMuted, fontSize: 12),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _responding ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cerrar', style: TextStyle(color: DashColors.textMuted)),
        ),
        if (p == null)
          ElevatedButton(
            onPressed: _loading ? null : _buscar,
            child: Text(_loading ? 'Verificando…' : 'Verificar'),
          )
        else ...[
          OutlinedButton(
            onPressed: _responding ? null : () => _responder('rechazar'),
            child: const Text('Rechazar'),
          ),
          ElevatedButton(
            onPressed: _responding ? null : () => _responder('aceptar'),
            child: Text(_responding ? 'Procesando…' : 'Aceptar'),
          ),
        ],
      ],
    );
  }
}
