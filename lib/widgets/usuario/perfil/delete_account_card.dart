import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../../../theme/dash_colors.dart';
import '../shared/dash_card.dart';

/// Tarjeta "Zona de peligro" para eliminar la cuenta del atleta
/// (`DELETE /api/usuario/perfil/`).
class DeleteAccountCard extends StatefulWidget {
  const DeleteAccountCard({super.key, required this.onDeleteAccount});

  final Future<void> Function() onDeleteAccount;

  @override
  State<DeleteAccountCard> createState() => _DeleteAccountCardState();
}

class _DeleteAccountCardState extends State<DeleteAccountCard> {
  bool _deleting = false;

  Future<void> _confirmAndDelete() async {
    if (_deleting) return;
    final ok = await showDialog<bool>(
      context: context,
      barrierColor: DashColors.modalOverlay,
      builder: (ctx) => AlertDialog(
        backgroundColor: DashColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          side: const BorderSide(color: DashColors.dangerOutlineBorder),
        ),
        title: const Text(
          'Eliminar cuenta',
          style: TextStyle(
            fontFamily: 'Poppins',
            color: DashColors.textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: const Text(
          'Tu cuenta quedará desactivada y se cerrará tu sesión actual. ¿Deseas continuar?',
          style: TextStyle(
            color: DashColors.textSecondary,
            fontSize: 13.5,
            height: 1.45,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: DashColors.textMuted),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: DashColors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Sí, eliminar'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _deleting = true);
    try {
      await widget.onDeleteAccount();
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DashCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: DashColors.red,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'Zona de peligro',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: DashColors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Al eliminar tu cuenta se desactivará tu acceso a VolleyScan y se cerrará tu sesión.',
            style: TextStyle(
              color: DashColors.textSecondary,
              fontSize: 12.5,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _deleting ? null : _confirmAndDelete,
              style: OutlinedButton.styleFrom(
                foregroundColor: DashColors.red,
                side: const BorderSide(color: DashColors.dangerOutlineBorder),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                ),
              ),
              icon: const Icon(Icons.delete_forever_rounded, size: 18),
              label: Text(_deleting ? 'Eliminando cuenta…' : 'Eliminar mi cuenta'),
            ),
          ),
        ],
      ),
    );
  }
}
