import 'package:flutter/material.dart';

import '../../../services/api_service.dart';
import '../../../theme/app_theme.dart';
import 'dashboard_models.dart';
import 'dashboard_theme.dart';

/// Modal "Nueva Sesión" unificado con `POST /api/ia/horario` (mismo contrato que `HorarioScreen`).
class DashboardSessionDialog extends StatefulWidget {
  const DashboardSessionDialog({super.key});

  @override
  State<DashboardSessionDialog> createState() => _DashboardSessionDialogState();
}

class _DashboardSessionDialogState extends State<DashboardSessionDialog> {
  final _titleCtrl = TextEditingController(text: 'Entrenamiento general');
  String _tipo = dashboardTipoEventoOptions.first.$1;
  DateTime _date = DateTime.now();
  TimeOfDay _time = const TimeOfDay(hour: 10, minute: 0);
  final _durationCtrl = TextEditingController(text: '90');
  final _ubicacionCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _durationCtrl.dispose();
    _ubicacionCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  String get _fechaIso =>
      '${_date.year}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}';

  String get _horaInicioIso =>
      '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}';

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: _time);
    if (t != null) setState(() => _time = t);
  }

  Future<void> _saveSession() async {
    if (_saving) return;
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      showAppToast(context, 'Por favor ingresa un título', type: 'error');
      return;
    }

    final durMin = int.tryParse(_durationCtrl.text.trim()) ?? 60;
    final totalMin = _time.hour * 60 + _time.minute + (durMin > 0 ? durMin : 60);
    final horaFin =
        '${((totalMin ~/ 60) % 24).toString().padLeft(2, '0')}:${(totalMin % 60).toString().padLeft(2, '0')}';

    setState(() => _saving = true);
    try {
      final ubicacion = _ubicacionCtrl.text.trim();
      final notas = _notesCtrl.text.trim();
      await ApiService().crearEventoHorarioEntrenador({
        'titulo': title,
        'tipo': _tipo,
        'fecha': _fechaIso,
        'horaInicio': _horaInicioIso,
        'horaFin': horaFin,
        if (ubicacion.isNotEmpty) 'ubicacion': ubicacion,
        if (notas.isNotEmpty) 'notas': notas,
      });
      if (!mounted) return;
      Navigator.of(context).pop(title);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showAppToast(context, e.message, type: 'error');
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      showAppToast(context, 'Error al guardar la sesión en el servidor', type: 'error');
    }
  }

  InputDecoration _inputDeco({String? hint}) => InputDecoration(
        isDense: true,
        filled: true,
        fillColor: DashboardTheme.bgSecondary,
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 13, color: DashboardTheme.textMuted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: DashboardTheme.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: DashboardTheme.blue),
        ),
      );

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          t.toUpperCase(),
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
            color: DashboardTheme.textSecondary,
          ),
        ),
      );

  Widget _tapField(String text, VoidCallback onTap) => InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: _saving ? null : onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: DashboardTheme.bgSecondary,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: DashboardTheme.border),
          ),
          child: Text(
            text,
            style: const TextStyle(fontSize: 13.5, color: DashboardTheme.textPrimary),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: DashboardTheme.bgCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: DashboardTheme.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Nueva Sesión',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: DashboardTheme.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _saving ? null : () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close, color: DashboardTheme.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _label('Título'),
              TextField(
                controller: _titleCtrl,
                enabled: !_saving,
                style: const TextStyle(color: DashboardTheme.textPrimary, fontSize: 13.5),
                decoration: _inputDeco(hint: 'Ej: Entrenamiento de bloqueo'),
              ),
              const SizedBox(height: 12),
              _label('Tipo de evento'),
              DropdownButtonFormField<String>(
                initialValue: _tipo,
                dropdownColor: DashboardTheme.bgCard,
                style: const TextStyle(color: DashboardTheme.textPrimary, fontSize: 13.5),
                decoration: _inputDeco(),
                items: [
                  for (final opt in dashboardTipoEventoOptions)
                    DropdownMenuItem(value: opt.$1, child: Text(opt.$2)),
                ],
                onChanged: _saving ? null : (v) => setState(() => _tipo = v ?? _tipo),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _label('Fecha'),
                        _tapField(_fechaIso, _pickDate),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _label('Hora inicio'),
                        _tapField(_horaInicioIso, _pickTime),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _label('Duración (min)'),
                        TextField(
                          controller: _durationCtrl,
                          enabled: !_saving,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(color: DashboardTheme.textPrimary, fontSize: 13.5),
                          decoration: _inputDeco(hint: '90'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _label('Ubicación'),
                        TextField(
                          controller: _ubicacionCtrl,
                          enabled: !_saving,
                          style: const TextStyle(color: DashboardTheme.textPrimary, fontSize: 13.5),
                          decoration: _inputDeco(hint: 'Cancha 1'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _label('Notas'),
              TextField(
                controller: _notesCtrl,
                enabled: !_saving,
                maxLines: 2,
                style: const TextStyle(color: DashboardTheme.textPrimary, fontSize: 13.5),
                decoration: _inputDeco(hint: 'Observaciones opcionales'),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _saving ? null : () => Navigator.of(context).pop(),
                    child: const Text('Cancelar'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: _saving ? null : _saveSession,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: DashboardTheme.blue,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(_saving ? 'Guardando…' : 'Guardar sesión'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
