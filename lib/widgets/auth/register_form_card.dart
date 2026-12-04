import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../screens/login_screen.dart';
import '../../screens/request_coach_screen.dart';
import '../../theme/app_theme.dart';
import '../usuario/shared/dash_card.dart';
import 'auth_text_field.dart';
import 'gradient_button.dart';
import 'social_button.dart';

/// Tarjeta del formulario de registro de atleta, con enlace a
/// `RequestCoachScreen` (`POST /api/solicitudes`).
class RegisterFormCard extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nameCtrl, lastCtrl, emailCtrl, passCtrl, confirmCtrl;
  final List<TextInputFormatter> nameFormatters, emailFormatters, passFormatters;
  final bool obscure, obscureConfirm, loading, enableGoogleLogin;
  final String? nameError, lastError, emailError, passError, confirmError;
  final EdgeInsets cardPadding;
  final VoidCallback onClearNameError, onClearLastError, onClearEmailError;
  final ValueChanged<String> onPassChanged, onConfirmChanged;
  final VoidCallback onToggleObscure, onToggleObscureConfirm, onSubmit, onGoogleRegister;

  const RegisterFormCard({
    super.key,
    required this.formKey,
    required this.nameCtrl,
    required this.lastCtrl,
    required this.emailCtrl,
    required this.passCtrl,
    required this.confirmCtrl,
    required this.nameFormatters,
    required this.emailFormatters,
    required this.passFormatters,
    required this.obscure,
    required this.obscureConfirm,
    required this.loading,
    required this.enableGoogleLogin,
    required this.nameError,
    required this.lastError,
    required this.emailError,
    required this.passError,
    required this.confirmError,
    required this.cardPadding,
    required this.onClearNameError,
    required this.onClearLastError,
    required this.onClearEmailError,
    required this.onPassChanged,
    required this.onConfirmChanged,
    required this.onToggleObscure,
    required this.onToggleObscureConfirm,
    required this.onSubmit,
    required this.onGoogleRegister,
  });

  @override
  Widget build(BuildContext context) {
    return DashCard.auth(
      padding: cardPadding,
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Crear ID de atleta',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.loginAccentBlue,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Únete para analizar y mejorar tu técnica',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13.5,
                color: AppColors.loginTextMuted,
              ),
            ),
            const SizedBox(height: 22),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AuthTextField(
                    label: 'Nombre',
                    hint: 'Tu nombre',
                    controller: nameCtrl,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.givenName],
                    inputFormatters: nameFormatters,
                    errorText: nameError,
                    onChanged: (_) => onClearNameError(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AuthTextField(
                    label: 'Apellido',
                    hint: 'Tu apellido',
                    controller: lastCtrl,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.familyName],
                    inputFormatters: nameFormatters,
                    errorText: lastError,
                    onChanged: (_) => onClearLastError(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AuthTextField(
              label: 'Correo electrónico',
              hint: 'tuemail@ejemplo.com',
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              inputFormatters: emailFormatters,
              errorText: emailError,
              onChanged: (_) => onClearEmailError(),
            ),
            const SizedBox(height: 16),
            AuthTextField(
              label: 'Contraseña',
              hint: '••••••••',
              controller: passCtrl,
              isPassword: true,
              obscure: obscure,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              inputFormatters: passFormatters,
              errorText: passError,
              onToggleObscure: onToggleObscure,
              onChanged: onPassChanged,
            ),
            const SizedBox(height: 16),
            AuthTextField(
              label: 'Confirmar contraseña',
              hint: '••••••••',
              controller: confirmCtrl,
              isPassword: true,
              obscure: obscureConfirm,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.newPassword],
              inputFormatters: passFormatters,
              errorText: confirmError,
              onToggleObscure: onToggleObscureConfirm,
              onFieldSubmitted: (_) => onSubmit(),
              onChanged: onConfirmChanged,
            ),
            const SizedBox(height: 20),
            GradientButton(
              text: 'Completar registro',
              loadingText: 'Creando cuenta…',
              showArrow: false,
              loading: loading,
              onPressed: onSubmit,
            ),
            const SizedBox(height: 14),
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                const Text(
                  '¿Eres entrenador? ',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12.5,
                    color: AppColors.loginTextMuted,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const RequestCoachScreen(),
                    ),
                  ),
                  child: const Text(
                    'Solicita tu cuenta aquí',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.loginAccentBlue,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                const Text(
                  '¿Ya tienes cuenta? ',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13.5,
                    color: AppColors.loginTextMuted,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  ),
                  child: const Text(
                    'Inicia sesión aquí',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.loginAccentBlue,
                    ),
                  ),
                ),
              ],
            ),
            if (enableGoogleLogin) ...[
              const SizedBox(height: 20),
              Center(child: SocialButton.google(onPressed: onGoogleRegister)),
            ],
          ],
        ),
      ),
    );
  }
}
