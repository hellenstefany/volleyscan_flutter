import 'package:flutter/material.dart';

import '../../screens/forgot_password_screen.dart';
import '../../screens/register_screen.dart';
import '../../theme/app_theme.dart';
import '../usuario/shared/dash_card.dart';
import 'auth_text_field.dart';
import 'gradient_button.dart';
import 'social_button.dart';

/// Tarjeta del formulario de inicio de sesión.
class LoginFormCard extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController emailCtrl;
  final TextEditingController passCtrl;
  final bool obscure;
  final bool remember;
  final bool loading;
  final bool enableGoogleLogin;
  final String? emailError;
  final String? passError;
  final EdgeInsets cardPadding;
  final VoidCallback onToggleObscure;
  final ValueChanged<bool> onRememberChanged;
  final VoidCallback onClearEmailError;
  final VoidCallback onClearPassError;
  final VoidCallback onSubmit;
  final VoidCallback onGoogleLogin;

  const LoginFormCard({
    super.key,
    required this.formKey,
    required this.emailCtrl,
    required this.passCtrl,
    required this.obscure,
    required this.remember,
    required this.loading,
    required this.enableGoogleLogin,
    required this.emailError,
    required this.passError,
    required this.cardPadding,
    required this.onToggleObscure,
    required this.onRememberChanged,
    required this.onClearEmailError,
    required this.onClearPassError,
    required this.onSubmit,
    required this.onGoogleLogin,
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
              'Bienvenido',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 25.6,
                fontWeight: FontWeight.w700,
                color: AppColors.loginAccentBlue,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Ingresa tus credenciales para continuar.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                color: AppColors.loginTextMuted,
              ),
            ),
            const SizedBox(height: 25),
            AuthTextField(
              label: 'Correo Electrónico',
              hint: 'usuario@volleyscan.com',
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              errorText: emailError,
              onChanged: (_) => onClearEmailError(),
            ),
            const SizedBox(height: 18),
            AuthTextField(
              label: 'Contraseña',
              hint: '••••••••',
              controller: passCtrl,
              isPassword: true,
              obscure: obscure,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              errorText: passError,
              onToggleObscure: onToggleObscure,
              onFieldSubmitted: (_) => onSubmit(),
              onChanged: (_) => onClearPassError(),
            ),
            const SizedBox(height: 18),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onRememberChanged(!remember),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: Checkbox(
                          value: remember,
                          onChanged: (v) => onRememberChanged(v ?? false),
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'Recordarme',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ForgotPasswordScreen(),
                    ),
                  ),
                  child: const Text(
                    '¿Olvidaste tu contraseña?',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      color: AppColors.loginAccentBlue,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            GradientButton(
              text: 'INGRESAR AHORA',
              loadingText: 'VERIFICANDO…',
              showArrow: true,
              loading: loading,
              onPressed: onSubmit,
            ),
            if (enableGoogleLogin) ...[
              const SizedBox(height: 25),
              const Row(
                children: [
                  Expanded(
                    child: Divider(
                      color: AppColors.inputBorder,
                      thickness: 1,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'O CONTINÚA CON',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: AppColors.loginTextMuted,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Divider(
                      color: AppColors.inputBorder,
                      thickness: 1,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Center(child: SocialButton.google(onPressed: onGoogleLogin)),
            ],
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                const Text(
                  '¿Aún no tienes cuenta? ',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    color: AppColors.loginTextMuted,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const RegisterScreen(),
                    ),
                  ),
                  child: const Text(
                    '¡Regístrate Gratis!',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.loginAccentBlue,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
