import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/auth/auth_logo.dart';
import '../widgets/auth/auth_text_field.dart';
import '../widgets/auth/gradient_button.dart';
import '../widgets/usuario/shared/dash_card.dart';
import 'login_screen.dart';

/// Pantalla de Recuperación de Contraseña (`POST /api/auth/recuperar`).
/// Al enviar el correo exitosamente muestra confirmación directa en la misma
/// vista sin solicitar token manual.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  static final RegExp _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  final _emailCtrl = TextEditingController();
  bool _loading = false;
  bool _sent = false;
  String _sentEmail = '';
  String? _emailError;

  static final _emailFormatters = <TextInputFormatter>[
    FilteringTextInputFormatter.deny(RegExp(r'\s')),
    LengthLimitingTextInputFormatter(150),
  ];

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (_loading) return;

    final correo = _emailCtrl.text.trim();
    if (correo.isEmpty) {
      setState(() => _emailError = 'El correo es obligatorio.');
      return;
    }
    if (!_emailRegex.hasMatch(correo)) {
      setState(() => _emailError = 'Introduce un correo válido.');
      return;
    }

    setState(() {
      _loading = true;
      _emailError = null;
    });

    try {
      await ApiService().recuperarPassword(correo);
      if (!mounted) return;
      setState(() {
        _sentEmail = correo;
        _sent = true;
      });
      showAppToast(
        context,
        '✓ Correo enviado. Revisa tu bandeja de entrada.',
        type: 'success',
      );
    } on ApiException catch (err) {
      if (!mounted) return;
      setState(() {
        if (err.isRateLimited) {
          _emailError =
              'Demasiados intentos. Espera un momento e inténtalo de nuevo.';
        } else if (err.isNoConnection) {
          _emailError = 'No hay conexión con el servidor.';
        } else {
          _emailError =
              'No pudimos procesar la solicitud. Inténtalo de nuevo.';
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _emailError = 'No hay conexión con el servidor.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _goToLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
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
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AuthLogo(),
                    const SizedBox(height: 20),
                    DashCard.auth(
                      padding: EdgeInsets.all(narrow ? 24 : 36),
                      child: _sent ? _buildSentCard() : _buildForm(),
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

  Widget _buildSentCard() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(
            Icons.mark_email_read_rounded,
            color: Color(0xFF10B981),
            size: 52,
          ),
          const SizedBox(height: 14),
          const Text(
            '¡Correo enviado!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.loginAccentBlue,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            '¡Correo enviado! Revisa tu bandeja de entrada o la carpeta de spam y abre el enlace para restablecer tu contraseña.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13.5,
              height: 1.5,
              color: AppColors.loginTextMuted,
            ),
          ),
          if (_sentEmail.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              _sentEmail,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
          const SizedBox(height: 22),
          GradientButton(
            text: 'Volver a Iniciar Sesión',
            onPressed: _goToLogin,
          ),
        ],
      );

  Widget _buildForm() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Recuperar contraseña',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.loginAccentBlue,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Ingresa tu correo y te enviaremos un enlace para restablecer tu contraseña.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13.5,
              height: 1.45,
              color: AppColors.loginTextMuted,
            ),
          ),
          const SizedBox(height: 22),
          AuthTextField(
            label: 'Correo electrónico',
            hint: 'usuario@volleyscan.com',
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            inputFormatters: _emailFormatters,
            errorText: _emailError,
            onFieldSubmitted: (_) => _submit(),
            onChanged: (_) {
              if (_emailError != null) setState(() => _emailError = null);
            },
          ),
          const SizedBox(height: 20),
          GradientButton(
            text: 'Enviar enlace',
            loadingText: 'Enviando…',
            loading: _loading,
            onPressed: _submit,
          ),
          const SizedBox(height: 14),
          TextButton(
            onPressed: _goToLogin,
            child: const Text(
              '← Volver a Iniciar Sesión',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                color: AppColors.loginAccentBlue,
              ),
            ),
          ),
        ],
      );
}
