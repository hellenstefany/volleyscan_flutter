import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/reportes_entrenador_api.dart';
import '../theme/app_theme.dart';
import '../widgets/auth/auth_logo.dart';
import '../widgets/auth/auth_text_field.dart';
import '../widgets/auth/gradient_button.dart';
import '../widgets/usuario/shared/dash_card.dart';

/// Pantalla pública "Solicitar cuenta de entrenador" (`POST /api/solicitudes`),
/// equivalente a `VolleyScan_Next/src/app/solicitar-cuenta/page.jsx`.
class RequestCoachScreen extends StatefulWidget {
  const RequestCoachScreen({super.key});

  @override
  State<RequestCoachScreen> createState() => _RequestCoachScreenState();
}

class _RequestCoachScreenState extends State<RequestCoachScreen> {
  static final _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  final _nombreCtrl = TextEditingController();
  final _apellidoCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _clubCtrl = TextEditingController();
  final _mensajeCtrl = TextEditingController();

  bool _loading = false;
  bool _enviada = false;
  String? _nombreErr, _apellidoErr, _emailErr;

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _apellidoCtrl.dispose();
    _emailCtrl.dispose();
    _clubCtrl.dispose();
    _mensajeCtrl.dispose();
    super.dispose();
  }

  bool _validar() {
    String? nErr, aErr, eErr;
    if (_nombreCtrl.text.trim().isEmpty) nErr = 'El nombre es obligatorio.';
    if (_apellidoCtrl.text.trim().isEmpty) aErr = 'El apellido es obligatorio.';
    final mail = _emailCtrl.text.trim();
    if (mail.isEmpty) {
      eErr = 'El correo es obligatorio.';
    } else if (!_emailRegex.hasMatch(mail)) {
      eErr = 'Introduce un correo válido.';
    }
    setState(() {
      _nombreErr = nErr;
      _apellidoErr = aErr;
      _emailErr = eErr;
    });
    return nErr == null && aErr == null && eErr == null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (_loading || !_validar()) return;

    setState(() => _loading = true);
    try {
      final msg = await ApiService().enviarSolicitudEntrenador(
        nombre: _nombreCtrl.text,
        apellido: _apellidoCtrl.text,
        email: _emailCtrl.text,
        club: _clubCtrl.text,
        mensaje: _mensajeCtrl.text,
      );
      if (!mounted) return;
      setState(() {
        _loading = false;
        _enviada = true;
      });
      showAppToast(context, msg, type: 'success');
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showAppToast(context, e.message, type: 'error');
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      showAppToast(context, 'No se pudo enviar la solicitud.', type: 'error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width <= 480;
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppGradients.background),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AuthLogo(),
                    const SizedBox(height: 20),
                    DashCard.auth(
                      padding: EdgeInsets.all(narrow ? 24 : 36),
                      child: _enviada ? _buildEnviada() : _buildForm(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEnviada() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(
            Icons.check_circle_outline_rounded,
            color: Color(0xFF10B981),
            size: 48,
          ),
          const SizedBox(height: 12),
          const Text(
            'Solicitud recibida',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.loginAccentBlue,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Un administrador revisará tu solicitud de cuenta de entrenador y te notificará por correo.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13.5,
              color: AppColors.loginTextMuted,
            ),
          ),
          const SizedBox(height: 20),
          GradientButton(
            text: 'Volver',
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ],
      );

  Widget _buildForm() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Solicitar cuenta de entrenador',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 21,
              fontWeight: FontWeight.w700,
              color: AppColors.loginAccentBlue,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Completa tus datos para solicitar acceso al Panel de Entrenador.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: AppColors.loginTextMuted,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AuthTextField(
                  label: 'Nombre',
                  hint: 'Tu nombre',
                  controller: _nombreCtrl,
                  textCapitalization: TextCapitalization.words,
                  errorText: _nombreErr,
                  onChanged: (_) => setState(() => _nombreErr = null),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AuthTextField(
                  label: 'Apellido',
                  hint: 'Tu apellido',
                  controller: _apellidoCtrl,
                  textCapitalization: TextCapitalization.words,
                  errorText: _apellidoErr,
                  onChanged: (_) => setState(() => _apellidoErr = null),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AuthTextField(
            label: 'Correo electrónico',
            hint: 'entrenador@club.com',
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            errorText: _emailErr,
            onChanged: (_) => setState(() => _emailErr = null),
          ),
          const SizedBox(height: 14),
          AuthTextField(
            label: 'Club o institución (opcional)',
            hint: 'Ej: Club Deportivo Vóley',
            controller: _clubCtrl,
          ),
          const SizedBox(height: 14),
          AuthTextField(
            label: 'Mensaje (opcional)',
            hint: 'Cuéntanos sobre tu equipo o categoría',
            controller: _mensajeCtrl,
          ),
          const SizedBox(height: 20),
          GradientButton(
            text: 'Enviar solicitud',
            loadingText: 'Enviando…',
            loading: _loading,
            onPressed: _submit,
          ),
          const SizedBox(height: 14),
          TextButton(
            onPressed: () => Navigator.of(context).maybePop(),
            child: const Text(
              '← Volver al registro',
              style: TextStyle(color: AppColors.loginAccentBlue, fontSize: 13),
            ),
          ),
        ],
      );
}
